//lib/controllers/spell_turn_roller.dart

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/services/spell_turn_service.dart';

// Rolls for the characters of one screen what the spells on the tokens wait for from
// turn to turn: the tests of their targets, the tries to break free, and the damage
// and the healing of their casters. What comes of a test goes to the map, so every
// device knows of it, and the damage goes the way of any other.
class SpellTurnRoller {
  final BattleMapController battleMap;
  final TargetActionResolver targets;

  // See BattleRules.resolvesAttacks.
  final bool resolvesAttacks;

  final BattleMapActor Function() by;

  // Null for a token this screen does not roll for.
  final Character? Function(BattleMapToken token) characterOf;

  // Rolls the dice for the token. Null when nothing was rolled.
  final Future<DiceRollResult?> Function(BattleMapToken token, DiceRoll roll)
  roll;

  final void Function(
    BattleMapToken token,
    void Function(CharacterCombat combat) change,
  )
  changeCombat;

  // Whether the one who made a failed test may still make it again, see
  // RollFollowUpController.canReroll.
  final bool Function(DiceRollResult result) canReroll;

  // The failed tests that may be made again, by the ids of their rolls, with the turn
  // of the target and that of the fight they were made in.
  final Map<String, ({SpellEffect effect, int? turn, String? turnId})> _open =
      {};

  SpellTurnRoller({
    required this.battleMap,
    required this.targets,
    required this.resolvesAttacks,
    required this.by,
    required this.characterOf,
    required this.roll,
    required this.changeCombat,
    required this.canReroll,
  });

  // What is awaited of the characters of this screen, or because of them.
  List<SpellTurnStep> get steps => [
    for (final step in SpellTurnService.stepsOf(battleMap.map))
      if (rollsFor(step.target) || _rollsForCasterOf(step.effect)) step,
  ];

  bool rollsFor(BattleMapToken token) => characterOf(token) != null;

  bool _rollsForCasterOf(SpellEffect effect) {
    final caster = battleMap.map.tokenById(effect.casterId);
    return caster != null && rollsFor(caster);
  }

  // The number the target of [effect] has to reach.
  static int targetNumberOf(SpellEffect effect, Spell spell) =>
      effect.spellpower + (spell.test?.spellpowerModifier ?? 0);

  // The target of [effect] makes [test] to be free of it.
  Future<void> rollTest(
    SpellEffect effect,
    DiceRoll test,
    AppLocalizations l10n,
  ) async {
    final map = battleMap.map;
    final target = map.tokenById(effect.targetId);
    final caster = map.tokenById(effect.casterId);
    final character = target == null ? null : characterOf(target);
    final spell = findSpellById(effect.spellId);
    if (target == null || character == null || spell == null) return;

    final turnId = battleMap.turnId;
    final turn = SpellTurnService.turnOfTry(map, target.id);
    final made = ActiveSpellService.withTestEffects(
      CombatEffectService.applyTo(
        test,
        character: character,
        nameOf: (one) => getCombatEffectName(one.kind, l10n.localeName),
      ),
      character: character,
      nameOf: (one) => getSpellName(one, l10n.localeName),
      isAgainstSpellpower: true,
    );
    final result = await roll(
      target,
      made
          .withTarget(
            caster == null ? null : TargetActionResolver.targetOf(caster),
          )
          .withTargetNumber(targetNumberOf(effect, spell)),
    );
    if (result == null) return;

    changeCombat(target, (combat) {
      combat.endNextTestEffects();
      _pay(combat, effect);
    });
    final hasPassed = result.isSuccess ?? false;
    if (!hasPassed && canReroll(result)) {
      _open[result.id] = (effect: effect, turn: turn, turnId: turnId);
      _resist(effect, turn, turnId, hasPassed: false, canReroll: true);
    } else {
      _settle(effect, turn, turnId, hasPassed: hasPassed);
    }
  }

  bool _resist(
    SpellEffect effect,
    int? turn,
    String? turnId, {
    required bool hasPassed,
    bool canReroll = false,
  }) => battleMap.perform(
    ResistSpellEffect(
      castId: effect.castId,
      targetId: effect.targetId,
      turn: turn,
      hasPassed: hasPassed,
      staysResisted: _ruleOf(effect)?.staysResisted ?? false,
      canReroll: canReroll,
    ),
    by: by(),
    turnId: () => turnId,
  );

