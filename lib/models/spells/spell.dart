//lib/models/spells/spell.dart

import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/models/spells/spell_prerequisite.dart';
import 'package:da_roller/models/spells/spell_test.dart';

// The four schools of magic. Every spell belongs to exactly one of them.
enum SpellSchool {
  creation,
  entropy,
  spirit,
  primal;

  String get nameId => 'spell_school.$name';
}

// The four kinds of spells, shown in brackets after the school.
enum SpellType {
  attack,
  defense,
  enhancement,
  utility;

  String get nameId => 'spell_type.$name';
}

// How long it takes to cast a spell.
enum SpellCastingTime {
  majorAction('major_action'),
  oneMinute('one_minute'),
  fiveMinutes('five_minutes'),
  oneHour('one_hour');

  final String id;

  const SpellCastingTime(this.id);

  String get nameId => 'spell_casting_time.$id';
}

// What a spell roll does to its targets.
enum SpellRollKind {
  damage,
  healing,

  // Mana the targets regain.
  manaGain,

  // Mana the targets lose.
  manaLoss;

  bool get isMana => this == manaGain || this == manaLoss;
}

// The damage or healing a spell rolls when it is cast, such as
// 2d6 + Magic penetrating damage. Only the main effect of the spell, the one
// the caster rolls on the cast, is kept here: the rest is in the description.
class SpellRoll {
  final SpellRollKind kind;
  final int diceCount;

  // A flat bonus, as the +1 of 1d6+1.
  final int bonus;

  // The attribute added to the roll, as CharacterAttribute.name, such as
  // MAGIC. Null when no attribute is added.
  final String? attribute;

  // Penetrating damage ignores armor.
  final bool isPenetrating;

  // The Dragon Die of the casting roll is added, as for Arcane Bolt.
  final bool addsCastDragonDie;

  const SpellRoll.damage(
    this.diceCount, {
    this.bonus = 0,
    this.attribute,
    this.isPenetrating = false,
    this.addsCastDragonDie = false,
  }) : kind = SpellRollKind.damage;

  const SpellRoll.healing(this.diceCount, {this.bonus = 0, this.attribute})
    : kind = SpellRollKind.healing,
      isPenetrating = false,
      addsCastDragonDie = false;

  const SpellRoll.mana(
    this.diceCount, {
    required bool isLoss,
    this.bonus = 0,
    this.attribute,
  }) : kind = isLoss ? SpellRollKind.manaLoss : SpellRollKind.manaGain,
       isPenetrating = false,
       addsCastDragonDie = false;

  // The same roll with one die less, no fewer than none.
  SpellRoll get withOneDieLess => SpellRoll._(
    kind: kind,
    diceCount: diceCount > 0 ? diceCount - 1 : 0,
    bonus: bonus,
    attribute: attribute,
    isPenetrating: isPenetrating,
    addsCastDragonDie: addsCastDragonDie,
  );

  SpellRoll _withSteps(int steps, SpellScaling scaling) {
    return SpellRoll._(
      kind: kind,
      diceCount: diceCount + steps * scaling.dicePerStep,
      bonus: bonus + steps * scaling.bonusPerStep,
      attribute: attribute,
      isPenetrating: isPenetrating,
      addsCastDragonDie: addsCastDragonDie,
    );
  }

  const SpellRoll._({
    required this.kind,
    required this.diceCount,
    required this.bonus,
    required this.attribute,
    required this.isPenetrating,
    required this.addsCastDragonDie,
  });
}

// The Health a spell gives by itself, and to whom. A healing spell without it
// only shows its roll, and the players count the rest.
sealed class SpellHealing {
  const SpellHealing();
}

// The target regains the healing roll of the spell.
class RolledHealing extends SpellHealing {
  const RolledHealing();
}

// The caster regains all the damage the spell dealt through the armour, even
// when the target had less Health left.
class DrainedHealing extends SpellHealing {
  const DrainedHealing();
}

// No roll: a dying target regains [base] + [targetAttribute] of their own +
// [casterAttribute] of the caster. Nobody else regains anything.
class RevivingHealing extends SpellHealing {
  final int base;

  // As CharacterAttribute.name.
  final String targetAttribute;
  final String casterAttribute;

  const RevivingHealing(
    this.base, {
    required this.targetAttribute,
    required this.casterAttribute,
  });
}

// What each power step of a spell adds.
enum SpellScalingUnit {
  round,
  minute,
  hour,
  target;

  String get nameId => 'spell_scaling_unit.$name';
}

// How a spell grows stronger when more mana is spent on the cast: every
// step costs stepCost more mana and adds one unit, more dice or a bonus.
// Step 0 is the weakest version, the base cost of the spell.
// The targets a spell goes on to after its first one, as the arcs of Chain
// Lightning: as many as the power step of the cast, each no farther than
// [meters] from the first target. They share one roll of [roll].
class SpellSecondaryTargets {
  final int meters;
  final SpellRoll roll;

