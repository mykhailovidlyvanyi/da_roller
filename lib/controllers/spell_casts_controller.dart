//lib/controllers/spell_casts_controller.dart

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/spell_launcher.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spell_mana.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/battle_rules.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/spells/cast_plan.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/mana_service.dart';
import 'package:da_roller/services/spell_effect_service.dart';

// A cast of this device, or an upkeep it paid, that somebody may stop.
class _HeldCast {
  // DiceRollResult.id of the cast, or an id of its own for an upkeep.
  final String id;
  final String spellId;
  final BattleMapToken caster;
  final String? turnId;

  // The Mana it took.
  final int cost;

  // Null for an upkeep.
  final CastPlan? plan;

  // ActiveSpell.castId of the spell the upkeep is for. Null for a cast.
  final String? extendedId;

  // What the sheet of the caster keeps of the cast once it goes on.
  ActiveSpell? record;

  // Those with Mana Cleanse who were not asked yet, the nearest first.
  final List<String> cleansers;

  // On whom the cast does not work, by the ids of their tokens.
  final Set<String> spared;

  // Whom it waits for now.
  final List<CastAsked> asked = [];
  bool hasAskedShields = false;

  _HeldCast({
    required this.id,
    required this.spellId,
    required this.caster,
    required this.turnId,
    required this.cost,
    required this.cleansers,
    this.plan,
    this.extendedId,
    this.spared = const {},
  });
}

// The cast ids of a zone and of the Spell Shield on the token.
typedef _ShieldedZone = ({String? zoneId, String tokenId, String shieldId});

// A cast that waits, for the sheet of its caster.
typedef AwaitedStop = ({String id, String spellId, List<String> names});

// A spell that may be taken off. [spellId] is SpellEffect.magicalEffectId for one the
// game master has put by hand, with its [name]. [targetName] is null for a zone.
typedef DispelItem = ({
  DispelledSpell key,
  String spellId,
  String? name,
  String? targetName,
  int spellpower,
});

// A cast that takes off the spells of others, until its caster has rolled.
class SpellDispel {
  final String castId;
  final String casterId;
  final String spellId;
  final String? turnId;

  // Whether one test is for all of [items].
  final bool isShared;
  final List<DispelItem> items;

  const SpellDispel({
    required this.castId,
    required this.casterId,
    required this.spellId,
    required this.turnId,
    required this.isShared,
    required this.items,
  });
}

// What becomes of the casts of this device after their roll, whatever screen is open:
// they wait for those who may stop them, take Mana from their targets and take off the
// spells of others. It also asks the mages of this device whether they stop the casts
// of others, and pays for their Spell Shield.
//
// All of it lives within one turn: with the end of the turn a cast nobody has answered
// for comes to nothing, and a rewind forgets it. It must hear of the changes of the map
// before EncounterTurnsController does, so a new turn starts without such casts.
class SpellCastsController extends ChangeNotifier {
  final BattleMapController battleMap;
  final NpcRosterController npcs;
  final DeviceHeroes heroes;
  final TargetTestsController tests;
  final SpellEffectsController spellEffects;
  final RollHistoryController rollHistory;
  final GameTableController? gameTable;

  // See BattleRules.resolvesAttacks.
  final bool resolvesAttacks;

  final List<_HeldCast> _held = [];

  // What the mages of this device may stop, by CastAsked.id, and what they have
  // answered.
  final Map<String, CastAsked> _questions = {};
  final Set<String> _answered = {};

  // Asked of those whose sheet this device does not have, or not yet.
  final Map<String, CastAsked> _unanswered = {};

  final List<SpellDispel> _dispels = [];

  // The stunt points of a dismissed Spellbloom, by the token of its caster.
  final Map<String, ({int points, String? turnId})> _bloomPoints = {};

  final _stopped = StreamController<String>.broadcast(sync: true);
  late final List<StreamSubscription<Object?>> _listeners;
  bool _isAdvancing = false;
  bool _isShielding = false;

  // What the Spell Shields of this device have paid for, with the turn it was paid in:
  // the table may still not know it.
  final Map<_ShieldedZone, String?> _paidZones = {};

  // Those of whom the table could not be told, until the next try. The zone is null for
  // a shield that ends.
  final Set<_ShieldedZone> _untold = {};
  Timer? _retry;
  static const _retryDelay = Duration(seconds: 5);

  // Whether the start of the turn that goes on is not kept yet, see
  // EncounterTurnsController: what is paid then would not come back with a rewind.
  bool Function()? isTurnHeld;
  bool _isDisposed = false;

