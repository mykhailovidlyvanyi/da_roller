//lib/controllers/target_action_resolver.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/services/spell_effect_service.dart';
import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/models/table/cast_test.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/healing_service.dart';
import 'package:da_roller/services/mana_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/services/target_stats_service.dart';
import 'package:da_roller/services/target_test_service.dart';

// What the attacks and spells of one character do to the tokens they are made
// against on the battle map: what protects a target, the Health a hit takes and
// a spell gives, and the tests of spells. The same for a hero and for the NPCs
// of the game master.
// Where damage comes from: the spell it is of, or a weapon no spell has enchanted.
typedef DamageSource = ({String? spellId, bool isOrdinaryWeapon});

class TargetActionResolver {
  final BattleMapController? battleMap;
  final NpcRosterController? npcs;

  // The heroes of this device. What a hit changes of one goes to
  // [onHeroChanged] when there are no [tests] to send the damage through.
  final Character? Function(String characterId)? heroById;
  final ValueChanged<Character>? onHeroChanged;

  final TargetTestsController? tests;
  final RollHistoryController rollHistory;

  // Who acts now, see TestParty.actorId. Null while nobody does.
  final String? Function() actorId;
  final bool isGameMaster;

  // Hears of a target that got no Health, and why.
  // Only for one this resolver heals by itself, see
  // TargetTestsController.healthRefused for the others.
  final void Function(RollTarget target, HealthRefusalReason reason)?
  onHealthRefused;

  TargetActionResolver({
    required this.battleMap,
    required this.npcs,
    required this.heroById,
    this.onHeroChanged,
    required this.tests,
    required this.rollHistory,
    required this.actorId,
    this.isGameMaster = false,
    this.onHealthRefused,
  });

  // The damage that took Health off the tokens of the battle map, by its roll,
  // or by its id when another device sent it, so a reroll replaces that of its
  // own attack or cast. [healthLost] is what the target really lost, less than
  // the damage when it had less Health. [step] is the one it was on the map,
  // null when the Health of the token did not change.
  final Map<
    Object,
    ({
      bool isPenetrating,
      int healthLost,
      int bonusLost,
      int healthBefore,
      int? step,
      RollTarget? drainedBy,
      DamageSource source,
    })
  >
  _hits = {};

  // The same for the damage sent to other devices, with its id.
  final Map<
    DiceRollResult,
    ({
      bool isPenetrating,
      String id,
      RollTarget? drainedBy,
      DamageSource source,
    })
  >
  _sentHits = {};

  // The Health this resolver gave by itself, by HealthGiven.id, with the step on
  // the map as in [_hits].
  final Map<String, ({Healing healing, int? step})> _healings = {};

  BattleMapToken? get _actorToken {
    final id = actorId();
    final map = battleMap?.map;

    return id == null || map == null
        ? null
        : isGameMaster
        ? map.tokenById(id)
        : map.heroToken(id);
  }

  // The hero who acts now. Null for an NPC.
  String? get _casterId => isGameMaster ? null : actorId();

  // Who acts now, as the target of their own spell. A hero needs no token for it,
  // as their Health is on their sheet. Null for an NPC without one.
  RollTarget? get selfTarget {
    if (_actorToken case final token?) return targetOf(token);

    final casterId = _casterId;
    final hero = casterId == null ? null : heroById?.call(casterId);
    return hero == null
        ? null
        : RollTarget(
            name: hero.info.name,
            tokenId: hero.id,
            characterId: hero.id,
          );
  }

  // The spells on [target], for those who attack them.
  List<TokenEffect> effectsOn(RollTarget target) {
    final map = battleMap?.map;
    final token =
        map?.tokenById(target.tokenId) ??
        switch (target.characterId) {
          final id? => map?.heroToken(id),
          null => null,
        };

    return map == null || token == null
        ? const []
        : SpellEffectService.effectsOn(map, token.id);
  }

  // What the damage [roll] of the one who acts comes from.
  DamageSource _sourceOf(DiceRollResult roll) {
    final subject = roll.roll.subject;
    if (subject is SpellEffectRollSubject) {
      return (spellId: subject.spellId, isOrdinaryWeapon: false);
    }
    if (subject is! DamageRollSubject) return _noSource;

    final token = _actorToken;
    final attacker = switch (_casterId) {
      final id? => heroById?.call(id),
      null => token == null ? null : npcs?.copyOf(token)?.character,
    };
    final isMagic =
        attacker != null &&
        ActiveSpellService.isOfMagicWeapon(roll.roll, attacker);
    return (spellId: null, isOrdinaryWeapon: !isMagic);
  }

