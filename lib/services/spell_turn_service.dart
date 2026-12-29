//lib/services/spell_turn_service.dart

import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/spell_effect_service.dart';

// A token a spell pushed into something.
typedef SpellBump = ({
  SpellZoneEvent event,
  Spell spell,
  BattleMapToken target,
});

// Something a spell on the map waits for.
sealed class SpellTurnStep {
  final Spell spell;
  final BattleMapToken target;

  const SpellTurnStep({required this.spell, required this.target});

  // What it comes from.
  LastingSpell get source;

  // The token whose player has to roll.
  BattleMapToken get roller;

  String get key;
}

// The target makes its test again at the start of their turn.
class SpellTurnTest extends SpellTurnStep {
  final SpellEffect effect;

  // The turn of the target, by Combatant.turns.
  final int turn;

  // Whether it was made and failed, but the target may still roll it again, see
  // SpellEffect.rerollAt.
  final bool isRerollAwaited;

  const SpellTurnTest({
    required this.isRerollAwaited,
    required this.effect,
    required super.spell,
    required super.target,
    required this.turn,
  });

  @override
  LastingSpell get source => effect;

  @override
  BattleMapToken get roller => target;

  @override
  String get key => 'test-${effect.id}';
}

// The caster rolls the damage or the healing at the start of the turn of the target.
class SpellTurnRoll extends SpellTurnStep {
  final SpellEffect effect;

  // As of [SpellTurnTest].
  final int turn;

  final BattleMapToken caster;
  final SpellRoll roll;

  // False while it still depends on the test of the target.
  final bool isReady;

  const SpellTurnRoll({
    required this.effect,
    required super.spell,
    required super.target,
    required this.turn,
    required this.caster,
    required this.roll,
    required this.isReady,
  });

  @override
  LastingSpell get source => effect;

  @override
  BattleMapToken get roller => caster;

  @override
  String get key => 'roll-${effect.id}';
}

// One in a zone makes the test against it, whoever has the turn.
class SpellZoneTestStep extends SpellTurnStep {
  final SpellZone zone;
  final SpellZoneEvent event;

  const SpellZoneTestStep({
    required this.zone,
    required this.event,
    required super.spell,
    required super.target,
  });

  bool get isRerollAwaited => event.test == SpellZoneTest.rerollable;

  @override
  LastingSpell get source => zone;

  @override
  BattleMapToken get roller => target;

  @override
  String get key => 'test-${event.id}';
}

// The caster rolls the damage of a zone, once for all of [targets].
class SpellZoneRollStep extends SpellTurnStep {
  final SpellZone zone;
  final List<SpellZoneEvent> events;
  final List<BattleMapToken> targets;
  final BattleMapToken caster;
  final SpellRoll roll;

  // False while it still depends on the test of the target.
  final bool isReady;

  SpellZoneRollStep({
    required this.zone,
    required this.events,
    required this.targets,
    required this.caster,
    required this.roll,
    required this.isReady,
    required super.spell,
  }) : super(target: targets.first);

  @override
  LastingSpell get source => zone;

  @override
  BattleMapToken get roller => caster;

  @override
  String get key => 'roll-${events.first.id}';
}

// Whether the target may try to break free of a spell now.
enum SpellEscapeState {
  open,

  // Only on their own turn.
  otherTurn,

  // They have tried this turn.
  tried,

  // They have failed this turn, but may still roll again.
  mayReroll,
}

// What the spells on the tokens do from turn to turn. Every device works it out from
// the same map, so all of them wait for the same rolls.
class SpellTurnService {
  SpellTurnService._();

  // What the spells on the map still wait for.
  static List<SpellTurnStep> stepsOf(BattleMap map) => [
    ..._stepsOfTurn(map),
    ..._stepsOfZones(map),
  ];

  // Those that a spell pushed into something, for the game master to deal with.
  static List<SpellBump> bumpsOf(BattleMap map) => [
    for (final event in map.zoneEvents)
      if (event.trigger == SpellZoneTrigger.bumped)
        if ((findSpellById(event.spellId), map.tokenById(event.targetId)) case (
          final spell?,
          final target?,
        ))
          (event: event, spell: spell, target: target),
  ];

