//lib/widgets/character/spells/spell_casting.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/models/table/cast_test.dart';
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

  // Whom the last cast of [spell] was made on, or null for no one on the map.
  final RollTarget? Function(Spell spell) castTargetOf;

  // The Dragon Die of the last cast of [spell], or null when it is not known.
  final int? Function(Spell spell) castDragonDieOf;

  // The tests of the last cast of [spell] on those it covers or went on to, see
  // Spell.area and Spell.secondaryTargets. Empty for none.
  final List<CastTest> Function(Spell spell) secondaryTestsOf;

  final void Function(Spell spell, int step) onStepChanged;

  // Makes the casting roll, against [target] when it is cast on a token of
  // the battle map and on to [secondaries], then spends the Mana and the
  // action. All those in the area of a spell are [secondaries], with no [target].
  // [mainTargetId] is the token of the one among them the area is around, see
  // CircleAtPoint.isAroundTarget, and [place] the middle of the area picked there.
  final void Function(
    Spell spell, {
    RollTarget? target,
    List<RollTarget> secondaries,
    String? mainTargetId,
    HexCell? place,
  })
  onCast;

  // Rolls the damage or healing of the spell.
  final ValueChanged<Spell> onRollEffect;

  // The caster as a target. Null when nobody can be healed here.
  final RollTarget? selfTarget;

  // Who on the battle map the spell reaches from the caster now, for a spell
  // whose target is picked in the grimoire, see [isPickedInGrimoire].
  final List<RollTarget> Function(Spell spell) targetsInReach;

  // This casting as it is by now, for what outlives the build it was made for.
  final SpellCasting Function()? latest;

  const SpellCasting({
    required this.attributes,
    required this.combat,
    this.armorStrain = 0,
    this.cheaperSchools = const {},
    this.spellsInEffect = const [],
    this.effectsOn = _noEffects,
    this.steps = const {},
    this.effectStages = const {},
    this.targetTestOf = _noTest,
    this.castTargetOf = _noTarget,
    this.castDragonDieOf = _noDragonDie,
    this.secondaryTestsOf = _noSecondaryTests,
    required this.onStepChanged,
    required this.onCast,
    required this.onRollEffect,
    this.selfTarget,
    this.targetsInReach = _noTargets,
    this.latest,
  });

  static List<RollEffect> _noEffects(DiceRoll roll) => const [];

  static List<RollTarget> _noTargets(Spell spell) => const [];

  static TargetTestStage? _noTest(Spell spell) => null;

  static RollTarget? _noTarget(Spell spell) => null;

  static int? _noDragonDie(Spell spell) => null;

  static List<CastTest> _noSecondaryTests(Spell spell) => const [];

  // This casting with the power step of [spell] that [targets] picked for it pay
  // for, see PickedTargets. A spell not paid for by its targets keeps its step.
  SpellCasting withTargets(Spell spell, int targets) {
    if (!spell.isPaidPerTarget || targets == 0) return this;

    return SpellCasting(
      attributes: attributes,
      combat: combat,
      armorStrain: armorStrain,
      cheaperSchools: cheaperSchools,
      spellsInEffect: spellsInEffect,
      effectsOn: effectsOn,
      steps: {...steps, spell.id: targets - 1},
      effectStages: effectStages,
      targetTestOf: targetTestOf,
      castTargetOf: castTargetOf,
      castDragonDieOf: castDragonDieOf,
      secondaryTestsOf: secondaryTestsOf,
      onStepChanged: onStepChanged,
      onCast: onCast,
      onRollEffect: onRollEffect,
      selfTarget: selfTarget,
      targetsInReach: targetsInReach,
      latest: latest,
    );
  }

  // How many targets can be picked for [spell] one by one now. Null for any
  // other spell.
  int? maxTargetsOf(Spell spell) => switch (spell.area) {
    PickedTargets(perMagic: final perMagic?) => max(
      0,
      perMagic *
          SpellRollService.attributeValue(
            attributes,
            SpellRollService.magicAttribute,
          ),
    ),
    PickedTargets() => 1 + maxAffordableStep(spell),
    _ => null,
  };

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

  // The highest power step the Mana pays for now, no higher than the spell
  // allows.
  int maxAffordableStep(Spell spell) {
    var step = 0;
    while (true) {
      final next = step + 1;
      final maxStep = spell.maxStep;
      if (maxStep != null && next > maxStep) return step;
      if (spell.scaling == null ||
          _costAt(spell, next) > combat.availableMana) {
        return step;
      }
      step = next;
    }
  }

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

  // Whether the zone of [spell] on the battle map asks for its damage itself, for
  // those who come to it, and the cast deals none.
  bool isEffectOfZone(Spell spell) =>
      combat.tokenEffects != null &&
      !spell.isCustom &&
      ActiveSpellService.isZone(spell.id) &&
      spell.test?.timing == SpellTestTiming.inArea;

  // Whether the map asks for the damage or the healing of [spell] when its time comes,
  // see SpellEffectRule.isRolledOnMap.
  bool isEffectLater(Spell spell) =>
      combat.tokenEffects != null &&
      !spell.isCustom &&
      (spellEffectRules[spell.id]?.isRolledOnMap ?? false);

  // Whether the last cast of [spell] is on a token, for which the map asks later.
  bool isLeftToMap(Spell spell) =>
      isEffectLater(spell) && castTargetOf(spell)?.tokenId != null;

  // The damage or healing counts once after a successful cast. It still can be
  // rolled, as the GM may allow it.
  bool isEffectReady(Spell spell) =>
      effectStageOf(spell) == EffectRollStage.ready;

  // A spell whose target was asked for a test was cast, even when the cast
  // was made before this sheet was opened again.
  EffectRollStage? effectStageOf(Spell spell) =>
      effectStages[spell.id] ??
      (targetTestOf(spell) == null && secondaryTestsOf(spell).isEmpty
          ? null
          : EffectRollStage.ready);

  // Why the damage cannot be rolled yet or at all: one of the targets, who share
  // the roll, has not made their test, or all of them passed a test that leaves
  // them no damage. Null when it can.
  TargetTestStage? effectBlockOf(Spell spell) {
    final stages = [
      ?targetTestOf(spell),
      for (final test in secondaryTestsOf(spell)) test.stage,
    ];
    if (stages.contains(TargetTestStage.awaited)) {
      return TargetTestStage.awaited;
    }

    return stages.isNotEmpty &&
            spell.test?.onSuccess is NoDamage &&
            stages.every((stage) => stage == TargetTestStage.passed)
        ? TargetTestStage.passed
        : null;
  }

  // The damage or healing of the spell at its step for the target of the last
  // cast, who may take less for passing their test.
  SpellRoll? _resultingRoll(Spell spell) {
    final roll = spell.rollAt(stepOf(spell));
    if (targetTestOf(spell) != TargetTestStage.passed) return roll;

    // All the targets share the whole roll and each takes their dice of it.
    if (spell.secondaryTargets != null) return roll;

    return switch (spell.test?.onSuccess) {
      ReducedDamage(:final roll) => roll,
      OneDieLess() => roll?.withOneDieLess,
      _ => roll,
    };
  }

  // A spell that takes a minute or longer is cast out of combat, so it takes
  // no action of the turn.
  bool takesMajorAction(Spell spell) =>
      spell.castingTime == SpellCastingTime.majorAction;

  // Such a spell is cast only in the grimoire. The custom ones of the NPCs are
  // cast anywhere.
  bool isCastInGrimoire(Spell spell) =>
      !takesMajorAction(spell) && !spell.isCustom;

  // Whether the targets of such a spell are picked there too, by name. A place on the
  // battle map is always picked on it.
  bool isPickedInGrimoire(Spell spell) =>
      isCastInGrimoire(spell) &&
      !(spell.area is CircleAtPoint && spell.isPickedOnMap);

  // It takes longer than a turn. It still can be cast, as the GM may allow it.
  bool isTooLongForFight(Spell spell) =>
      isCastInGrimoire(spell) && combat.isInEncounter;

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