  static const DamageSource _noSource = (
    spellId: null,
    isOrdinaryWeapon: false,
  );

  static RollTarget targetOf(BattleMapToken token) => RollTarget(
    name: token.label,
    tokenId: token.id,
    characterId: token.kind == BattleMapTokenKind.hero ? token.sourceId : null,
  );

  // The others on the battle map [spell] reaches from the one who acts, nearest
  // first.
  List<RollTarget> targetsInReach(Spell spell) {
    final actor = _actorToken;
    final map = battleMap?.map;
    if (actor == null || map == null) return const [];

    int metersTo(BattleMapToken token) =>
        BattleMap.metersBetween(actor.cell, token.cell);

    final tokens = [
      for (final token in map.tokens)
        if (token.id != actor.id &&
            spell.reach.any(
              (zone) =>
                  zone.kind.reachesTarget && metersTo(token) <= zone.meters,
            ))
          token,
    ]..sort((a, b) => metersTo(a).compareTo(metersTo(b)));
    return [for (final token in tokens) targetOf(token)];
  }

  // Asks [target], a hero or an NPC, for the test of [spell], from the token
  // of the one who acts, and returns the id of the request. The game master
  // rolls for an NPC. Null when the one who acts has no token or there is no
  // table of tests.
  String? requestSpellTest(
    Spell spell,
    RollTarget target,
    int spellpower,
    int? castDragonDie, {
    bool isSecondary = false,
  }) {
    final tests = this.tests;
    final test = spell.test;
    final token = _actorToken;
    if (tests == null || test == null || token == null) return null;

    return tests.request(
      initiator: TestParty(
        characterId: token.kind == BattleMapTokenKind.hero
            ? token.sourceId
            : null,
        name: token.label,
        tokenId: token.id,
      ),
      target: TestParty(
        characterId: target.characterId,
        name: target.name,
        tokenId: target.tokenId,
      ),
      focusIds: test.focusIds,
      difficulty: switch (test.difficulty) {
        AgainstSpellpower() => TestAgainst(spellpower),
        OpposedSpellTest(:final casterFocusIds) => TestOpposed(casterFocusIds),
      },
      source: SpellTestSource(
        spell.id,
        spellName: spell.customName,
        castDragonDie: castDragonDie,
        isSecondary: isSecondary,
      ),
    );
  }

  // The open tests of the casts of the spell [spellId], oldest first: those
  // of its first target ([secondary] false), of the ones it went on to (true),
  // or all of them (null).
  List<TestRequest> _spellTestsOf(String spellId, {bool? secondary}) {
    final id = actorId();

    return [
      if (id != null)
        for (final request in tests?.involving(id) ?? const <TestRequest>[])
          if (request.source
              case SpellTestSource(spellId: final castId, :final isSecondary)
              when castId == spellId &&
                  (secondary == null || isSecondary == secondary) &&
                  request.initiator.actorId == id)
            request,
    ];
  }

  CastTest? castTestOf(String spellId) {
    final request = _spellTestsOf(spellId, secondary: false).lastOrNull;
    return request == null ? null : _castTestFrom(request);
  }

  List<CastTest> castSecondaryTestsOf(String spellId) => [
    for (final request in _spellTestsOf(spellId, secondary: true))
      _castTestFrom(request),
  ];

  CastTest _castTestFrom(TestRequest request) {
    return (
      target: request.target.rollTarget,
      stage: switch (tests!.outcomeOf(request.id)) {
        TestWon(winner: TestSide.target) => TargetTestStage.passed,
        TestWon(winner: TestSide.initiator) => TargetTestStage.failed,
        _ => TargetTestStage.awaited,
      },
      castDragonDie: switch (request.source) {
        SpellTestSource(:final castDragonDie) => castDragonDie,
      },
    );
  }

  void closeSpellTests(String spellId, {bool? secondary}) {
    for (final request in _spellTestsOf(spellId, secondary: secondary)) {
      tests?.cancel(request.id);
    }
  }

  // Whether none of [testIds], those of a cast, has come to an end.
  bool isCastOpen(List<String> testIds) =>
      testIds.isNotEmpty &&
      testIds.every(
        (id) =>
            tests!.requestById(id) != null && tests!.outcomeOf(id) is! TestWon,
      );

  // The names of the targets of the last cast of [spellId] who still have to
  // roll, or may still roll again.
  List<String> awaitedTargetsOf(String spellId) => [
    for (final request in _spellTestsOf(spellId))
      if (tests!.awaitedPartiesOf(request).contains(request.target))
        request.target.name,
  ];

