//lib/controllers/spell_effects_controller.dart

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/battle_rules.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_death.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/models/spells/spell_cast.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/spell_effect_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/services/target_test_service.dart';

// A cast whose targets are still rolling their tests.
class _OpenCast {
  final SpellCast cast;
  final SpellEffectRule rule;
  final BattleMapToken caster;
  final BattleMapActor by;

  // The turn it was cast in, for the map and for those it knocks down.
  final String? turnId;

  // The effect of the cast on a target.
  final SpellEffect Function(String targetId, {required bool isResisted})
  effectOn;

  // Whether the sheet of the caster keeps track of the spell.
  final bool hasRecord;

  // The main target of a cast with one, else null.
  final String? mainId;

  // The tests that go on, by the tokens of the targets.
  final Map<String, String> openTests;

  // Those of the tests this device already knows of: a request takes a moment to
  // come, even its own.
  final Set<String> knownTests = {};

  // Those who have rolled, and whether they passed, until it is dealt with.
  final Map<String, bool> rolled = {};

  // The Dragon Dice of their tests.
  final Map<String, int> dragonDice = {};

  // Those who have failed, for a spell that moves them all at once.
  final Set<String> failed = {};

  // Whether what the sheet keeps of it stands, though it works on nobody.
  bool hasPut;
  bool isOver = false;

  _OpenCast({
    required this.cast,
    required this.rule,
    required this.caster,
    required this.by,
    required this.turnId,
    required this.effectOn,
    required this.hasRecord,
    required this.mainId,
    required this.openTests,
    this.hasPut = false,
  });
}

// Keeps what the spells do to their targets on the tokens of the battle map, and
// the sheets of this device in step with it, whatever screen is open: a cast puts
// its effects there once the targets have rolled their tests, its upkeep makes them
// longer, and its end on the sheet of the caster ends them. The heroes and the
// copies of the NPCs get their numbers from what is on their tokens.
//
// It tells its listeners when it has changed a hero. It must hear of the changes of
// the map before EncounterTurnsController does, so a turn that starts finds the
// effects as they are in it.
class SpellEffectsController extends ChangeNotifier {
  final BattleMapController battleMap;
  final NpcRosterController npcs;
  final DeviceHeroes heroes;
  final TargetTestsController? tests;

  // See BattleRules.resolvesAttacks.
  final bool resolvesAttacks;

  final List<_OpenCast> _open = [];

  // The opposed tests that go on against the casts only the sheet of the caster keeps,
  // such as Levitate: the caster and the id of the cast, by the id of the test.
  final Map<String, ({BattleMapToken caster, String castId})> _opposed = {};

  // The casts of each sheet of this device whose effects are on the map, with the
  // rounds they had when it was kept last, by the token of an NPC or the id of a
  // hero.
  final Map<String, Map<String, int?>> _kept = {};

  // The tokens whose own spells were put on the map as they came to it.
  final Set<String> _met = {};

  // CharacterCombat.hitsTaken of each sheet when it was kept last.
  final Map<String, int> _hits = {};

  // The Health of each hero when they were kept last.
  final Map<String, int> _health = {};

  bool _isTidying = false;
  bool _isFollowingMap = false;
  bool _isDisposed = false;

  SpellEffectsController({
    required this.battleMap,
    required this.npcs,
    required this.heroes,
    this.tests,
    this.resolvesAttacks = BattleRules.resolvesAttacks,
  }) {
    battleMap.addListener(_onMapChanged);
    tests?.addListener(_onTestsChanged);
    heroes
      ..prepare = _withEffects
      ..onKept = _onHeroKept;
    npcs
      ..prepareCopy = ((npc, token) =>
          npc.copyWith(character: _withEffectsOf(npc.character, token.id)))
      ..onCopyKept = _onKept;
  }

  // -- The sheets -------------------------------------------------------------

  Character _withEffects(Character hero) =>
      _withEffectsOf(hero, battleMap.map.heroToken(hero.id)?.id);

  // [character] with what is on their token now, the same object when nothing has
  // changed.
  Character _withEffectsOf(Character character, String? tokenId) {
    final map = battleMap.map;
    final effects = tokenId == null || map.tokenById(tokenId) == null
        ? null
        : SpellEffectService.effectsOn(map, tokenId);
    final isSame = const ListEquality<TokenEffect>().equals(
      character.combat.tokenEffects,
      effects,
    );

    return ActiveSpellService.withAttributeEffects(
      isSame
          ? character
          : character.copyWith(
              combat: character.combat.copyWith()..tokenEffects = effects,
            ),
    );
  }

