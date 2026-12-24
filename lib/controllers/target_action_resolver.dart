//lib/controllers/target_action_resolver.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/models/table/cast_test.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/target_stats_service.dart';
import 'package:da_roller/services/target_test_service.dart';

// What the attacks and spells of one character do to the tokens they are made
// against on the battle map: what protects a target, the Health a hit takes,
// and the tests of spells. The same for a hero and for the NPCs of the game
// master.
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

  TargetActionResolver({
    required this.battleMap,
    required this.npcs,
    required this.heroById,
    this.onHeroChanged,
    required this.tests,
    required this.rollHistory,
    required this.actorId,
    this.isGameMaster = false,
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
    })
  >
  _hits = {};

  // The same for the damage sent to other devices, with its id.
  final Map<DiceRollResult, ({bool isPenetrating, String id})> _sentHits = {};

  BattleMapToken? get _actorToken {
    final id = actorId();
    final map = battleMap?.map;

    return id == null || map == null
        ? null
        : isGameMaster
        ? map.tokenById(id)
        : map.heroToken(id);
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

  // Whether a cast may be taken back: none of its targets has rolled one of
  // [testIds] yet, so nobody knows how it goes. One whose target is gone, and its
  // test with it, may be taken back too.
  bool canCancelCast(List<String> testIds) =>
      testIds.isNotEmpty && !testIds.any(tests!.hasTargetRolled);

  // The names of the targets of the last cast of [spellId] who still have to
  // roll.
  List<String> awaitedTargetsOf(String spellId) => [
    for (final request in _spellTestsOf(spellId))
      if (tests!.isAwaiting(request.id, TestSide.target)) request.target.name,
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

  // Whether [target] is dead or gone, as far as this device knows.
  bool isTargetDown(RollTarget target) {
    final token = battleMap?.map.tokenById(target.tokenId);
    if (token == null) return true;

    return switch (target.characterId) {
      null => (token.health ?? 1) <= 0,
      final id => heroById?.call(id)?.combat.currentHealth == 0,
    };
  }

  // Where the token of the one who acts stands.
  HexCell? actorCell() => _actorToken?.cell;

  // Puts that token back on [cell]. [onSettled] hears whether it stands there.
  // It may hear true after false, see BattleMapController.perform.
  void returnActorTo(HexCell cell, void Function(bool isBack) onSettled) {
    final token = _actorToken;
    final id = actorId();
    if (token == null || id == null) return onSettled(false);
    // As after an undo of the walk: its metres are spent all the same.
    if (token.cell == cell) return onSettled(true);

    final battleMap = this.battleMap!;
    final isMoved = battleMap.perform(
      MoveBattleMapToken(tokenId: token.id, to: cell),
      by: isGameMaster
          ? const BattleMapActor.gameMaster()
          : BattleMapActor.hero(id),
      // The walk itself may be refused too: the token stands there without the
      // way back then.
      onSettled: (isBack, _) =>
          onSettled(isBack || battleMap.map.tokenById(token.id)?.cell == cell),
    );
    if (!isMoved) onSettled(false);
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

  // Takes the damage of a hit, less the armour of the target, off its Health,
  // and notes it in the history of this device. [attackId] is TurnAttack.id,
  // null for a spell.
  void hitTarget(
    DiceRollResult damage, {
    required bool isPenetrating,
    String? attackId,
  }) {
    if (_sendHit(damage, isPenetrating: isPenetrating, damageId: attackId)) {
      return;
    }

    if (damage.roll.target case final target?) {
      _hit(damage, target, damage.total, isPenetrating: isPenetrating);
    }
  }

  // Takes the damage another device dealt to an NPC of this one. Does nothing
  // and returns false for any other target.
  bool takeDamage(DamageDealt event) {
    final target = event.target;
    if (target.characterId != null || statsOf(target) == null) return false;

    final replacesId = event.replacesId;
    if (replacesId != null && _hits.containsKey(replacesId)) {
      _replaceHit(replacesId, event.id, target, event.damage);
    } else {
      _hit(event.id, target, event.damage, isPenetrating: event.isPenetrating);
    }
    return true;
  }

  void _hit(
    Object key,
    RollTarget target,
    int damage, {
    required bool isPenetrating,
  }) {
    final stats = statsOf(target);
    if (stats == null) return;

    final healthLost = stats.healthLost(damage, isPenetrating: isPenetrating);
    final health = _changeHealth(target, -healthLost);
    if (health == null) return;

    _hits[key] = (
      isPenetrating: isPenetrating,
      healthLost: health.before - health.after,
      bonusLost: health.bonusLost,
      healthBefore: health.before,
      step: health.step,
    );
    _noteHealth(
      target,
      before: health.before,
      damage: damage,
      armor: stats.armorAgainst(isPenetrating: isPenetrating),
      after: health.after,
    );
  }

  // The damage each target takes from one roll, as the secondary targets of
  // a spell share one. A hero gets it on their own sheet, an NPC of this device
  // on its token, and the device of another NPC gets it from the table. A reroll
  // of the shared roll changes none of them.
  void hitTargets(List<TargetHit> hits, {required bool isPenetrating}) {
    for (final (:target, :damage) in hits) {
      if (_isElsewhere(target)) {
        tests?.dealDamage(
          target: target,
          damage: damage,
          isPenetrating: isPenetrating,
        );
        continue;
      }

      final stats = statsOf(target);
      if (stats == null) continue;

      final healthLost = stats.healthLost(damage, isPenetrating: isPenetrating);
      final health = _changeHealth(target, -healthLost);
      if (health == null) continue;

      _noteHealth(
        target,
        before: health.before,
        damage: damage,
        armor: stats.armorAgainst(isPenetrating: isPenetrating),
        after: health.after,
      );
    }
  }

  // A reroll of the damage of a hit replaces it: the target gets back
  // what the first roll took, then loses what the new one deals. The note
  // counts from the Health before the first roll. An undo of the hit on the map
  // has given the Health back already, but not the bonus.
  void rerollHit(DiceRollResult first, DiceRollResult reroll) {
    final sent = _sentHits.remove(first);
    if (sent != null) {
      _sendHit(reroll, isPenetrating: sent.isPenetrating, replacesId: sent.id);
      return;
    }

    if (reroll.roll.target case final target?) {
      _replaceHit(first, reroll, target, reroll.total);
    }
  }

  void _replaceHit(Object first, Object key, RollTarget target, int damage) {
    final hit = _hits[first];
    if (hit == null) return;

    final stats = statsOf(target);
    if (stats == null) return;

    final healthLost = stats.healthLost(
      damage,
      isPenetrating: hit.isPenetrating,
    );
    final step = hit.step;
    final isUndone = step != null && (battleMap?.isUndone(step) ?? false);
    final stillLost = isUndone ? hit.bonusLost : hit.healthLost;
    final health = _changeHealth(
      target,
      stillLost - healthLost,
      replaced: (healthLost: stillLost, bonusLost: hit.bonusLost),
    );
    if (health == null) return;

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
    );
    _noteHealth(
      target,
      before: healthBefore,
      damage: damage,
      armor: stats.armorAgainst(isPenetrating: hit.isPenetrating),
      after: health.after,
    );
  }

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
  }) {
    final tests = this.tests;
    final target = damage.roll.target;
    if (tests == null || target == null || !_isElsewhere(target)) {
      return false;
    }

    final id = tests.dealDamage(
      target: target,
      damage: damage.total,
      isPenetrating: isPenetrating,
      replacesId: replacesId,
      damageId: damageId,
    );
    _sentHits[damage] = (isPenetrating: isPenetrating, id: id);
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
    ({int healthLost, int bonusLost})? replaced,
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
        ),
        by: actor,
      );
      final step = isChanged ? battleMap.lastStep : null;
      final hit = battleMap.map.tokenById(token.id) ?? token;
      final npc = bonusLost == 0 ? null : npcs?.copyOf(hit);
      if (npc != null) {
        npc.character.combat.bonusHealth = bonus - bonusLost;
        npcs?.updateCopy(token.id, npc);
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
    );
  }
}
