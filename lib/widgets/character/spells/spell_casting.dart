//lib/widgets/character/spells/spell_casting.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// What casting a spell costs and gives now, and the ways to cast it. The
// spell table, the actions block and the grimoire share it, so a spell works
// and costs the same in all of them, its power step included.
class SpellCasting {
  final List<CharacterAttribute> attributes;
  final CharacterCombat combat;

  // Extra Mana every spell costs in the equipped armour.
  final int armorStrain;

  // Schools whose spells cost 1 Mana less, see OwnBonusService.
  final Set<SpellSchool> cheaperSchools;

  // Spells that still last: some raise the spellpower or the cost.
  final List<SpellInEffect> spellsInEffect;

  // What the actions and spells in effect add to a roll.
  final List<RollEffect> Function(DiceRoll roll) effectsOn;

  // False for an NPC, whose sheet does not count the actions of a turn.
  final bool countsActions;

  // The power step of each spell, by spell id. A spell not here is at its
  // weakest version. A step stays after the Mana is spent: the damage of the
  // cast is rolled next.
  final Map<String, int> steps;

  // What became of the last cast of each spell this turn, by spell id. A spell
  // not here was not cast yet.
  final Map<String, EffectRollStage> effectStages;

  // How the test of the target of the last cast of [spell] stands, or null
  // when it was cast on no one who tests against it.
  final TargetTestStage? Function(Spell spell) targetTestOf;

  // The Dragon Die of the last cast of [spell], or null when it is not known.
  final int? Function(Spell spell) castDragonDieOf;
  final void Function(Spell spell, int step) onStepChanged;

  // Makes the casting roll, against [target] when it is cast on a token of
  // the battle map, then spends the Mana and the action.
  final void Function(Spell spell, {RollTarget? target}) onCast;

  // Rolls the damage or healing of the spell.
  final ValueChanged<Spell> onRollEffect;

  const SpellCasting({
    required this.attributes,
    required this.combat,
    this.armorStrain = 0,
    this.cheaperSchools = const {},
    this.spellsInEffect = const [],
    this.effectsOn = _noEffects,
    this.countsActions = true,
    this.steps = const {},
    this.effectStages = const {},
    this.targetTestOf = _noTest,
    this.castDragonDieOf = _noDragonDie,
    required this.onStepChanged,
    required this.onCast,
    required this.onRollEffect,
  });

  static List<RollEffect> _noEffects(DiceRoll roll) => const [];

  static TargetTestStage? _noTest(Spell spell) => null;

  static int? _noDragonDie(Spell spell) => null;

  int stepOf(Spell spell) => steps[spell.id] ?? 0;

  // Mana spells in effect, such as Spell Might, add to every cast.
  int get spellsCost => spellsInEffect.total((m) => m.castingCost);

  // Mana every spell costs on top of its own cost.
  int get extraCost => armorStrain + spellsCost;

  // The Mana the cast takes, extra cost included.
  int costOf(Spell spell) => _costAt(spell, stepOf(spell));

  int _costAt(Spell spell, int step) =>
      spell.manaCostAt(step) - _discountAt(spell, step) + extraCost;

  int _discountAt(Spell spell, int step) =>
      OwnBonusService.manaDiscount(spell, step, cheaperSchools);

  int discountOf(Spell spell) => _discountAt(spell, stepOf(spell));

  bool canStrengthen(Spell spell) {
    final next = stepOf(spell) + 1;
    final maxStep = spell.maxStep;

    return (maxStep == null || next <= maxStep) &&
        _costAt(spell, next) <= combat.availableMana;
  }

  // Why the spell cannot be cast now, or null.
  ActionBlock? blockOf(Spell spell) {
    if (combat.isDying) return ActionBlock.dying;

    return costOf(spell) > combat.availableMana
        ? ActionBlock.notEnoughMana
        : null;
  }

  // The Mana of the cast is already spent when its damage is rolled, so a lack
  // of it does not matter here.
  bool get canRollEffect => !combat.isDying;

  // The damage or healing counts once after a successful cast. It still can be
  // rolled, as the GM may allow it. The sheet of an NPC does not follow turns,
  // so there it is never too early.
  bool isEffectReady(Spell spell) =>
      !countsActions || effectStageOf(spell) == EffectRollStage.ready;

  // A spell whose target was asked for a test was cast, even when the cast
  // was made before this sheet was opened again.
  EffectRollStage? effectStageOf(Spell spell) =>
      effectStages[spell.id] ??
      (targetTestOf(spell) == null ? null : EffectRollStage.ready);

  // Why the damage cannot be rolled yet or at all: the target has not made
  // their test, or passed one that leaves them no damage. Null when it can.
  TargetTestStage? effectBlockOf(Spell spell) => switch (targetTestOf(spell)) {
    TargetTestStage.awaited => TargetTestStage.awaited,
    TargetTestStage.passed when spell.test?.onSuccess is NoDamage =>
      TargetTestStage.passed,
    _ => null,
  };

  // The damage or healing of the spell at its step for the target of the last
  // cast, who may take less for passing their test.
  SpellRoll? _resultingRoll(Spell spell) {
    final onSuccess = spell.test?.onSuccess;

    return targetTestOf(spell) == TargetTestStage.passed &&
            onSuccess is ReducedDamage
        ? onSuccess.roll
        : spell.rollAt(stepOf(spell));
  }

  // A spell that takes a minute or longer is cast out of combat, so it takes
  // no action of the turn.
  bool takesMajorAction(Spell spell) =>
      countsActions && spell.castingTime == SpellCastingTime.majorAction;

  // The action the spell takes is already used. The spell still can be cast, as
  // the GM may allow more.
  bool isActionUsed(Spell spell) =>
      takesMajorAction(spell) && !combat.hasMajorAction;

  int spellpower(Spell spell) =>
      SpellRollService.spellpower(spell, attributes) + spellpowerBonus;

  // What spells in effect add to the spellpower.
  int get spellpowerBonus => spellsInEffect.total((m) => m.spellpower);

  // The casting roll, without the effects that are added once it is made.
  DiceRoll castingRoll(
    Spell spell, {
    String attributeLabel = '',
    String focusLabel = '',
  }) => SpellRollService.createCastingRoll(
    spell: spell,
    attributes: attributes,
    attributeLabel: attributeLabel,
    focusLabel: focusLabel,
    step: stepOf(spell),
  );

  // The damage or healing roll at the power step, without the effects too.
  // Null for a spell without one.
  DiceRoll? effectRoll(
    Spell spell, {
    String attributeLabel = '',
    String bonusLabel = '',
    String dragonDieLabel = '',
  }) => SpellRollService.createEffectRoll(
    spell: spell,
    step: stepOf(spell),
    attributes: attributes,
    attributeLabel: attributeLabel,
    bonusLabel: bonusLabel,
    roll: _resultingRoll(spell),
    castDragonDie: castDragonDieOf(spell),
    dragonDieLabel: dragonDieLabel,
  );

  // The damage or healing at the power step, or null. A target who passed
  // their test may take less, see [effectRoll].
  SpellRoll? effectOf(Spell spell) => _resultingRoll(spell);

  // That damage or healing as "2d6 + 3" with the effects in it, or null.
  String? effectText(Spell spell) {
    final roll = effectRoll(spell);
    if (roll == null) return null;

    final changed = roll.withEffects(effectsOn(roll));
    return formatDamage(changed.diceCount, changed.totalModifier);
  }
}