  SpellCastsController({
    required this.battleMap,
    required this.npcs,
    required this.heroes,
    required this.tests,
    required this.spellEffects,
    required this.rollHistory,
    this.gameTable,
    this.resolvesAttacks = BattleRules.resolvesAttacks,
  }) {
    battleMap.addListener(_onMapChanged);
    _listeners = [
      tests.castsAsked.listen(_onAsked),
      tests.castsAnswered.listen((_) => _advanceLater()),
      tests.rollsCancelled.listen(_onCancelled),
    ];
  }

  // The casts of this device that came to nothing, by DiceRollResult.id.
  Stream<String> get stoppedCasts => _stopped.stream;

  // Null for one without a token: nobody can stop their spells.
  SpellCaster? casterOf(String? tokenId) =>
      tokenId == null || _map.tokenById(tokenId) == null
      ? null
      : SpellCaster._(this, tokenId);

  BattleMap get _map => battleMap.map;

  static BattleMapActor _actorOf(BattleMapToken token) => switch (token.kind) {
    BattleMapTokenKind.hero => BattleMapActor.hero(token.sourceId),
    BattleMapTokenKind.npc => const BattleMapActor.gameMaster(),
  };

  static String? _heroIdOf(BattleMapToken token) =>
      token.kind == BattleMapTokenKind.hero ? token.sourceId : null;

  TurnRolls _rollsOf(BattleMapToken token) => switch (token.kind) {
    BattleMapTokenKind.hero =>
      heroes.turnRollsOf(token.sourceId) ?? TurnRolls(),
    BattleMapTokenKind.npc => npcs.turnRollsOf(token.id),
  };

  TargetActionResolver _targetsOf(BattleMapToken token) => TargetActionResolver(
    battleMap: battleMap,
    npcs: npcs,
    heroById: heroes.byId,
    tests: tests,
    rollHistory: rollHistory,
    actorId: () => _heroIdOf(token) ?? token.id,
    isGameMaster: token.kind == BattleMapTokenKind.npc,
  );

  // Whether the spell [spellId] works on the token, cast by the one who has it.
  bool _has(String tokenId, String spellId) => _map.effects.any(
    (effect) =>
        effect.spellId == spellId &&
        effect.targetId == tokenId &&
        _map.roundsLeftOf(effect) != 0,
  );

  // Whether a cast or an upkeep of the one with the token waits for an answer, or they
  // have spells to roll against: with the end of the turn it comes to nothing.
  bool isAwaitedBy(String tokenId) =>
      _held.any(
        (held) => held.caster.id == tokenId && held.turnId == battleMap.turnId,
      ) ||
      dispelsFor((token) => token.id == tokenId).isNotEmpty;

  // -- Casts ------------------------------------------------------------------

  // Those with Mana Cleanse near [caster], the nearest first.
  List<String> _cleansersNear(BattleMapToken caster, int cost) {
    if (cost <= 0) return [];

    int metersTo(BattleMapToken token) =>
        BattleMap.metersBetween(caster.cell, token.cell);
    return [
      for (final token in _map.tokens)
        if (token.id != caster.id &&
            !token.isDefeated &&
            metersTo(token) <= manaCleanseMeters &&
            _has(token.id, manaCleanseId))
          token,
    ].sortedBy<num>(metersTo).map((token) => token.id).toList();
  }

  // On whom the cast works at once. One that only makes a zone works on nobody: what
  // the zone does later is not the cast.
  List<BattleMapToken> _touchedBy(CastPlan plan, BattleMapToken caster) {
    final cast = plan.cast;
    final spell = cast.spell;
    if (!spell.isCustom) {
      if (spellDispelRules[spell.id] == SpellDispelRule.inArea) {
        return _tokensAround(caster.cell, spell);
      }

      final rule = spellEffectRules[spell.id];
      final isZoneOnly =
          spellZoneRules.containsKey(spell.id) &&
          !(spell.test?.isAskedOnCast ?? false) &&
          (rule == null || rule.isLeftByZone);
      if (isZoneOnly) return const [];
    }
    return spellEffects.targetsOf(cast, caster);
  }

  List<BattleMapToken> _tokensAround(HexCell center, Spell spell) =>
      switch (spell.area) {
        CircleAroundCaster(:final radius) => [
          for (final token in _map.tokens)
            if (!token.isDefeated &&
                BattleMap.metersBetween(token.cell, center) <= radius)
              token,
        ],
        _ => const [],
      };