  // The end of the encounter: the tests are given up.
  void cancelTests() {
    if (actorId() case final id?) tests?.cancelAllBy(id);
  }

  // A new turn: the casts whose targets have all rolled are over. The others
  // wait on, as the attacks do.
  void startTurn() {
    final id = actorId();
    final tests = this.tests;
    if (id == null || tests == null) return;

    final spellIds = {
      for (final request in tests.involving(id))
        if (request.initiator.actorId == id)
          if (request.source case SpellTestSource(:final spellId)) spellId,
    };
    for (final spellId in spellIds) {
      final isOver = _spellTestsOf(spellId)
          .every((request) => tests.outcomeOf(request.id) is TestWon);
      if (isOver) closeSpellTests(spellId);
    }
  }

  // Whether the token of [target] is still on the battle map.
  bool isTargetHere(RollTarget target) =>
      battleMap?.map.tokenById(target.tokenId) != null;

  // Of a token on the battle map. Null for a hero or an NPC this device no
  // longer has and for a token that has left the map.
  TargetStats? statsOf(RollTarget target) {
    final token = battleMap?.map.tokenById(target.tokenId);
    if (token == null) return null;

    switch (token.kind) {
      case BattleMapTokenKind.hero:
        final hero = _heroOf(token);
        return hero == null ? null : TargetStatsService.ofHero(hero);
      case BattleMapTokenKind.npc:
        final npc = npcs?.copyOf(token);
        return npc == null ? null : TargetStatsService.ofNpc(npc);
    }
  }

  // A hero of this device. Nobody acts against their own token.
  Character? _heroOf(BattleMapToken token) => heroById?.call(token.sourceId);

  // The turn was taken back while the dice of this device rolled: the sheets go
  // back after them, but the map has done so already.
  bool get _isTurnRewound =>
      battleMap?.map.encounter?.isRewound(tests?.turnId) ?? false;

  // The turn the dice of this device are rolled in.
  String? get _turnId => switch (tests) {
    final tests? => tests.turnId,
    null => battleMap?.turnId,
  };

  // Takes the damage of a hit, less the armour of the target, off its Health,
  // and notes it in the history of this device. [attackId] is TurnAttack.id,
  // null for a spell. With [isDrained] the one who acts regains what the target
  // took, see DrainedHealing.
  void hitTarget(
    DiceRollResult damage, {
    required bool isPenetrating,
    String? attackId,
    bool isDrained = false,
  }) {
    final drainedBy = isDrained ? selfTarget : null;
    if (_isTurnRewound ||
        _sendHit(
          damage,
          isPenetrating: isPenetrating,
          damageId: attackId,
          drainedBy: drainedBy,
        )) {
      return;
    }

    if (damage.roll.target case final target?) {
      final dealt = _hit(
        damage,
        target,
        damage.total,
        isPenetrating: isPenetrating,
        penetrating: damage.roll.penetratingBonus,
        turnId: _turnId,
        drainedBy: drainedBy,
        source: _sourceOf(damage),
      );
      _giveDrained(damage, dealt, drainedBy);
    }
  }

  // Deals the token [damage] nobody rolls for. The same [damageId] counts once.
  void dealFixed(
    BattleMapToken token,
    int damage, {
    required bool isPenetrating,
    required String damageId,
  }) {
    if (_isTurnRewound || damage <= 0) return;

    final target = targetOf(token);
    final tests = this.tests;
    if (tests != null && _isElsewhere(target)) {
      tests.dealDamage(
        target: target,
        damage: damage,
        isPenetrating: isPenetrating,
        damageId: damageId,
      );
    } else {
      _hit(
        damageId,
        target,
        damage,
        isPenetrating: isPenetrating,
        turnId: _turnId,
      );
    }
  }

  // Takes the damage another device dealt to an NPC of this one, and returns how
  // much got through its armour. Does nothing and returns null for any other
  // target.
  int? takeDamage(DamageDealt event) {
    final target = event.target;
    if (target.characterId != null || statsOf(target) == null) return null;

    final source = (
      spellId: event.spellId,
      isOrdinaryWeapon: event.isOrdinaryWeapon,
    );
    final replacesId = event.replacesId;
    if (replacesId != null && _hits.containsKey(replacesId)) {
      return _replaceHit(
        replacesId,
        event.id,
        target,
        event.damage,
        penetrating: event.penetrating,
        turnId: event.turnId,
      );
    }
    return _hit(
      event.id,
      target,
      event.damage,
      isPenetrating: event.isPenetrating,
      penetrating: event.penetrating,
      turnId: event.turnId,
      source: source,
    );
  }

