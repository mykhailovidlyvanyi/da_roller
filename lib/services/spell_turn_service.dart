//lib/services/spell_turn_service.dart

import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/spell_effect_service.dart';

// Something a spell waits for at the start of the turn of its target.
sealed class SpellTurnStep {
  final SpellEffect effect;
  final Spell spell;
  final BattleMapToken target;

  // The turn of the target, by Combatant.turns.
  final int turn;

  const SpellTurnStep({
    required this.effect,
    required this.spell,
    required this.target,
    required this.turn,
  });

  // The token whose player has to roll.
  BattleMapToken get roller;

  String get key;
}

// The target makes its test again.
class SpellTurnTest extends SpellTurnStep {
  // Whether it was made and failed, but the target may still roll it again, see
  // SpellEffect.rerollAt.
  final bool isRerollAwaited;

  const SpellTurnTest({
    required this.isRerollAwaited,
    required super.effect,
    required super.spell,
    required super.target,
    required super.turn,
  });

  @override
  BattleMapToken get roller => target;

  @override
  String get key => 'test-${effect.id}';
}

// The caster rolls the damage or the healing.
class SpellTurnRoll extends SpellTurnStep {
  final BattleMapToken caster;
  final SpellRoll roll;

  // False while it still depends on the test of the target.
  final bool isReady;

  const SpellTurnRoll({
    required super.effect,
    required super.spell,
    required super.target,
    required super.turn,
    required this.caster,
    required this.roll,
    required this.isReady,
  });

  @override
  BattleMapToken get roller => caster;

  @override
  String get key => 'roll-${effect.id}';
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

  // What the spells on the one whose turn goes on still wait for, the oldest first.
  // Only for a spell put before this turn of theirs.
  static List<SpellTurnStep> stepsOf(BattleMap map) {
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