  List<BattleMapToken> _shieldedFrom(_HeldCast held) => [
    if (held.plan case final plan?)
      for (final token in _touchedBy(plan, held.caster))
        if (token.id != held.caster.id &&
            !held.spared.contains(token.id) &&
            _has(token.id, spellShieldId))
          token,
  ];

  // Those of the targets on whom the spell never works.
  Set<String> _sparedBy(CastPlan plan) {
    final spell = plan.cast.spell;
    if (spell.isCustom || !(spellManaRules[spell.id]?.needsMana ?? false)) {
      return {};
    }
    return {
      for (final target in [?plan.cast.target, ...plan.cast.secondaries])
        if (_map.tokenById(target.tokenId) case final token?
            when !token.hasMana)
          token.id,
    };
  }

  _HeldCast _heldOf(BattleMapToken caster, CastPlan plan) => _HeldCast(
    id: plan.cast.id,
    spellId: plan.cast.spell.id,
    caster: caster,
    turnId: battleMap.turnId,
    cost: plan.cost,
    cleansers: _cleansersNear(caster, plan.cost),
    plan: plan,
    spared: _sparedBy(plan),
  );

  void _hold(BattleMapToken caster, CastPlan plan) {
    final held = _heldOf(caster, plan);
    _held.add(held);
    // The sheet does not have it until it works.
    spellEffects.changeSheet(caster, (character) {
      held.record = character.combat.spells.firstWhereOrNull(
        (spell) => spell.castId == held.id,
      );
      if (held.record case final record?) character.combat.removeSpell(record);
    });
    _advanceLater();
    notifyListeners();
  }

  // False when nobody can stop it, or it cannot be paid for.
  bool _holdUpkeep(BattleMapToken caster, ActiveSpell spell) {
    final castId = spell.castId;
    final upkeep = spell.upkeep;
    if (castId == null || upkeep == null || !spell.canExtend) return false;
    if (_held.any((held) => held.extendedId == castId)) return true;

    final cleansers = _cleansersNear(caster, upkeep);
    if (cleansers.isEmpty) return false;

    var isPaid = false;
    spellEffects.changeSheet(caster, (character) {
      isPaid = character.combat.spendMana(upkeep);
    });
    if (!isPaid) return false;

    _held.add(
      _HeldCast(
        id: const Uuid().v4(),
        spellId: spell.spellId,
        caster: caster,
        turnId: battleMap.turnId,
        cost: upkeep,
        cleansers: cleansers,
        extendedId: castId,
      ),
    );
    _advanceLater();
    notifyListeners();
    return true;
  }

  // Not at once: the map or the tests may be telling of a change now.
  void _advanceLater() {
    if (_isAdvancing) return;

    _isAdvancing = true;
    scheduleMicrotask(() {
      _isAdvancing = false;
      if (_isDisposed) return;

      for (final held in [..._held]) {
        _advance(held);
      }
    });
  }

  void _advance(_HeldCast held) {
    while (_held.contains(held) && held.turnId == battleMap.turnId) {
      final answers = [
        for (final ask in held.asked) (ask: ask, isStopped: _answerTo(ask)),
      ];
      if (answers.any((one) => one.isStopped == null)) return;

      held.asked.clear();
      for (final (:ask, :isStopped) in answers) {
        if (isStopped != true) continue;
        if (ask.kind == CastStopKind.cleanse) {
          return _stop(held, by: ask.mage.name);
        }
        held.spared.add(ask.mage.tokenId);
        _note(SpellNoteKind.shielded, held.caster, ask.mage.name, held.turnId);
      }

      if (held.cleansers.isNotEmpty) {
        _ask(held, CastStopKind.cleanse, [held.cleansers.removeAt(0)]);
      } else if (!held.hasAskedShields) {
        held.hasAskedShields = true;
        _ask(held, CastStopKind.shield, [
          for (final token in _shieldedFrom(held)) token.id,
        ]);
      } else {
        return _goOn(held);
      }
    }
  }

  void _ask(_HeldCast held, CastStopKind kind, List<String> mageIds) {
    for (final id in mageIds) {
      final mage = _map.tokenById(id);
      if (mage == null) continue;

      final ask = CastAsked(
        id: const Uuid().v4(),
        castId: held.id,
        kind: kind,
        mage: TargetActionResolver.targetOf(mage),
        caster: TargetActionResolver.targetOf(held.caster),
        cost: kind == CastStopKind.shield ? held.plan!.baseCost : held.cost,
        turnId: held.turnId,
      );
      held.asked.add(ask);
      tests.askCast(ask);
    }
    if (mageIds.isNotEmpty) notifyListeners();
  }