  void _onHeroKept(Character hero) {
    final health = hero.combat.currentHealth;
    final isHurt =
        hero.combat.hitsTaken > (_hits[hero.id] ?? 0) &&
        health < (_health[hero.id] ?? health);
    // The rewind of a turn takes back the change of the map too.
    final hasRisen =
        !heroes.isBringingBack && health > (_health[hero.id] ?? health);
    _health[hero.id] = health;
    _later(() => _tellHealth(hero.id, isHurt: isHurt));
    if (hasRisen) _later(() => _tellRisen(hero.id));
    _onKept(hero.id, hero);
  }

  // The map does not know the Health of a hero, so it hears when that sets off a spell
  // on them, or brings them back.
  //
  // TODO: Compare the Health with the map also when the connection is back and after a
  // rewind. It is told once: if that is not sent, or its turn is taken back while the
  // damage stays, Life Ward does not work, nor the blast of a Walking Bomb on a hero.
  void _tellHealth(String heroId, {required bool isHurt}) {
    final map = battleMap.map;
    final token = map.heroToken(heroId);
    final health = heroes.byId(heroId)?.combat.currentHealth;
    if (token == null || health == null) return;

    for (final effect in map.effectsOn(token.id)) {
      final ward = spellEffectRules[effect.ruleId]?.ward;
      if (ward == null) continue;

      final isLow = health < ward.below;
      if (effect.isFired != isLow && (isHurt || !isLow)) {
        battleMap.perform(
          FireSpellWard(effect.castId, targetId: token.id, isFired: isLow),
          by: _actorOf(token),
        );
      }
    }

    final dying = map.deathById(SpellDeath.idOf(token.id, isDying: true));
    if (health > 0 && (dying?.isAwaited ?? false)) {
      battleMap.perform(
        TellHeroDying(token.id, spellId: null),
        by: _actorOf(token),
      );
    }
  }

  // One the game master has marked dead has Health again, and may be marked once more.
  // Any rise of their Health tells of it: the mark may have come while the sheet still
  // had some.
  void _tellRisen(String heroId) {
    final token = battleMap.map.heroToken(heroId);
    if (token == null || battleMap.map.deathById(token.id) == null) return;

    battleMap.perform(TellHeroRisen(token.id), by: _actorOf(token));
  }

  // The damage of the spell [spellId] has just taken the last Health of the hero.
  void heroFelled(String heroId, String spellId) {
    if (!(spellEffectRules[spellId]?.death?.isOfOwnDamage ?? false)) return;

    _later(() {
      final token = battleMap.map.heroToken(heroId);
      if (token == null || heroes.byId(heroId)?.combat.currentHealth != 0) {
        return;
      }
      battleMap.perform(
        TellHeroDying(token.id, spellId: spellId),
        by: _actorOf(token),
      );
    });
  }

  // The sheet has changed: what it tells of its casts goes to the map. Not at once,
  // as the map may be telling of a change itself.
  //
  // TODO: Know the spells of a hero who was imported in the middle of a fight. The
  // first change of their sheet may not reach the map: [_kept] has nothing for them
  // yet, because the import puts the hero in the list past the roster
  // (CharacterSelectionScreen._saveCharacter), so nothing calls this method. When the
  // first change ends a spell, there is nothing to compare with, [_endCast] is not
  // called, and the effect stays on its target. A change of the rounds is lost in the
  // same way. Any change of the sheet before that one hides the problem.
  // For example, a mage has Haste on an ally. After an import the mage ends Haste as
  // the first thing they do: it is gone from their sheet, but the ally keeps it.
  // To see it: at a table with another device, start a fight, cast Haste on an ally
  // and export the mage. Restart the app of the mage, import the file, come to the
  // table, open the mage and end Haste before anything else. The token of the ally
  // still has the star of the spell on every device. This was found in the code, not
  // seen in the app.
  void _onKept(String sheetId, Character character) {
    final hits = character.combat.hitsTaken;
    if (hits > (_hits[sheetId] ?? 0)) _later(() => _wake(sheetId));
    _hits[sheetId] = hits;

    final before = _kept[sheetId] ?? const {};
    final now = {
      for (final spell in character.combat.spells)
        if (spell.isOnMap) ?spell.castId: spell.roundsLeft,
    };
    _kept[sheetId] = now;
    // What is cast from now on goes to the map by itself.
    if (!_isFollowingMap) {
      if (_tokenOf(sheetId)?.id case final tokenId?) _met.add(tokenId);
    }

    for (final MapEntry(key: castId, value: rounds) in before.entries) {
      if (!now.containsKey(castId)) {
        final isByHand = character.combat.endedCastIds.contains(castId);
        _later(() => _endCast(sheetId, castId, isByHand: isByHand));
      } else if (now[castId] case final left? when left != rounds) {
        // The map counts the rounds of a fight by itself.
        if (left > (rounds ?? 0) || !_isFightOn) {
          _later(() => _setRounds(sheetId, castId));
        }
      }
    }
  }