  // Whether nothing of a hit from [source] hurts [target], see BattleMapToken.isSpirit.
  bool _isSpared(RollTarget target, DamageSource source) =>
      source.isOrdinaryWeapon &&
      (battleMap?.map.tokenById(target.tokenId)?.isSpirit ?? false);

  // Tells the game master of a hit that has done nothing, who may count it after all.
  void _noteSpared(
    Object key,
    RollTarget target,
    int damage, {
    required int penetrating,
    required String? turnId,
    Object? replaced,
  }) => npcs?.onHitSpared?.call((
    key: key,
    replacedKey: replaced,
    target: target,
    damage: damage,
    turnId: turnId,
    count: () {
      final hit = _hits[key];
      if (hit == null || _isTurnRewound) return;

      _hits[key] = (
        isPenetrating: hit.isPenetrating,
        healthLost: hit.healthLost,
        bonusLost: hit.bonusLost,
        healthBefore: hit.healthBefore,
        step: hit.step,
        drainedBy: hit.drainedBy,
        source: _noSource,
      );
      _replaceHit(
        key,
        key,
        target,
        damage,
        penetrating: penetrating,
        turnId: turnId,
      );
    },
  ));

  // Returns how much of the damage got through the armour, though the target may
  // have had less Health, and 0 when it did nothing. So does [_replaceHit].
  int _hit(
    Object key,
    RollTarget target,
    int damage, {
    required bool isPenetrating,
    int penetrating = 0,
    required String? turnId,
    RollTarget? drainedBy,
    DamageSource source = _noSource,
  }) {
    final own = statsOf(target);
    if (own == null) return 0;

    final isSpared = _isSpared(target, source);
    final stats = isSpared ? own.immune : own;
    final healthLost = stats.healthLost(
      damage,
      isPenetrating: isPenetrating,
      penetrating: penetrating,
    );
    final health = _changeHealth(
      target,
      -healthLost,
      turnId: turnId,
      spellId: source.spellId,
    );
    if (health == null) return 0;

    _hits[key] = (
      isPenetrating: isPenetrating,
      healthLost: health.before - health.after,
      bonusLost: health.bonusLost,
      healthBefore: health.before,
      step: health.step,
      drainedBy: drainedBy,
      source: source,
    );
    if (isSpared) {
      _noteSpared(
        key,
        target,
        damage,
        penetrating: penetrating,
        turnId: turnId,
      );
    }
    _noteHealth(
      target,
      before: health.before,
      damage: damage,
      armor: stats.armorAgainst(
        damage,
        isPenetrating: isPenetrating,
        penetrating: penetrating,
      ),
      after: health.after,
      turnId: turnId,
    );
    return healthLost;
  }

  // The rolls several targets shared, by DiceRollResult.id, for their rerolls.
  final Map<String, ({List<TargetHit> hits, bool isPenetrating, bool isBlast})>
  _sharedHits = {};
  final Map<String, List<RollTarget>> _sharedHealings = {};

  // The id of what [target] gets from the roll it shares with others.
  static String _shareIdOf(DiceRollResult roll, RollTarget target) =>
      '${roll.id} ${target.tokenId}';

  // Nobody has an NPC whose token has left the map since the cast.
  bool _isGone(RollTarget target) =>
      target.characterId == null && !isTargetHere(target);

  // The damage each target takes from [damage], as the targets of an area and the
  // secondary targets of a spell share one roll. A hero gets it on their own
  // sheet, an NPC of this device on its token, and the device of another NPC gets
  // it from the table. With [isBlast] a death under the spell has caused it, which does
  // not count as the damage of the spell itself. [replaced] is the roll it is made again
  // for.
  void hitTargets(
    DiceRollResult damage,
    List<TargetHit> hits, {
    required bool isPenetrating,
    bool isBlast = false,
    DiceRollResult? replaced,
  }) {
    if (_isTurnRewound) return;

    _sharedHits[damage.id] = (
      hits: hits,
      isPenetrating: isPenetrating,
      isBlast: isBlast,
    );
    final source = isBlast ? _noSource : _sourceOf(damage);
    final tests = this.tests;
    final turnId = _turnId;
    for (final (:target, :share) in hits) {
      if (_isGone(target)) continue;

      final id = _shareIdOf(damage, target);
      final replacesId = replaced == null ? null : _shareIdOf(replaced, target);
      final amount = SpellRollService.damageOfShare(damage, share);
      if (tests != null && _isElsewhere(target)) {
        tests.dealDamage(
          target: target,
          damage: amount,
          isPenetrating: isPenetrating,
          spellId: source.spellId,
          isOrdinaryWeapon: source.isOrdinaryWeapon,
          damageId: id,
          replacesId: replacesId,
        );
      } else if (replacesId != null) {
        _replaceHit(replacesId, id, target, amount, turnId: turnId);
      } else {
        _hit(
          id,
          target,
          amount,
          isPenetrating: isPenetrating,
          turnId: turnId,
          source: source,
        );
      }
    }
  }