  // Null while it is awaited. One who has left the map or lost the spell since then
  // stops nothing.
  bool? _answerTo(CastAsked ask) =>
      tests.castAnswerTo(ask.id) ?? (_canStop(ask) ? null : false);

  bool _canStop(CastAsked ask) => _has(ask.mage.tokenId, switch (ask.kind) {
    CastStopKind.cleanse => manaCleanseId,
    CastStopKind.shield => spellShieldId,
  });

  // Nobody has stopped it.
  void _goOn(_HeldCast held) {
    final caster = _map.tokenById(held.caster.id);
    if (caster == null || spellEffects.characterOf(caster) == null) {
      return _stop(held);
    }

    _held.remove(held);
    tests.forgetCastAsks(held.id);
    if (held.extendedId case final castId?) {
      spellEffects.changeSheet(caster, (character) {
        final record = character.combat.spells.firstWhereOrNull(
          (spell) => spell.castId == castId,
        );
        if (record != null) character.combat.extendSpell(record, isPaid: true);
      });
    } else {
      _launch(
        caster,
        held.plan!,
        held.spared,
        held.record,
        castFrom: held.caster.cell,
      );
    }
    notifyListeners();
  }

  void _launch(
    BattleMapToken caster,
    CastPlan plan,
    Set<String> spared,
    ActiveSpell? record, {
    required HexCell castFrom,
  }) {
    final targets = _targetsOf(caster);
    final cast = SpellLauncher.start(
      plan,
      _rollsOf(caster),
      spared: spared,
      requestTest: targets.requestSpellTest,
    );
    spellEffects.changeSheet(caster, (character) {
      if (record != null) character.combat.addSpell(record);
    });
    if ((cast.target, cast.spell.healing, plan.revival)
        case (final target?, final RevivingHealing healing, final amount?)
        when resolvesAttacks && !spared.contains(target.tokenId)) {
      targets.reviveTarget(
        target,
        amount,
        targetAttribute: healing.targetAttribute,
      );
    }
    spellEffects.cast(
      cast,
      casterId: caster.id,
      character: spellEffects.characterOf(caster)!,
      spared: spared,
      castFrom: castFrom,
    );
    _workOn(caster, plan, spared, castFrom: castFrom);
  }

  // What a cast that nobody stops does beside its damage and its effects. [castFrom]
  // is where the caster stood when they cast it: they may have moved since then.
  void _workOn(
    BattleMapToken caster,
    CastPlan plan,
    Set<String> spared, {
    required HexCell castFrom,
  }) {
    final cast = plan.cast;
    final spell = cast.spell;
    if (spell.isCustom) return;

    final withoutMana = _sparedBy(plan);
    for (final target in [?cast.target, ...cast.secondaries]) {
      if (withoutMana.contains(target.tokenId)) {
        _note(SpellNoteKind.withoutMana, caster, target.name, battleMap.turnId);
      }
      if (spared.contains(target.tokenId)) continue;

      final lost = (spellManaRules[spell.id]?.lostPerStep ?? 0) * cast.step;
      if (lost > 0 && resolvesAttacks) {
        tests.changeMana(
          ManaChanged(
            id: 'lost-mana ${cast.id} ${target.tokenId}',
            target: target,
            amount: -lost,
            turnId: battleMap.turnId,
          ),
        );
      }
    }
    if (spellDispelRules[spell.id] case final rule?) {
      _startDispel(caster, plan, rule, spared, castFrom);
    }
  }

  // The spell comes to nothing. What was spent on it is gone.
  void _stop(_HeldCast held, {String? by}) {
    if (!_held.remove(held)) return;

    if (by != null) {
      _note(SpellNoteKind.stopped, held.caster, by, held.turnId);
    }
    if (held.extendedId case final castId?) {
      tests.forgetCastAsks(held.id);
      spellEffects.changeSheet(held.caster, (character) {
        final record = character.combat.spells.firstWhereOrNull(
          (spell) => spell.castId == castId,
        );
        if (record != null) character.combat.removeSpell(record);
      });
    } else {
      tests.cancelRoll(held.id);
      _stopped.add(held.id);
    }
    notifyListeners();
  }