  // Damage has just reached them. The map wakes the copies of the NPCs by itself once
  // their Health falls, so for them it is only the bonus Health.
  void _wake(String sheetId) {
    final token = _tokenOf(sheetId);
    if (token == null) return;

    for (final effect in battleMap.map.effects) {
      if (effect.targetId != token.id || !effect.endsOnDamage) continue;

      battleMap.perform(
        ResistSpellEffect(
          castId: effect.castId,
          targetId: token.id,
          turn: null,
          hasPassed: true,
        ),
        by: _actorOf(token),
      );
    }
  }

  bool get _isFightOn => battleMap.map.encounter?.hasBegun ?? false;

  void _later(VoidCallback change) {
    unawaited(
      Future.microtask(() {
        if (!_isDisposed) change();
      }),
    );
  }

  // The token of a sheet of this device, or null when it is not on the map.
  BattleMapToken? _tokenOf(String sheetId) =>
      battleMap.map.heroToken(sheetId) ?? battleMap.map.tokenById(sheetId);

  static BattleMapActor _actorOf(BattleMapToken token) => switch (token.kind) {
    BattleMapTokenKind.hero => BattleMapActor.hero(token.sourceId),
    BattleMapTokenKind.npc => const BattleMapActor.gameMaster(),
  };

  // Null when the sheet is not on this device.
  Character? _characterOf(BattleMapToken token) => switch (token.kind) {
    BattleMapTokenKind.hero => heroes.byId(token.sourceId),
    BattleMapTokenKind.npc => npcs.copyOf(token)?.character,
  };

  // The sheet of the token, null when it is not on this device.
  Character? characterOf(BattleMapToken token) => _characterOf(token);

  // Changes the combat state of the one [token] stands for in place.
  void changeSheet(BattleMapToken token, void Function(Character) change) =>
      _changeSheet(token, change);

  void _changeSheet(BattleMapToken token, void Function(Character) change) {
    switch (token.kind) {
      case BattleMapTokenKind.hero:
        final hero = heroes.byId(token.sourceId);
        if (hero == null) return;

        change(hero);
        heroes.update(hero.copyWith());
        notifyListeners();
      case BattleMapTokenKind.npc:
        final npc = npcs.copyOf(token);
        if (npc == null) return;

        change(npc.character);
        npcs.updateCopy(token.id, npc);
    }
  }

  // The caster has ended the spell, or it is over by itself.
  void _endCast(String sheetId, String castId, {required bool isByHand}) {
    final token = _tokenOf(sheetId);
    if (token == null || !_isOnMap(castId)) return;

    battleMap.perform(
      RemoveSpellEffects(castId, isOverByItself: !isByHand),
      by: _actorOf(token),
    );
  }

  void _setRounds(String sheetId, String castId) {
    final token = _tokenOf(sheetId);
    final record = token == null ? null : _recordOf(token, castId);
    final rounds = record?.roundsLeft;
    final onMap = _onMap(castId);
    if (token == null || rounds == null || onMap == null) return;
    if ((battleMap.map.roundsLeftOf(onMap) ?? onMap.rounds) == rounds) return;

    battleMap.perform(
      SetSpellEffectRounds(
        castId: castId,
        rounds: rounds,
        hasUpkeep: _hasUpkeep(record!),
      ),
      by: _actorOf(token),
    );
  }

  static bool _hasUpkeep(ActiveSpell record) =>
      record.upkeep != null && record.extensionsLeft != 0;