  static List<SpellTurnStep> _stepsOfZones(BattleMap map) {
    final steps = <SpellTurnStep>[];
    final shared = <String>{};

    for (final event in map.zoneEvents) {
      final zone = map.zoneOf(event.castId);
      final target = map.tokenById(event.targetId);
      final spell = findSpellById(event.spellId);
      if (zone == null || target == null || spell == null) continue;
      // Until its upkeep is paid.
      if (map.roundsLeftOf(zone) == 0) continue;

      final rule = spellZoneRules[zone.spellId]?.eventOf(zone, event.trigger);
      if (rule == null) continue;

      final test = event.test;
      final isTestOpen =
          test == SpellZoneTest.awaited || test == SpellZoneTest.rerollable;
      if (isTestOpen) {
        steps.add(
          SpellZoneTestStep(
            zone: zone,
            event: event,
            spell: spell,
            target: target,
          ),
        );
      }

      final caster = map.tokenById(zone.casterId);
      final roll = test == SpellZoneTest.passed
          ? rule.passedDamage
          : rule.damage;
      if (caster == null || roll == null || event.isRolled) continue;

      // The fire takes hold of all of them with one roll, and so does a glyph that
      // one of them has set off.
      final isShared =
          event.trigger == SpellZoneTrigger.ignited ||
          spellZoneRules[zone.spellId]?.triggerMeters != null;
      if (isShared && !shared.add(event.castId)) continue;

      final events = isShared
          ? [
              for (final other in map.zoneEvents)
                if (other.castId == event.castId &&
                    other.trigger == event.trigger &&
                    !other.isRolled)
                  other,
            ]
          : [event];
      steps.add(
        SpellZoneRollStep(
          zone: zone,
          events: events,
          targets: [for (final one in events) ?map.tokenById(one.targetId)],
          caster: caster,
          roll: roll,
          isReady: rule.isRollFree || !isTestOpen,
          spell: spell,
        ),
      );
    }
    return steps;
  }

  // What the spells on the one whose turn goes on still wait for, the oldest first.
  // Only for a spell put before this turn of theirs.
  static List<SpellTurnStep> _stepsOfTurn(BattleMap map) {
    final target = map.currentToken;
    final turn = target == null ? 0 : map.turnsOf(target.id);
    if (target == null || turn == 0) return const [];

    return [
      for (final effect in _workingOn(map, target.id))
        if (effect.putAt < turn)
          if (spellEffectRules[effect.spellId]?.turn case final rule?)
            if (findSpellById(effect.spellId) case final spell?)
              ..._stepsOfEffect(map, effect, spell, rule, target, turn),
    ];
  }

  static Iterable<SpellEffect> _workingOn(BattleMap map, String tokenId) =>
      SpellEffectService.effectsOn(map, tokenId)
          .where((one) => one.isWorking && one.effect.targetId == tokenId)
          .map((one) => one.effect);

  static List<SpellTurnStep> _stepsOfEffect(
    BattleMap map,
    SpellEffect effect,
    Spell spell,
    SpellTurnRule rule,
    BattleMapToken target,
    int turn,
  ) {
    final hasTried = effect.triedAt == turn;
    final isRerollAwaited = effect.rerollAt == turn;
    final caster = map.tokenById(effect.casterId);
    final roll = rule.roll;

    return [
      if (isRerollAwaited ||
          rule.escape == SpellEscape.startOfTurn &&
              !effect.isResisted &&
              !hasTried)
        SpellTurnTest(
          isRerollAwaited: isRerollAwaited,
          effect: effect,
          spell: spell,
          target: target,
          turn: turn,
        ),
      if (roll != null && caster != null && effect.rolledAt != turn)
        SpellTurnRoll(
          effect: effect,
          spell: spell,
          target: target,
          turn: turn,
          caster: caster,
          roll: roll,
          isReady: !rule.isRollAfterFailure || hasTried,
        ),
    ];
  }

  // The rule of the spell when its target may break free of it by a try of their own
  // choice, null when they may not. A test of the start of the turn is made whenever
  // they like while they have no turns.
  static SpellTurnRule? escapeRuleOf(BattleMap map, TokenEffect one) {
    final effect = one.effect;
    final rule = spellEffectRules[effect.spellId]?.turn;
    if (rule == null ||
        !one.isWorking ||
        one.isFromAura ||
        effect.isResisted ||
        rule.escape == SpellEscape.none ||
        rule.escape == SpellEscape.startOfTurn &&
            _hasTurns(map, effect.targetId)) {
      return null;
    }
    return rule;
  }

  static bool _hasTurns(BattleMap map, String tokenId) =>
      (map.encounter?.hasBegun ?? false) &&
      map.encounter?.combatantOf(tokenId) != null;

  static SpellEscapeState escapeStateOf(
    BattleMap map,
    SpellEffect effect,
    SpellTurnRule rule,
  ) {
    if (!_hasTurns(map, effect.targetId)) return SpellEscapeState.open;

    final turn = map.turnsOf(effect.targetId);
    if (!map.isTurnOf(effect.targetId, turn)) return SpellEscapeState.otherTurn;

    final isOnce =
        rule.escape == SpellEscape.freeAction ||
        rule.escape == SpellEscape.onlyAction;
    return !isOnce
        ? SpellEscapeState.open
        : effect.rerollAt == turn
        ? SpellEscapeState.mayReroll
        : effect.triedAt == turn
        ? SpellEscapeState.tried
        : SpellEscapeState.open;
  }

  // The turn a try is made in, by Combatant.turns, or null for one with no turns.
  static int? turnOfTry(BattleMap map, String tokenId) =>
      _hasTurns(map, tokenId) ? map.turnsOf(tokenId) : null;
}