  void _note(
    SpellNoteKind kind,
    BattleMapToken caster,
    String name,
    String? turnId, {
    String? spell,
  }) => rollHistory.add(
    SpellNote(
      kind: kind,
      name: name,
      spell: spell,
      casterId: _heroIdOf(caster),
    ),
    turnId: () => turnId,
  );

  // Each cast of one with Mana Drain on them, a failed one too, gives Mana to the mage
  // who drains them.
  void _payDrain(BattleMapToken caster, String rollId) {
    if (!resolvesAttacks) return;

    for (final one in SpellEffectService.effectsOn(_map, caster.id)) {
      final rule = spellEffectRules[one.effect.spellId];
      final mage = _map.tokenById(one.effect.casterId);
      if (rule == null ||
          !rule.drainsCastingCost ||
          !one.isWorking ||
          mage == null) {
        continue;
      }

      tests.changeMana(
        ManaChanged(
          id: 'drained-mana $rollId ${one.effect.castId}',
          target: TargetActionResolver.targetOf(mage),
          amount: one.modifiers.castingCost,
          turnId: battleMap.turnId,
        ),
      );
    }
  }

  // -- Stopping the casts of others -------------------------------------------

  void _onAsked(CastAsked ask) {
    if (_answered.contains(ask.id) || _questions.containsKey(ask.id)) return;

    _unanswered[ask.id] = ask;
    scheduleMicrotask(_answerAsked);
  }

  void _onCancelled(RollCancelled cancelled) {
    bool isGone(String _, CastAsked ask) => ask.castId == cancelled.rollId;

    _unanswered.removeWhere(isGone);
    final count = _questions.length;
    _questions.removeWhere(isGone);
    if (_questions.length != count) notifyListeners();
  }

  void _answerAsked() {
    if (_isDisposed) return;

    for (final ask in [..._unanswered.values]) {
      // Nobody waits for it any more.
      if (ask.turnId != battleMap.turnId) {
        _unanswered.remove(ask.id);
        continue;
      }

      final token = _map.tokenById(ask.mage.tokenId);
      final character = token == null ? null : spellEffects.characterOf(token);
      if (token == null || character == null) {
        if (_isLost(token)) _answer(ask, isStopped: false);
        continue;
      }

      final combat = character.combat;
      final canPay = combat.availableMana >= ask.cost;
      switch (ask.kind) {
        case CastStopKind.cleanse when canPay && combat.currentHealth > 0:
          _unanswered.remove(ask.id);
          _questions[ask.id] = ask;
          notifyListeners();
        case CastStopKind.cleanse:
          _answer(ask, isStopped: false);
        case CastStopKind.shield:
          if (canPay) {
            _pay(token, ask);
          } else {
            _endShield(token);
          }
          _answer(ask, isStopped: canPay);
      }
    }
  }

  // The game master has lost the NPC, as when the app started anew.
  bool _isLost(BattleMapToken? token) =>
      token?.kind == BattleMapTokenKind.npc &&
      (gameTable?.isSeated ?? false) &&
      (gameTable?.isGameMaster ?? false) &&
      (gameTable?.isOnlyGameMaster ?? false);

  void _answer(CastAsked ask, {required bool isStopped}) {
    _unanswered.remove(ask.id);
    _answered.add(ask.id);
    tests.answerCast(ask.id, isStopped: isStopped);
  }

  void _pay(BattleMapToken token, CastAsked ask) =>
      _spend(token, ask.cost, id: ask.id, turnId: ask.turnId);

  void _spend(
    BattleMapToken token,
    int cost, {
    required String id,
    required String? turnId,
  }) {
    if (cost == 0) return;

    ManaNote? note;
    spellEffects.changeSheet(token, (character) {
      note = ManaService.apply(
        character,
        ManaChanged(
          id: id,
          target: TargetActionResolver.targetOf(token),
          amount: -cost,
        ),
      )?.note;
    });
    if (note case final note?) rollHistory.add(note, turnId: () => turnId);
  }

  // Not at once: what is paid at the start of a turn belongs to that turn.
  void shieldLater() {
    final map = _map;
    if (_isShielding ||
        map.zones.isEmpty ||
        !map.effects.any((effect) => effect.spellId == spellShieldId)) {
      return;
    }

    _isShielding = true;
    scheduleMicrotask(() {
      _isShielding = false;
      if (!_isDisposed) _shieldFromZones();
    });
  }