  ActiveSpell? _recordOf(BattleMapToken token, String castId) =>
      _characterOf(token)?.combat.spells
          .firstWhereOrNull((spell) => spell.castId == castId);

  // The zone of the cast, or its effect on any of the targets.
  // One that has still to do something because of a death is there too.
  LastingSpell? _onMap(String castId) =>
      battleMap.map.zoneOf(castId) ??
      battleMap.map.effects.firstWhereOrNull(
        (effect) => effect.castId == castId,
      ) ??
      battleMap.map.deaths
          .map((death) => death.reactionOf(castId)?.effect)
          .nonNulls
          .firstOrNull;

  bool _isOnMap(String castId) => _onMap(castId) != null;

  // -- The map ----------------------------------------------------------------

  void _onMapChanged() {
    if (_isDisposed) return;

    var hasChanged = false;
    _isFollowingMap = true;
    for (final hero in heroes.all) {
      _health.putIfAbsent(hero.id, () => hero.combat.currentHealth);
      _hits.putIfAbsent(hero.id, () => hero.combat.hitsTaken);
      final now = _withEffects(hero);
      if (identical(now, hero)) continue;

      heroes.update(now);
      hasChanged = true;
    }
    _isFollowingMap = false;
    if (hasChanged) notifyListeners();
    _tidyLater();
  }

  void _tidyLater() {
    if (_isTidying) return;

    _isTidying = true;
    _later(() {
      _isTidying = false;
      _tidy();
    });
  }

  // Once all who follow the map have dealt with its change.
  void _tidy() {
    final map = battleMap.map;
    final encounter = map.encounter;
    _open.removeWhere((open) => encounter?.isRewound(open.turnId) ?? false);
    _met.removeWhere((id) => map.tokenById(id) == null);

    for (final token in map.tokens) {
      final character = _characterOf(token);
      if (character == null) continue;

      _dropGone(token, character);
      if (_met.add(token.id)) _putOwn(token, character);
    }
    _dropOfAbsent();
  }

  // The zone of the cast is gone, or its effects from all its targets, as when the
  // game master has ended them, the spell of somebody else came to the table first, or a new cast
  // took their place while they waited for the upkeep: there is nothing to keep up.
  void _dropGone(BattleMapToken token, Character character) {
    final gone = [
      for (final spell in character.combat.spells)
        if (spell.isOnMap && !_isOnMap(spell.castId ?? '')) spell,
    ];
    if (gone.isEmpty) return;

    _changeSheet(token, (character) {
      gone.forEach(character.combat.removeSpell);
    });
  }

  // The same for the heroes whose token has left the map with what was on it.
  void _dropOfAbsent() {
    for (final hero in heroes.all) {
      if (battleMap.map.heroToken(hero.id) != null) continue;

      final gone = [
        for (final spell in hero.combat.spells)
          if (spell.isOnMap && !_isOnMap(spell.castId ?? '')) spell,
      ];
      if (gone.isEmpty) continue;

      gone.forEach(hero.combat.removeSpell);
      heroes.update(hero.copyWith());
      notifyListeners();
    }
  }

  // The spells one had on themselves or around them before their token came to the
  // map.
  void _putOwn(BattleMapToken token, Character character) {
    for (final record in [...character.combat.spells]) {
      final spell = findSpellById(record.spellId);
      if (spell == null ||
          spell.type == SpellType.attack ||
          !ActiveSpellService.isPutOnTokens(record.spellId) ||
          (spellEffectRules[record.spellId]?.isForOthers ?? false) ||
          !record.onSelf ||
          record.isOnMap ||
          record.needsUpkeep) {
        continue;
      }

      final zoneRule = spellZoneRules[record.spellId];
      // Nobody knows where on the map it is.
      if (zoneRule != null &&
          !zoneRule.isAroundCaster &&
          !zoneRule.startsAtCaster) {
        continue;
      }

      final castId = record.castId ?? const Uuid().v4();
      final effectOn = _effectMaker(
        castId: castId,
        spell: spell,
        step: record.step,
        record: record,
        token: token,
        caster: character,
      );
      final isPut = battleMap.perform(
        zoneRule == null
            ? PutSpellEffects([effectOn(token.id, isResisted: false)])
            : PutSpellZone(
                _zoneLike(
                  effectOn(token.id, isResisted: false),
                  token,
                  zoneRule.startsAtCaster ? token.cell : null,
                ),
              ),
        by: _actorOf(token),
      );
      _changeSheet(token, (character) {
        if (isPut || _isOnMap(castId)) {
          character.combat.putSpellOnMap(record, castId);
        } else if (battleMap.map
            .effectsOn(token.id)
            .any((effect) => effect.spellId == record.spellId)) {
          // Somebody has cast the same on them already.
          character.combat.removeSpell(record);
        }
      });
    }
  }