  // A reroll of the damage of a hit, or of the healing of a spell, replaces it:
  // the target gets back what the first roll took, then loses what the new one
  // deals. The note counts from the Health before the first roll. When the hit came to
  // nothing on the map, the Health is back already, but not the bonus.
  void rerollHit(DiceRollResult first, DiceRollResult reroll) {
    if (_isTurnRewound) return;

    if (_manaRolls.remove(first.id) case (:final targets, :final isLoss)) {
      changeMana(reroll, targets, isLoss: isLoss, replaced: first);
      return;
    }

    if (_healingRolls.remove(first.id)) {
      healTarget(reroll, replacesId: first.id);
      return;
    }
    if (_sharedHealings.remove(first.id) case final targets?) {
      healTargets(reroll, targets, replaced: first);
      return;
    }
    if (_sharedHits.remove(first.id) case (
      :final hits,
      :final isPenetrating,
      :final isBlast,
    )) {
      hitTargets(
        reroll,
        hits,
        isPenetrating: isPenetrating,
        isBlast: isBlast,
        replaced: first,
      );
      return;
    }

    final sent = _sentHits.remove(first);
    if (sent != null) {
      _sendHit(
        reroll,
        isPenetrating: sent.isPenetrating,
        replacesId: sent.id,
        drainedBy: sent.drainedBy,
        source: sent.source,
      );
      return;
    }

    final drainedBy = _hits[first]?.drainedBy;
    if (reroll.roll.target case final target?) {
      final dealt = _replaceHit(
        first,
        reroll,
        target,
        reroll.total,
        penetrating: reroll.roll.penetratingBonus,
        turnId: _turnId,
      );
      _giveDrained(reroll, dealt, drainedBy, replaced: first);
    }
  }

  int _replaceHit(
    Object first,
    Object key,
    RollTarget target,
    int damage, {
    int penetrating = 0,
    required String? turnId,
  }) {
    final hit = _hits[first];
    if (hit == null) return 0;

    final own = statsOf(target);
    if (own == null) return 0;

    final isSpared = _isSpared(target, hit.source);
    final stats = isSpared ? own.immune : own;
    final healthLost = stats.healthLost(
      damage,
      isPenetrating: hit.isPenetrating,
      penetrating: penetrating,
    );
    final step = hit.step;
    final isUndone = step != null && (battleMap?.isUndone(step) ?? false);
    final stillLost = isUndone ? hit.bonusLost : hit.healthLost;
    final health = _changeHealth(
      target,
      stillLost - healthLost,
      turnId: turnId,
      replaced: (healthLost: stillLost, bonusLost: hit.bonusLost),
      spellId: hit.source.spellId,
    );
    if (health == null) return 0;

    final healthBefore = isUndone
        ? health.before + hit.bonusLost
        : hit.healthBefore;

    _hits.remove(first);
    _hits[key] = (
      isPenetrating: hit.isPenetrating,
      healthLost: stillLost + health.before - health.after,
      bonusLost: hit.bonusLost + health.bonusLost,
      healthBefore: healthBefore,
      step: health.step,
      drainedBy: hit.drainedBy,
      source: hit.source,
    );
    if (isSpared) {
      _noteSpared(
        key,
        target,
        damage,
        penetrating: penetrating,
        turnId: turnId,
        replaced: first,
      );
    }
    _noteHealth(
      target,
      before: healthBefore,
      damage: damage,
      armor: stats.armorAgainst(
        damage,
        isPenetrating: hit.isPenetrating,
        penetrating: penetrating,
      ),
      after: health.after,
      turnId: turnId,
    );
    return healthLost;
  }

  // -- Health given -----------------------------------------------------------

  // The healing rolls that gave Health, by DiceRollResult.id, for their rerolls.
  final Set<String> _healingRolls = {};

  // Gives the target of the roll the Health it rolled. [replacesId] is the
  // DiceRollResult.id of the roll it is made again for.
  void healTarget(DiceRollResult healing, {String? replacesId}) {
    final target = healing.roll.target;
    if (target == null || _isTurnRewound) return;

    _healingRolls.add(healing.id);
    _giveHealth(
      HealthGiven(
        id: healing.id,
        target: target,
        amount: healing.total,
        replacesId: replacesId,
        turnId: _turnId,
      ),
    );
  }