  // The Spell Shields of this device pay for each zone when it first does something to
  // their mages, and end when there is not enough Mana. A cast that works on them at
  // once has asked for that itself.
  void _shieldFromZones() {
    if (isTurnHeld?.call() ?? false) return;

    // The rewind has given it back.
    _paidZones.removeWhere(
      (_, turnId) => _map.encounter?.isRewound(turnId) ?? false,
    );
    for (final MapEntry(key: tokenId, value: castIds) in {
      for (final token in _map.tokens)
        if (!token.isDefeated && _has(token.id, spellShieldId))
          token.id: [
            for (final zone in _map.zones)
              if (zone.casterId != token.id) zone.castId,
          ],
    }.entries) {
      for (final castId in castIds) {
        final token = _map.tokenById(tokenId);
        final zone = _map.zoneOf(castId);
        final character = token == null
            ? null
            : spellEffects.characterOf(token);
        if (token == null ||
            character == null ||
            !_has(tokenId, spellShieldId)) {
          break;
        }
        if (zone == null || !SpellEffectService.isUnder(_map, zone, token)) {
          continue;
        }

        final key = (
          zoneId: castId,
          tokenId: tokenId,
          shieldId: _map.shieldOn(tokenId)!,
        );
        if (_untold.contains(key)) continue;

        final isPaid =
            _map.isShieldedFrom(zone, tokenId) || _paidZones.containsKey(key);
        final cost = findSpellById(zone.spellId)?.manaCostAt(zone.step) ?? 0;
        if (!isPaid && character.combat.availableMana < cost) {
          _endShield(token);
          break;
        }

        final turnId = battleMap.turnId;
        final isDone = battleMap.perform(
          ShieldFromSpellZone(castId, targetId: tokenId),
          by: _actorOf(token),
          onSettled: (stands, _) => _onTold(key, stands),
        );
        if (!isDone || isPaid) continue;

        _paidZones[key] = turnId;
        _spend(token, cost, id: const Uuid().v4(), turnId: turnId);
        _note(SpellNoteKind.shielded, token, token.label, turnId);
      }
    }
  }

  // Not again at once: the table may be out of reach for long.
  void _onTold(_ShieldedZone key, bool stands) {
    if (stands || _isDisposed) return;

    _untold.add(key);
    _retry ??= Timer(_retryDelay, () {
      _retry = null;
      _untold.clear();
      shieldLater();
    });
  }

  void _endShield(BattleMapToken token) {
    for (final effect in _map.effects) {
      if (effect.spellId != spellShieldId || effect.targetId != token.id) {
        continue;
      }
      final key = (zoneId: null, tokenId: token.id, shieldId: effect.castId);
      if (_untold.contains(key)) continue;

      battleMap.perform(
        RemoveSpellEffects(effect.castId, targetId: token.id),
        by: _actorOf(token),
        onSettled: (stands, _) => _onTold(key, stands),
      );
    }
  }

  // What the mages of this device for whom [rollsFor] is true may stop now.
  List<CastAsked> questionsFor(bool Function(BattleMapToken token) rollsFor) =>
      [
        for (final ask in _questions.values)
          if (ask.turnId == battleMap.turnId && _canStop(ask))
            if (_map.tokenById(ask.mage.tokenId) case final token?
                when rollsFor(token))
              ask,
      ];

  // Whether the mage still has the Mana for it.
  bool canPayFor(CastAsked ask) {
    final token = _map.tokenById(ask.mage.tokenId);
    final character = token == null ? null : spellEffects.characterOf(token);

    return character != null && character.combat.availableMana >= ask.cost;
  }

  void answer(CastAsked ask, {required bool isStopped}) {
    final token = _map.tokenById(ask.mage.tokenId);
    if (_questions.remove(ask.id) == null || token == null) return;

    if (isStopped) {
      if (!canPayFor(ask)) {
        _questions[ask.id] = ask;
        return;
      }
      _pay(token, ask);
    }
    _answer(ask, isStopped: isStopped);
    notifyListeners();
  }

  // -- Taking spells off ------------------------------------------------------