  // The test is over for good. A turn that is over or was taken back loses nothing.
  void _settle(
    SpellEffect effect,
    int? turn,
    String? turnId, {
    required bool hasPassed,
  }) {
    final isCounted = _resist(effect, turn, turnId, hasPassed: hasPassed);
    if (hasPassed || !isCounted) return;
    if (!(_ruleOf(effect)?.escape.losesTurnOnFailure ?? false)) return;

    if (battleMap.map.tokenById(effect.targetId) case final target?) {
      changeCombat(target, (combat) => combat.endTurn());
    }
  }

  // The target gets rid of the spell without a test.
  void leave(SpellEffect effect) {
    final map = battleMap.map;
    final target = map.tokenById(effect.targetId);
    if (target == null || characterOf(target) == null) return;

    final isFree = battleMap.perform(
      ResistSpellEffect(
        castId: effect.castId,
        targetId: effect.targetId,
        turn: SpellTurnService.turnOfTry(map, target.id),
        hasPassed: true,
      ),
      by: by(),
    );
    if (isFree) changeCombat(target, (combat) => _pay(combat, effect));
  }

  static SpellTurnRule? _ruleOf(SpellEffect effect) =>
      spellEffectRules[effect.spellId]?.turn;

  static void _pay(CharacterCombat combat, SpellEffect effect) {
    final cost = _ruleOf(effect)?.escape.cost ?? ActionCost.free;
    if (cost != ActionCost.free) combat.useAction(cost);
  }

  // The caster rolls what the spell does this turn. Magic is that of the cast.
  Future<void> rollEffect(SpellTurnRoll step, AppLocalizations l10n) async {
    final caster = characterOf(step.caster);
    if (caster == null || !step.isReady) return;

    final turnId = battleMap.turnId;
    final made = rollOf(step, l10n);
    final result = await roll(step.caster, made);
    if (result == null) return;

    final isCounted = battleMap.perform(
      UseSpellEffectRoll(
        castId: step.effect.castId,
        targetId: step.effect.targetId,
        turn: step.turn,
      ),
      by: by(),
      turnId: () => turnId,
    );
    if (!isCounted || !resolvesAttacks) return;

    if (step.roll.kind == SpellRollKind.healing) {
      targets.healTarget(result);
    } else {
      targets.hitTarget(result, isPenetrating: step.roll.isPenetrating);
    }
  }

  DiceRoll rollOf(SpellTurnRoll step, AppLocalizations l10n) {
    final caster = characterOf(step.caster);
    final made = SpellRollService.createEffectRoll(
      spell: step.spell,
      step: step.effect.step,
      attributes: [
        CharacterAttribute(
          name: SpellRollService.magicAttribute,
          baseValue: step.effect.magic,
        ),
      ],
      attributeLabel: l10n.attribute,
      bonusLabel: l10n.spellBonus,
      roll: step.roll,
    )!.withTarget(TargetActionResolver.targetOf(step.target));

    return caster == null
        ? made
        : ActiveSpellService.applyTo(
            made,
            character: caster,
            nameOf: (one) => getSpellName(one, l10n.localeName),
          );
  }

  // The roll [first] was made again as [reroll], or stands as it is. Does nothing for
  // any roll but a failed test of [rollTest].
  void settleRoll(DiceRollResult first, {DiceRollResult? reroll}) {
    final test = _open.remove(first.id);
    if (test == null) return;

    _settle(
      test.effect,
      test.turn,
      test.turnId,
      hasPassed: reroll?.isSuccess ?? false,
    );
  }

  // How the one with the effect [one] on them may break free of it by a try of their
  // own choice. Null when they may not, or it is not for this screen to roll.
  ({SpellTurnRule rule, SpellEscapeState state})? escapeOf(TokenEffect one) {
    final map = battleMap.map;
    final target = map.tokenById(one.effect.targetId);
    final rule = SpellTurnService.escapeRuleOf(map, one);
    if (target == null || rule == null || !rollsFor(target)) return null;

    return (
      rule: rule,
      state: SpellTurnService.escapeStateOf(map, one.effect, rule),
    );
  }
}