  // -- Casts ------------------------------------------------------------------

  // What a cast of [spell] gives each of its targets, with the numbers of [caster]
  // as they are now. [record] is what the sheet of the caster keeps of it, null for
  // a spell it keeps no track of.
  static SpellEffect Function(String targetId, {required bool isResisted})
  _effectMaker({
    required String castId,
    required Spell spell,
    required int step,
    required ActiveSpell? record,
    required BattleMapToken token,
    required Character caster,
  }) {
    // The spell itself adds to it by its rule.
    final bonus = ActiveSpellService.spellsInEffect(caster)
        .where((one) => one.spell.id != spell.id)
        .total((modifiers) => modifiers.spellpower);
    final rounds = record == null
        ? spellEffectRules[spell.id]?.rounds
        : record.roundsLeft;
    final span = record?.isOfMinutes ?? false
        ? SpellEffectSpan.minutes
        : rounds != null
        ? SpellEffectSpan.rounds
        : record?.endsWithEncounter ?? false
        ? SpellEffectSpan.encounter
        : SpellEffectSpan.untilRemoved;

    return (targetId, {required isResisted}) => SpellEffect(
      castId: castId,
      spellId: spell.id,
      step: step,
      casterId: token.id,
      targetId: targetId,
      magic: SpellRollService.attributeValue(
        caster.attributes,
        SpellRollService.magicAttribute,
      ),
      spellpower: SpellRollService.spellpower(spell, caster.attributes) + bonus,
      willpower: SpellRollService.attributeValue(
        caster.attributes,
        SpellRollService.willpowerAttribute,
      ),
      isResisted: isResisted,
      span: span,
      rounds: rounds,
      hasUpkeep: record != null && _hasUpkeep(record),
      endsOnDamage: spellEffectRules[spell.id]?.turn?.isSleep ?? false,
    );
  }

  // The zone of a cast that would give [effect] to its targets.
  static SpellZone _zoneLike(
    SpellEffect effect,
    BattleMapToken caster,
    HexCell? center,
  ) => SpellZone(
    castId: effect.castId,
    spellId: effect.spellId,
    step: effect.step,
    casterId: caster.id,
    casterSide: caster.side,
    magic: effect.magic,
    spellpower: effect.spellpower,
    span: effect.span,
    rounds: effect.rounds,
    hasUpkeep: effect.hasUpkeep,
    center: center,
    radius: spellZoneRules[effect.spellId]!.radius,
  );