  void _startDispel(
    BattleMapToken caster,
    CastPlan plan,
    SpellDispelRule rule,
    Set<String> spared,
    HexCell castFrom,
  ) {
    final spell = plan.cast.spell;
    final isShared = rule == SpellDispelRule.inArea;
    // With nobody picked it is for the spells on the caster.
    final target = plan.cast.target;
    final tokens = isShared
        ? _tokensAround(castFrom, spell)
        : [
            if (target == null)
              caster
            else
              ?_map.tokenById(target.tokenId) ??
                  _map.heroToken(target.characterId ?? ''),
          ];
    final radius = switch (spell.area) {
      CircleAroundCaster(:final radius) => radius,
      _ => 0,
    };

    final items = <DispelItem>[
      for (final token in tokens)
        if (!spared.contains(token.id))
          for (final effect in _map.effectsOn(token.id))
            (
              key: (castId: effect.castId, targetId: token.id),
              spellId: effect.spellId,
              name: effect.name,
              targetName: token.label,
              spellpower: effect.spellpower,
            ),
      // TODO: Do not name a hidden glyph to one who does not see it: Anti-Magic Burst
      // tells of it before the test. It could be an "Unknown magic" with no spellpower.
      // The row has to stay, or there may be no test at all.
      //
      // TODO: Let Dispel Magic take off a zone that moves with its mage (Miasma, Wrath of
      // the Elvhen) when the target is that mage.
      if (isShared)
        for (final zone in _map.zones)
          if (_map.centerOf(zone) case final center?
              when BattleMap.metersBetween(center, castFrom) <= radius)
            (
              key: (castId: zone.castId, targetId: null),
              spellId: zone.spellId,
              name: null,
              targetName: null,
              spellpower: zone.spellpower,
            ),
    ];
    _dispels.removeWhere(
      (one) => one.casterId == caster.id && one.spellId == spell.id,
    );
    if (items.isNotEmpty) {
      _dispels.add(
        SpellDispel(
          castId: plan.cast.id,
          casterId: caster.id,
          spellId: spell.id,
          turnId: battleMap.turnId,
          isShared: isShared,
          items: items,
        ),
      );
    }
    notifyListeners();
  }

  // What the casters for whom [rollsFor] is true have still to roll for, without the
  // spells that are gone already.
  List<SpellDispel> dispelsFor(bool Function(BattleMapToken token) rollsFor) {
    final onMap = <DispelledSpell>{
      for (final effect in _map.effects)
        (castId: effect.castId, targetId: effect.targetId),
      for (final zone in _map.zones) (castId: zone.castId, targetId: null),
    };

    return [
      for (final one in _dispels)
        if (one.turnId == battleMap.turnId)
          if (_map.tokenById(one.casterId) case final caster?
              when rollsFor(caster))
            if ([
                  for (final item in one.items)
                    if (onMap.contains(item.key)) item,
                ]
                case final items when items.isNotEmpty)
              SpellDispel(
                castId: one.castId,
                casterId: one.casterId,
                spellId: one.spellId,
                turnId: one.turnId,
                isShared: one.isShared,
                items: items,
              ),
    ];
  }

  // The test against [items] is made, or never will be.
  void endDispel(SpellDispel dispel, List<DispelItem> items) {
    final index = _dispels.indexWhere((one) => one.castId == dispel.castId);
    if (index < 0) return;

    final rolled = {for (final item in items) item.key};
    final one = _dispels[index];
    _dispels[index] = SpellDispel(
      castId: one.castId,
      casterId: one.casterId,
      spellId: one.spellId,
      turnId: one.turnId,
      isShared: one.isShared,
      items: [
        for (final item in one.items)
          if (!rolled.contains(item.key)) item,
      ],
    );
    notifyListeners();
  }

  // Takes [items] off, in the turn they were cast at.
  void takeOff(SpellDispel dispel, List<DispelItem> items) {
    final caster = _map.tokenById(dispel.casterId);
    if (caster == null || items.isEmpty) return;

    final isDone = battleMap.perform(
      DispelSpells(
        casterId: caster.id,
        spells: [for (final item in items) item.key],
      ),
      by: _actorOf(caster),
      turnId: () => dispel.turnId,
    );
    if (!isDone) return;

    for (final item in items) {
      _note(
        SpellNoteKind.dispelled,
        caster,
        item.targetName ?? '',
        dispel.turnId,
        spell: item.name ?? item.spellId,
      );
    }
  }

  // -- Spellbloom -------------------------------------------------------------

  // TODO: Offer it only where the sheet of the mage is. The game master can end the
  // Spellbloom of a hero of another device now, and the points are lost.
  //
  // TODO: Add the 2 stunt points of Spell Might, and show the sum on the button.
  //
  // The stunt points [zone] gives when its caster ends it now. Null when it gives
  // none, or it is not their turn.
  int? pointsOf(SpellZone zone) {
    final givesPoints = spellZoneRules[zone.spellId]?.givesStuntPoints ?? false;
    final rounds = _map.roundsLeftOf(zone) ?? 0;

    return givesPoints &&
            rounds > 0 &&
            _map.encounter?.currentId == zone.casterId
        ? rounds
        : null;
  }