  // Gives each of [targets] all that [healing] rolled. [replaced] is the roll it is
  // made again for.
  void healTargets(
    DiceRollResult healing,
    List<RollTarget> targets, {
    DiceRollResult? replaced,
  }) {
    if (_isTurnRewound) return;

    _sharedHealings[healing.id] = targets;
    for (final target in targets) {
      if (_isGone(target)) continue;

      _giveHealth(
        HealthGiven(
          id: _shareIdOf(healing, target),
          target: target,
          amount: healing.total,
          replacesId: replaced == null ? null : _shareIdOf(replaced, target),
          turnId: _turnId,
        ),
      );
    }
  }

  // Gives [target] [amount] Health + their own [targetAttribute], if they are
  // dying, see RevivingHealing.
  void reviveTarget(
    RollTarget target,
    int amount, {
    required String targetAttribute,
  }) {
    if (_isTurnRewound) return;

    _giveHealth(
      HealthGiven(
        id: const Uuid().v4(),
        target: target,
        amount: amount,
        targetAttribute: targetAttribute,
        isForDying: true,
        turnId: _turnId,
      ),
    );
  }

  // Gives [mage] what the damage [roll] of this device drained from an NPC of
  // this device.
  void _giveDrained(
    DiceRollResult roll,
    int dealt,
    RollTarget? mage, {
    DiceRollResult? replaced,
  }) {
    if (mage == null || (dealt == 0 && replaced == null)) return;

    _giveHealth(
      HealthGiven(
        id: TargetTestsController.drainedIdOf(roll.id),
        target: mage,
        amount: dealt,
        replacesId: replaced == null
            ? null
            : TargetTestsController.drainedIdOf(replaced.id),
        turnId: _turnId,
      ),
    );
  }

  // As with damage, the device with the sheet of the target takes it, and a hero
  // gets it on their own sheet even here.
  void _giveHealth(HealthGiven given) {
    final tests = this.tests;
    final target = given.target;
    if (tests != null &&
        (target.characterId != null || _npcOf(target) == null)) {
      return tests.giveHealth(given, casterId: _casterId);
    }

    if (takeHealth(given)?.refusal case final reason?) {
      rollHistory.add(
        HealthRefusedNote(
          name: target.name,
          reason: reason,
          casterId: _casterId,
        ),
        turnId: () => given.turnId,
      );
      onHealthRefused?.call(target, reason);
    }
  }

  // The copy of an NPC of this device, or the NPC itself when the sheet its new
  // copies start from is the target.
  Npc? _npcOf(RollTarget target) => switch (_npcTokenOf(target)) {
    final token? => npcs?.copyOf(token),
    null => npcs?.npcById(target.tokenId),
  };

  BattleMapToken? _npcTokenOf(RollTarget target) {
    final token = battleMap?.map.tokenById(target.tokenId);
    return token?.kind == BattleMapTokenKind.npc ? token : null;
  }

  // Gives Health to an NPC of this device, or to a hero of it when there are no
  // [tests]. Null when the target is not here.
  ({HealthRefusalReason? refusal})? takeHealth(HealthGiven given) {
    final target = given.target;
    if (target.characterId case final characterId?) {
      final hero = heroById?.call(characterId);
      return hero == null
          ? null
          : _healSheet(hero, given, (healed) => onHeroChanged?.call(healed));
    }

    final npc = _npcOf(target);
    if (npc == null) return null;

    final token = _npcTokenOf(target);
    return token == null
        ? _healSheet(
            npc.character,
            given,
            (healed) => npcs?.update(npc.copyWith(character: healed)),
          )
        : _healToken(token, npc.character, given);
  }

  // Whose Mana a roll of this device has changed, by DiceRollResult.id.
  final Map<String, ({List<RollTarget> targets, bool isLoss})> _manaRolls = {};

  // Each of [targets] gains as much Mana as was rolled, or loses it. Those who have
  // none change nothing.
  void changeMana(
    DiceRollResult roll,
    List<RollTarget> targets, {
    required bool isLoss,
    DiceRollResult? replaced,
  }) {
    if (_isTurnRewound) return;

    String idOf(DiceRollResult roll, RollTarget target) =>
        'mana ${roll.id} ${target.tokenId}';
    final amount = max(0, roll.total);
    _manaRolls[roll.id] = (targets: targets, isLoss: isLoss);
    for (final target in targets) {
      tests?.changeMana(
        ManaChanged(
          id: idOf(roll, target),
          target: target,
          amount: isLoss ? -amount : amount,
          replacesId: replaced == null ? null : idOf(replaced, target),
          turnId: _turnId,
        ),
      );
    }
  }