  // The one with the token [casterId] has cast a spell. Without a token it stays on
  // their sheet alone. It does nothing to those [spared], by the ids of their tokens.
  // [castFrom] is where they stood at the cast, when it had to wait. Null for where they
  // are now.
  void cast(
    SpellCast cast, {
    required String? casterId,
    required Character character,
    Set<String> spared = const {},
    HexCell? castFrom,
  }) {
    final spell = cast.spell;
    final rule = spell.isCustom ? null : spellEffectRules[spell.id];
    final map = battleMap.map;
    final token = casterId == null ? null : map.tokenById(casterId);
    final zoneRule = spell.isCustom ? null : spellZoneRules[spell.id];
    if (token == null) return;
    if (rule == null && zoneRule == null) {
      if (spell.test?.isOpposed ?? false) {
        for (final testId in cast.testIds.values) {
          _opposed[testId] = (caster: token, castId: cast.id);
        }
      }
      return;
    }

    // The turn was taken back while the dice rolled.
    final turnId = tests?.turnId ?? battleMap.turnId;
    if (map.encounter?.isRewound(turnId) ?? false) return;

    final record = character.combat.spells.firstWhereOrNull(
      (record) => record.castId == cast.id,
    );
    final effectOn = _effectMaker(
      castId: cast.id,
      spell: spell,
      step: cast.step,
      record: record,
      token: token,
      caster: character,
    );
    final center = zoneRule?.isAroundCaster ?? true
        ? null
        : zoneRule!.startsAtCaster
        ? castFrom ?? token.cell
        : cast.place;
    // Without a place it is not on the map, and the sheet alone keeps it.
    if (zoneRule != null && (zoneRule.isAroundCaster || center != null)) {
      final isPut = battleMap.perform(
        PutSpellZone(
          _zoneLike(
            effectOn(token.id, isResisted: false),
            token,
            center,
          ).copyWith(
            // They have paid for the cast, and with it for the zone.
            paidShields: [
              for (final id in spared)
                if (map.shieldOn(id) case final castId?)
                  (tokenId: id, castId: castId),
            ],
          ),
        ),
        by: _actorOf(token),
        turnId: () => turnId,
      );
      if (record != null) {
        _changeSheet(token, (character) {
          final record = _recordIn(character, cast.id);
          if (record == null) return;

          isPut
              ? character.combat.putSpellOnMap(record, cast.id)
              : character.combat.removeSpell(record);
        });
      }
      // The one from before goes on.
      if (!isPut) return;
    }
    if (rule == null) return;

    final targets = [
      for (final target in _targetsOf(cast, rule, token))
        if (!spared.contains(target.id)) target,
    ];
    if (targets.isEmpty && spared.isEmpty) return;

    if (rule.fall == SpellFall.everyone) {
      for (final target in targets) {
        _knockDown(cast.id, target, rule, turnId);
      }
    }
    if (rule.throws == SpellThrow.away) {
      _throw(cast, rule, token, _actorOf(token), turnId, [
        for (final target in targets) target.id,
      ]);
    }

    final hasTest = spell.test?.isAskedOnCast ?? false;
    final open = _OpenCast(
      cast: cast,
      rule: rule,
      caster: token,
      by: _actorOf(token),
      turnId: turnId,
      effectOn: effectOn,
      hasRecord: record != null,
      mainId: rule.isEndedByMainTarget ? _mainIdOf(cast) : null,
      openTests: hasTest
          ? {for (final target in targets) target.id: ?cast.testIds[target.id]}
          : {},
      hasPut: zoneRule != null,
    );
    if (hasTest) {
      if (open.openTests.isEmpty && spared.isEmpty) return;

      _open.add(open);
    } else {
      open.rolled.addAll({for (final target in targets) target.id: false});
    }
    _settle(open);
  }

  // On whom [cast] works, those the caster did not pick by hand too.
  List<BattleMapToken> targetsOf(SpellCast cast, BattleMapToken caster) {
    final rule = cast.spell.isCustom ? null : spellEffectRules[cast.spell.id];

    return rule == null
        ? [
            for (final target in [?cast.target, ...cast.secondaries])
              ?_tokenOfTarget(target),
          ]
        : _targetsOf(cast, rule, caster);
  }

  List<BattleMapToken> _targetsOf(
    SpellCast cast,
    SpellEffectRule rule,
    BattleMapToken caster,
  ) {
    final map = battleMap.map;
    // It lasts on the caster, and reaches the others from there.
    if (rule.auraRadius != null || rule.isOnCasterOnly) return [caster];

    final spell = cast.spell;
    final picked = [
      for (final target in [?cast.target, ...cast.secondaries])
        ?_tokenOfTarget(target),
    ];
    // Nobody was picked on the map: a spell that helps works on the allies in its
    // circle, or on the caster. Whom an attack is on only the player knows.
    if (picked.isEmpty) {
      if (spell.type == SpellType.attack || rule.isForOthers) return const [];

      if (spell.area case CircleAroundCaster(:final radius)) {
        picked.addAll(
          map.tokens.where(
            (token) =>
                token.side == caster.side &&
                !token.isDefeated &&
                BattleMap.metersBetween(token.cell, caster.cell) <= radius,
          ),
        );
      }
    }
    if ((picked.isEmpty || rule.includesCaster) && !picked.contains(caster)) {
      picked.add(caster);
    }
    return picked;
  }

  // Without an area picked on the map the only target is the main one.
  String? _mainIdOf(SpellCast cast) =>
      cast.mainTargetId ??
      switch (cast.target) {
        final target? => _tokenOfTarget(target)?.id,
        null => null,
      };