  void dismissForPoints(SpellZone zone, {required BattleMapActor by}) {
    final points = pointsOf(zone);
    if (points == null) return;

    final turnId = battleMap.turnId;
    if (!battleMap.perform(RemoveSpellEffects(zone.castId), by: by)) return;

    _bloomPoints[zone.casterId] = (
      points: points + (bloomPointsOf(zone.casterId) ?? 0),
      turnId: turnId,
    );
    notifyListeners();
  }

  // What the caster has got this turn for spell stunts. Null for nothing.
  int? bloomPointsOf(String? tokenId) => switch (_bloomPoints[tokenId]) {
    (:final points, :final turnId) when turnId == battleMap.turnId => points,
    _ => null,
  };

  // -- The map ----------------------------------------------------------------

  void _onMapChanged() {
    if (_isDisposed) return;

    final turnId = battleMap.turnId;
    for (final held in [..._held]) {
      if (held.turnId == turnId) continue;

      // The rewind has given back all that was spent.
      if (_map.encounter?.isRewound(held.turnId) ?? false) {
        _held.remove(held);
        tests.forgetCastAsks(held.id);
      } else {
        _stop(held);
      }
    }
    _questions.removeWhere((_, ask) => ask.turnId != turnId);
    _dispels.removeWhere((one) => one.turnId != turnId);
    _bloomPoints.removeWhere((_, one) => one.turnId != turnId);
    if (_unanswered.isNotEmpty) scheduleMicrotask(_answerAsked);
    if (_held.isNotEmpty) _advanceLater();
    shieldLater();
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _retry?.cancel();
    battleMap.removeListener(_onMapChanged);
    for (final listener in _listeners) {
      unawaited(listener.cancel());
    }
    unawaited(_stopped.close());
    super.dispose();
  }
}

// The casts of the one with one token, for their sheet.
class SpellCaster {
  final SpellCastsController _casts;
  final String tokenId;

  const SpellCaster._(this._casts, this.tokenId);

  BattleMapToken? get _token => _casts._map.tokenById(tokenId);

  // The targets on whom the spell never works, by the ids of their tokens.
  Set<String> sparedBy(CastPlan plan) => _casts._sparedBy(plan);

  // Whether somebody may stop it: then it goes to [hold], once it is paid for.
  bool mayBeStopped(CastPlan plan) {
    final token = _token;
    if (token == null) return false;

    final held = _casts._heldOf(token, plan);
    return held.cleansers.isNotEmpty || _casts._shieldedFrom(held).isNotEmpty;
  }

  void hold(CastPlan plan) {
    if (_token case final token?) _casts._hold(token, plan);
  }

  // The sheet has set the cast going by itself.
  void onLaunched(CastPlan plan, Set<String> spared) {
    if (_token case final token?) {
      _casts._workOn(token, plan, spared, castFrom: token.cell);
    }
  }

  // The Mana of a cast is spent, whether it was a success or not.
  void onPaid(String rollId) {
    if (_token case final token?) _casts._payDrain(token, rollId);
  }

  // Pays the upkeep of [spell] when somebody may stop it. False when the sheet has to
  // pay it by itself.
  bool holdUpkeep(ActiveSpell spell) => switch (_token) {
    final token? => _casts._holdUpkeep(token, spell),
    null => false,
  };

  bool isUpkeepHeld(ActiveSpell spell) =>
      spell.castId != null &&
      _casts._held.any((held) => held.extendedId == spell.castId);

  // The spell is cast again, and the cast before it is over.
  void forget(String spellId) {
    for (final held in [..._casts._held]) {
      if (held.caster.id == tokenId &&
          held.spellId == spellId &&
          held.plan != null) {
        _casts._stop(held);
      }
    }
  }

  void forgetAll() {
    for (final held in [..._casts._held]) {
      if (held.caster.id == tokenId) _casts._stop(held);
    }
  }

  List<AwaitedStop> get awaited => [
    for (final held in _casts._held)
      if (held.caster.id == tokenId && held.asked.isNotEmpty)
        (
          id: held.id,
          spellId: held.spellId,
          names: [for (final ask in held.asked) ask.mage.name],
        ),
  ];
}