  // What the changes of the Mana of the NPCs took, by ManaChanged.id.
  final Map<String, ManaTook> _manaTaken = {};

  // Changes the Mana of an NPC of this device. False for any other target.
  bool takeMana(ManaChanged change) {
    final token = _npcTokenOf(change.target);
    final npc = token == null ? null : npcs?.copyOf(token);
    if (token == null || npc == null) return false;

    final replaced = _manaTaken.remove(change.replacesId);
    npcs!.onManaChanged?.call(change, replaced: replaced);
    final taken = ManaService.apply(npc.character, change, replaced: replaced);
    if (taken == null) return true;

    _manaTaken[change.id] = taken.took;
    npcs!.updateCopy(token.id, npc);
    rollHistory.add(taken.note, turnId: () => change.turnId);
    return true;
  }

  // Knocks an NPC of this device down. False for any other target.
  bool takeFall(KnockedDown event) {
    final token = _npcTokenOf(event.target);
    final npc = token == null ? null : npcs?.copyOf(token);
    if (token == null || npc == null) return false;

    npcs!.onFall?.call(event);
    npc.character.combat.fall(losesPrepared: event.losesPrepared);
    npcs!.updateCopy(token.id, npc);
    return true;
  }

  ({HealthRefusalReason? refusal}) _healSheet(
    Character character,
    HealthGiven given,
    ValueChanged<Character> onHealed,
  ) {
    final healed = HealingService.apply(
      character,
      given,
      replaced: _healings[given.replacesId]?.healing,
    );
    if (healed == null) {
      return (refusal: HealingService.refusalOf(character, given));
    }

    _healings.remove(given.replacesId);
    _healings[given.id] = (healing: healed.healing, step: null);
    onHealed(healed.hero);
    _addHealingNote(healed.note, given);
    return (refusal: null);
  }

  // The Health of a copy is on its token, see [_changeHealth].
  ({HealthRefusalReason? refusal}) _healToken(
    BattleMapToken token,
    Character copy,
    HealthGiven given,
  ) {
    final battleMap = this.battleMap!;
    final amount = HealingService.amountFor(copy, given);
    if (amount == null) {
      return (refusal: HealingService.refusalOf(copy, given));
    }

    final replaced = _healings.remove(given.replacesId);
    final step = replaced?.step;
    final isUndone = step != null && battleMap.isUndone(step);
    final int firstGained = isUndone ? 0 : replaced?.healing.gained ?? 0;
    final before = token.health ?? 0;
    final wanted = HealingService.healthAfter(
      health: before,
      maxHealth: token.maxHealth ?? 0,
      amount: amount,
      replaced: firstGained,
    );
    final isChanged = battleMap.perform(
      ChangeBattleMapTokenHealth(tokenId: token.id, change: wanted - before),
      by: isGameMaster
          ? const BattleMapActor.gameMaster()
          : BattleMapActor.hero(actorId() ?? ''),
      turnId: () => given.turnId,
    );
    final after = battleMap.map.tokenById(token.id)?.health ?? before;
    final bonus = copy.combat.bonusHealth;
    final Healing healing = (
      gained: after - max(0, before - firstGained),
      healthBefore: replaced == null || isUndone
          ? before + bonus
          : replaced.healing.healthBefore,
    );
    _healings[given.id] = (
      healing: healing,
      step: isChanged ? battleMap.lastStep : null,
    );
    _addHealingNote(
      HealthNote.healed(
        name: given.target.name,
        before: healing.healthBefore,
        healing: amount,
        after: after + bonus,
        isFull: after == token.maxHealth,
      ),
      given,
    );
    return (refusal: null);
  }

  void _addHealingNote(HealthNote note, HealthGiven given) =>
      rollHistory.add(note, turnId: () => given.turnId);

  // Whether the sheet of [target] is not for this device to change: a hero gets
  // the damage on their own sheet even here, see [tests].
  bool _isElsewhere(RollTarget target) =>
      target.characterId != null || statsOf(target) == null;

  // Whether another device has to tell if an attack on [target] hits.
  bool asksForHit(RollTarget target) =>
      (tests?.isAtTable ?? false) &&
      isTargetHere(target) &&
      statsOf(target) == null;

  void askForHit(AttackRolled attack) => tests?.askAttack(attack);