  // A hero picked without the map has no token in the target.
  BattleMapToken? _tokenOfTarget(RollTarget target) =>
      battleMap.map.tokenById(target.tokenId) ??
      switch (target.characterId) {
        final id? => battleMap.map.heroToken(id),
        null => null,
      };

  void _onTestsChanged() {
    if (_isDisposed) return;

    // At once, as a settled test may be closed right after. What comes of it has to
    // wait: the map may be telling of a change now.
    for (final open in _open) {
      if (_readTests(open)) _later(() => _settle(open));
    }
    _opposed.removeWhere((testId, cast) {
      final outcome = tests!.outcomeOf(testId);
      if (outcome is! TestWon) return false;

      if (outcome.winner == TestSide.target) _later(() => _loseCast(cast));
      return true;
    });
  }

  // The target has won the opposed test, so the caster holds nothing.
  void _loseCast(({BattleMapToken caster, String castId}) cast) {
    if (_recordOf(cast.caster, cast.castId) == null) return;

    _changeSheet(cast.caster, (character) {
      final record = _recordIn(character, cast.castId);
      if (record != null) character.combat.removeSpell(record);
    });
  }

  // Whether something has changed.
  bool _readTests(_OpenCast open) {
    final tests = this.tests!;
    var hasChanged = false;

    for (final MapEntry(key: targetId, value: testId)
        in open.openTests.entries.toList()) {
      final outcome = tests.outcomeOf(testId);
      if (outcome != null) open.knownTests.add(testId);
      if (outcome is! TestWon) {
        // It is gone once nobody waits for it any more: it came to nothing.
        if (outcome != null || !open.knownTests.contains(testId)) continue;
      }

      open.openTests.remove(targetId);
      if (outcome case TestWon(:final winner)) {
        open.rolled[targetId] = winner == TestSide.target;
        final roll = tests.rollOf(testId, TestSide.target);
        if (roll != null) open.dragonDice[targetId] = roll.dragonDie;
      }
      hasChanged = true;
    }
    return hasChanged;
  }

  void _settle(_OpenCast open) {
    if (open.isOver) return;

    final isRewound = battleMap.map.encounter?.isRewound(open.turnId) ?? false;
    // The caster has ended the spell already.
    final isEnded =
        open.hasRecord && _recordOf(open.caster, open.cast.id) == null;
    if (isRewound || isEnded) {
      _close(open);
      return;
    }

    if (open.mainId case final mainId?) {
      if (open.openTests.containsKey(mainId)) return;

      if (open.rolled[mainId] == true) {
        final others = [...open.openTests.values];
        open.openTests.clear();
        open.rolled.removeWhere((id, _) => id != mainId);
        for (final testId in others) {
          tests?.cancel(testId);
        }
      } else {
        // Whoever else passes is free of it.
        open.rolled.removeWhere((id, hasPassed) => hasPassed);
      }
    }

    _applyTo(open);
    if (open.openTests.isNotEmpty) return;

    _close(open);
    if (open.failed.isNotEmpty) {
      _throw(
        open.cast,
        open.rule,
        open.caster,
        open.by,
        open.turnId,
        open.failed,
      );
    }
    // It works on nobody, or they all had the spell already.
    if (open.hasRecord && !open.hasPut) {
      _changeSheet(open.caster, (character) {
        final record = _recordIn(character, open.cast.id);
        if (record != null) character.combat.removeSpell(record);
      });
    }
  }

  void _close(_OpenCast open) {
    open.isOver = true;
    _open.remove(open);
  }

  // What the cast does to those who have rolled.
  void _applyTo(_OpenCast open) {
    final rule = open.rule;
    final rolled = {...open.rolled};
    open.rolled.clear();

    final failed = [
      for (final MapEntry(key: targetId, value: hasPassed) in rolled.entries)
        if (!hasPassed) targetId,
    ];
    for (final targetId in switch (rule.fall) {
      SpellFall.thoseWhoFail => failed,
      SpellFall.nobody || SpellFall.everyone => const <String>[],
    }) {
      if (battleMap.map.tokenById(targetId) case final target?) {
        _knockDown(open.cast.id, target, rule, open.turnId);
      }
    }
    if (rule.throws case SpellThrow.toEdge || SpellThrow.toMiddle) {
      open.failed.addAll(failed);
    }
    for (final targetId in failed) {
      _hurtByDie(open, targetId);
    }
    if (rule.isLeftByZone) return;

    final effects = [
      for (final MapEntry(key: targetId, value: hasPassed) in rolled.entries)
        if ((hasPassed ? rule.resisted : rule.modifiers) != null)
          open.effectOn(targetId, isResisted: hasPassed),
    ];
    if (effects.isEmpty) return;

    final isPut = battleMap.perform(
      PutSpellEffects(effects),
      by: open.by,
      turnId: () => open.turnId,
    );
    if (!isPut) return;

    open.hasPut = true;
    if (!open.hasRecord) return;

    _changeSheet(open.caster, (character) {
      final record = _recordIn(character, open.cast.id);
      if (record != null && !record.isOnMap) {
        character.combat.putSpellOnMap(record, open.cast.id);
      }
    });
  }