  const SpellSecondaryTargets({required this.meters, required this.roll});
}

class SpellScaling {
  final int stepCost;

  // The highest step. Null when the rulebook sets no limit: then only the
  // Mana of the caster does.
  final int? maxSteps;

  // What a step adds: a round, a minute, an hour or a target. Null when a
  // step only makes the roll stronger.
  final SpellScalingUnit? unit;

  // The units the weakest version gives, such as 1 hour. Null when they
  // depend on an attribute, such as half your Magic in rounds: then only
  // the added units are shown.
  final int? baseAmount;

  // Dice and bonus the roll gains for every step.
  final int dicePerStep;
  final int bonusPerStep;

  const SpellScaling({
    required this.stepCost,
    this.maxSteps,
    this.unit,
    this.baseAmount = 1,
    this.dicePerStep = 0,
    this.bonusPerStep = 0,
  });
}

// A spell from the rulebook. Texts are looked up by nameId and descriptionId.
// A custom spell, such as one only a game master's NPC knows, carries its
// own texts instead.
class Spell {
  final String id;
  final SpellSchool school;
  final SpellType type;

  // The lowest number of mana points the spell costs.
  final int manaCost;

  // The highest cost for spells with a range such as "3-8 MP".
  final int? maxManaCost;

  // True when more mana can be spent for a bigger effect, shown as "6+ MP".
  final bool isScalable;

  final SpellCastingTime castingTime;

  // The spellcasting roll must equal or beat this number.
  final int targetNumber;

  // The test the targets make against the spell, or null when they make none.
  final SpellTest? test;

  // All of these are needed to learn the spell. Empty when the spell has no
  // prerequisite.
  final List<SpellPrerequisite> prerequisites;

  // The damage or healing rolled on the cast, or null.
  final SpellRoll? roll;

  // Null for a spell that heals nobody by itself.
  final SpellHealing? healing;

  // Whether the caster may cast it on themselves instead of a target.
  final bool canTargetSelf;

  // How the spell grows stronger for more mana, or null for a spell cast
  // one way only.
  final SpellScaling? scaling;

  // The targets after the first one, or null for a spell with one target.
  final SpellSecondaryTargets? secondaryTargets;

  // Whom the cast covers, or null for a spell with one target, or with none.
  final SpellArea? area;

  // How far the spell reaches from the caster, as the battle map shows it,
  // see ActionReachService. Empty for a spell on the caster only, one out of
  // combat, or one whose range the rulebook text does not give.
  final List<ReachZone> reach;

  // The name and description of a custom spell. Null for a catalog spell,
  // whose texts are translated.
  final String? customName;
  final String? customDescription;

  const Spell({
    required this.id,
    required this.school,
    required this.type,
    required this.manaCost,
    this.maxManaCost,
    this.isScalable = false,
    required this.castingTime,
    required this.targetNumber,
    this.test,
    this.prerequisites = const [],
    this.roll,
    this.healing,
    this.canTargetSelf = false,
    this.scaling,
    this.secondaryTargets,
    this.area,
    this.reach = const [],
    this.customName,
    this.customDescription,
  });

  bool get isCustom => customName != null;

  String get nameId => 'spell.$id.name';
  String get descriptionId => 'spell.$id.description';

  bool get hasTest => test != null;

  // Whether the caster picks the area or the targets on the battle map. Not
  // while nothing tells how far the spell reaches.
  bool get isPickedOnMap => area != null && reach.isNotEmpty;

  // Whether each target after the first one is a power step of the spell, see
  // PickedTargets.
  bool get isPaidPerTarget => switch (area) {
    PickedTargets(:final isPaidPerTarget) => isPaidPerTarget,
    _ => false,
  };

  // The highest power step: 0 for a spell cast one way only, null when
  // only the Mana of the caster limits it.
  int? get maxStep => scaling == null ? 0 : scaling!.maxSteps;

  // The mana the spell costs at the power step, armor strain not included.
  int manaCostAt(int step) => manaCost + step * (scaling?.stepCost ?? 0);

  // The roll of the spell at the power step, or null without a roll.
  SpellRoll? rollAt(int step) {
    final roll = this.roll;
    final scaling = this.scaling;

    if (roll == null || scaling == null || step == 0) return roll;

    return roll._withSteps(step, scaling);
  }

  // The units the spell gives at the power step, such as 3 for 3 hours,
  // or null when the steps add no units.
  int? amountAt(int step) {
    final scaling = this.scaling;

    if (scaling?.unit == null) return null;

    return (scaling!.baseAmount ?? 0) + step;
  }

  // The cost as the rulebook writes it: "15", "3-8" or "6+".
  String get manaCostLabel {
    if (maxManaCost != null) return '$manaCost-$maxManaCost';
    if (isScalable) return '$manaCost+';
    return '$manaCost';
  }
}