  // Null while the attack waits for its answer.
  ({bool? isHit})? answerTo(String attackId) => tests?.answerTo(attackId);

  // Sends the damage of a hit to the device that holds the sheet of the target,
  // which takes the armour off it. False when it is not sent: the target is an
  // NPC of this device, or there is no table of tests.
  bool _sendHit(
    DiceRollResult damage, {
    required bool isPenetrating,
    String? replacesId,
    String? damageId,
    RollTarget? drainedBy,
    DamageSource? source,
  }) {
    final tests = this.tests;
    final target = damage.roll.target;
    if (tests == null || target == null || !_isElsewhere(target)) {
      return false;
    }

    final from = source ?? _sourceOf(damage);

    final id = tests.dealDamage(
      target: target,
      damage: damage.total,
      isPenetrating: isPenetrating,
      penetrating: damage.roll.penetratingBonus,
      drainedBy: drainedBy,
      spellId: from.spellId,
      isOrdinaryWeapon: from.isOrdinaryWeapon,
      replacesId: replacesId,
      damageId: damageId,
    );
    _sentHits[damage] = (
      isPenetrating: isPenetrating,
      id: id,
      drainedBy: drainedBy,
      source: from,
    );
    return true;
  }

  // A hero's Health is on their sheet, as they have only one token; that of
  // an NPC copy is on its token, its bonus Health with the copy. Returns the
  // Health before and after, with any bonus Health, and how much of the bonus
  // went, below 0 when it came back, and the step it was on the map, if any.
  // Null for a target that has no Health this device can change.
  ({int before, int after, int bonusLost, int? step})? _changeHealth(
    RollTarget target,
    int change, {
    required String? turnId,
    ({int healthLost, int bonusLost})? replaced,
    String? spellId,
  }) {
    final battleMap = this.battleMap;
    final actor = isGameMaster
        ? const BattleMapActor.gameMaster()
        : BattleMapActor.hero(actorId() ?? '');
    final token = battleMap?.map.tokenById(target.tokenId);
    if (battleMap == null || token == null) return null;

    if (token.kind == BattleMapTokenKind.npc) {
      final health = token.health;
      if (health == null) return null;

      // The bonus goes first, so a smaller reroll gives it back last.
      final bonus = npcs?.copyOf(token)?.character.combat.bonusHealth ?? 0;
      final bonusLost = change < 0
          ? min(-change, bonus)
          : replaced == null
          ? 0
          : -CharacterCombat.bonusOfGivenBack(
              change,
              healthLost: replaced.healthLost,
              bonusLost: replaced.bonusLost,
            );
      final isChanged = battleMap.perform(
        ChangeBattleMapTokenHealth(
          tokenId: token.id,
          change: change + bonusLost,
          spellId: spellId,
        ),
        by: actor,
        turnId: () => turnId,
      );
      final step = isChanged ? battleMap.lastStep : null;
      final hit = battleMap.map.tokenById(token.id) ?? token;
      final npc = bonusLost == 0 ? null : npcs?.copyOf(hit);
      if (npc != null) {
        npc.character.combat.bonusHealth = bonus - bonusLost;
        if (change < 0) npc.character.combat.noteHit();
        npcs
          ?..updateCopy(token.id, npc)
          ..onBonusLost?.call(token.id, bonusLost, turnId);
      }

      return (
        before: health + bonus,
        after: (hit.health ?? health) + bonus - bonusLost,
        bonusLost: bonusLost,
        step: step,
      );
    }

    final hero = _heroOf(token);
    if (hero == null) return null;

    final combat = hero.combat;
    int total() => combat.currentHealth + combat.bonusHealth;
    final before = total();
    final bonusBefore = combat.bonusHealth;
    if (change < 0) combat.takeDamage(-change);
    if (change > 0) {
      combat.giveBack(
        change,
        healthLost: replaced?.healthLost ?? 0,
        bonusLost: replaced?.bonusLost ?? 0,
      );
    }
    final after = total();
    if (after != before) {
      onHeroChanged?.call(hero.copyWith(combat: combat));
    }

    return (
      before: before,
      after: after,
      bonusLost: bonusBefore - combat.bonusHealth,
      step: null,
    );
  }

  void _noteHealth(
    RollTarget target, {
    required int before,
    required int damage,
    required int armor,
    required int after,
    required String? turnId,
  }) {
    rollHistory.add(
      HealthNote(
        name: target.name,
        characterId: target.characterId,
        before: before,
        damage: damage,
        armor: armor,
        after: after,
      ),
      turnId: () => turnId,
    );
  }
}