  // Half the Magic of the caster, for a target whose Dragon Die was low.
  void _hurtByDie(_OpenCast open, String targetId) {
    final most = open.rule.halfMagicUpToDragonDie;
    final dragonDie = open.dragonDice[targetId];
    final target = battleMap.map.tokenById(targetId);
    if (most == null || dragonDie == null || target == null) return;

    final damage = SpellRollService.halfMagic(
      open.effectOn(targetId, isResisted: false).magic,
    );
    if (dragonDie > most || !resolvesAttacks || damage == 0) return;

    tests?.dealDamage(
      target: _rollTargetOf(target),
      damage: damage,
      isPenetrating: true,
      damageId: '${open.cast.id} $targetId',
      turnId: open.turnId,
    );
  }

  // Moves the tokens [targetIds] the way the spell throws them, all at once.
  void _throw(
    SpellCast cast,
    SpellEffectRule rule,
    BattleMapToken caster,
    BattleMapActor by,
    String? turnId,
    Iterable<String> targetIds,
  ) {
    // The caster may have moved while the targets rolled.
    final own = battleMap.map.tokenById(caster.id)?.cell;
    final area = cast.spell.area;
    final center = area is CircleAtPoint ? cast.place : own;
    if (center == null) return;

    battleMap.perform(
      MoveTokensBySpell(
        castId: cast.id,
        spellId: cast.spell.id,
        casterId: caster.id,
        center: center,
        move: switch (rule.throws) {
          SpellThrow.nowhere => throw StateError('It throws nobody.'),
          SpellThrow.away => SpellMove.away,
          SpellThrow.toEdge => SpellMove.toEdge,
          SpellThrow.toMiddle => SpellMove.toMiddle,
        },
        meters:
            rule.throwMeters ??
            switch (area) {
              CircleAtPoint(:final radius) => radius,
              _ => 0,
            },
        targetIds: [...targetIds],
      ),
      by: by,
      turnId: () => turnId,
    );
  }

  static RollTarget _rollTargetOf(BattleMapToken token) => RollTarget(
    name: token.label,
    tokenId: token.id,
    characterId: token.kind == BattleMapTokenKind.hero ? token.sourceId : null,
  );

  static ActiveSpell? _recordIn(Character character, String castId) => character
      .combat
      .spells
      .firstWhereOrNull((spell) => spell.castId == castId);

  void _knockDown(
    String castId,
    BattleMapToken target,
    SpellEffectRule rule,
    String? turnId,
  ) => tests?.knockDown(
    KnockedDown(
      castId: castId,
      target: _rollTargetOf(target),
      losesPrepared: rule.losesPrepared,
      turnId: turnId,
    ),
  );

  // -- Ending by hand ---------------------------------------------------------

  // Ends the effect on its target. Null when [by] may not: only the game master
  // ends the spells of others.
  VoidCallback? endOf(TokenEffect one, {required BattleMapActor by}) {
    // It is not on the target alone.
    if (one.isFromZone) return null;

    final caster = battleMap.map.tokenById(one.effect.casterId);
    if (!by.isGameMaster && (caster == null || !by.controls(caster))) {
      return null;
    }

    return () => battleMap.perform(
      RemoveSpellEffects(one.effect.castId, targetId: one.effect.targetId),
      by: by,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    battleMap.removeListener(_onMapChanged);
    tests?.removeListener(_onTestsChanged);
    heroes
      ..prepare = null
      ..onKept = null;
    npcs
      ..prepareCopy = null
      ..onCopyKept = null;
    super.dispose();
  }
}
