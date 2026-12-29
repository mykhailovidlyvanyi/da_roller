//lib/models/dice/dice_roll.dart

import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_target.dart';

enum DiceRollType {
  attribute,
  attack,
  // A spellcasting roll: 3d6 that generate stunt points on doubles, as an
  // attack, but for spell stunts rather than combat ones.
  spellcasting,
  damage,
  simple3d6roll,
  simple2d6roll,
  simple1d6roll,
  attributeGeneration,
}

extension DiceRollTypeStunts on DiceRollType {
  // True for 3d6 rolls that generate stunt points on doubles: attacks and
  // spellcasting. Other rolls, attribute tests included, leave the stunt
  // points of the last such roll as they are.
  bool get canGenerateStunts => switch (this) {
    DiceRollType.attack || DiceRollType.spellcasting => true,
    DiceRollType.attribute ||
    DiceRollType.damage ||
    DiceRollType.simple3d6roll ||
    DiceRollType.simple2d6roll ||
    DiceRollType.simple1d6roll ||
    DiceRollType.attributeGeneration => false,
  };
}

// What gives a roll more stunt points. [name] is shown.
typedef StuntPointBonus = ({String name, int bonus});

// Marks a roll made again. [talentId] is the talent that allowed it, null when
// it may be one of several.
typedef DiceReroll = ({String? talentId});

class DiceRoll {
  final DiceRollType type;
  final int diceCount;

  // Values of a die: 6, or 3 for a d3 - the same cube with the faces
  // 1, 1, 2, 2, 3, 3.
  final int diceSides;

  final int modifier;
  final String? modifierLabel;

  // A second modifier shown apart from the first one, for example the bonus
  // of a focus next to the attribute value.
  final int? extraModifier;
  final String? extraModifierLabel;

  // A third modifier shown after the extra one, for example the attack
  // bonus of a weapon next to the attribute and the focus.
  final int? bonusModifier;
  final String? bonusModifierLabel;

  final int? targetDieIndex;

  // The total the roll must equal or beat, such as the target number of a
  // spell. Null for a roll without one.
  final int? targetNumber;

  // True when the players must not see [targetNumber], as the Defence of the
  // target of an attack: only whether the roll reached it shows.
  final bool hidesTargetNumber;

  // False for an attack that gives no stunt points even on doubles, such as
  // one with an off-hand weapon.
  final bool givesStuntPoints;

  // Added to the dragon die when the roll generates stunt points.
  final List<StuntPointBonus> stuntPointBonuses;

  // What the roll gives once it reaches its target number, without doubles too.
  final List<StuntPointBonus> sureStuntPoints;

  // Null for a roll made for the first time.
  final DiceReroll? reroll;

  // What the roll is for, shown in the roll history. Null for rolls of the
  // dice panel itself.
  final DiceRollSubject? subject;

  // Who the roll is made against on the battle map. Null for a roll against
  // no one.
  final RollTarget? target;

  // TurnAttack.id of an attack whose hit another device tells. Null for any
  // other roll.
  final String? askedAttackId;

  // How much of the damage pierces armour, though the rest of it does not, such as
  // that of Frost Weapons. It is in [totalModifier] already.
  final int penetratingBonus;

  const DiceRoll({
    required this.type,
    required this.diceCount,
    this.diceSides = 6,
    this.modifier = 0,
    this.modifierLabel,
    this.extraModifier,
    this.extraModifierLabel,
    this.bonusModifier,
    this.bonusModifierLabel,
    this.targetDieIndex,
    this.targetNumber,
    this.hidesTargetNumber = false,
    this.givesStuntPoints = true,
    this.stuntPointBonuses = const [],
    this.sureStuntPoints = const [],
    this.reroll,
    this.subject,
    this.target,
    this.askedAttackId,
    this.penetratingBonus = 0,
  }) : assert(diceCount > 0),
       assert(diceSides == 6 || diceSides == 3),
       assert(
         type != DiceRollType.simple1d6roll ||
             (diceCount == 1 &&
                 targetDieIndex != null &&
                 targetDieIndex >= 0 &&
                 targetDieIndex < 3),
       );

  // Whether doubles on this roll generate stunt points.
  bool get canGenerateStunts => givesStuntPoints && type.canGenerateStunts;

  int get totalModifier =>
      modifier + (extraModifier ?? 0) + (bonusModifier ?? 0);

  // This roll with [bonus] added to the third modifier, whose label then
  // names everything in it. Unchanged for a bonus of 0.
  DiceRoll withBonus(int bonus, String label) {
    if (bonus == 0) return this;

    final current = bonusModifier ?? 0;

    return _copy(
      diceCount: diceCount,
      bonusModifier: current + bonus,
      bonusModifierLabel: current == 0 ? label : '$bonusModifierLabel + $label',
    );
  }

  // This damage with [bonus] of it, added already, piercing armour.
  DiceRoll withPenetratingBonus(int bonus) => bonus == 0
      ? this
      : _copy(
          diceCount: diceCount,
          bonusModifier: bonusModifier,
          bonusModifierLabel: bonusModifierLabel,
          penetratingBonus: penetratingBonus + bonus,
        );

  // This roll with [count] more dice of the same kind.
  DiceRoll withExtraDice(int count) => count == 0
      ? this
      : _copy(
          diceCount: diceCount + count,
          bonusModifier: bonusModifier,
          bonusModifierLabel: bonusModifierLabel,
        );

  DiceRoll withStuntPoints(List<StuntPointBonus> bonuses) => bonuses.isEmpty
      ? this
      : _copy(
          diceCount: diceCount,
          bonusModifier: bonusModifier,
          bonusModifierLabel: bonusModifierLabel,
          stuntPointBonuses: [...stuntPointBonuses, ...bonuses],
        );

  DiceRoll withSureStuntPoints(List<StuntPointBonus> bonuses) => bonuses.isEmpty
      ? this
      : _copy(
          diceCount: diceCount,
          bonusModifier: bonusModifier,
          bonusModifierLabel: bonusModifierLabel,
          sureStuntPoints: [...sureStuntPoints, ...bonuses],
        );

  DiceRoll withoutStuntPoints() => _copy(
    diceCount: diceCount,
    bonusModifier: bonusModifier,
    bonusModifierLabel: bonusModifierLabel,
    givesStuntPoints: false,
  );

  // The same roll made again, with every bonus of the first one: it is the same
  // test, so a bonus the first one used up still counts.
  DiceRoll asReroll({String? talentId}) => _copy(
    diceCount: diceCount,
    bonusModifier: bonusModifier,
    bonusModifierLabel: bonusModifierLabel,
    reroll: (talentId: talentId),
  );

  // This roll made against [target]. Unchanged for null.
  DiceRoll withTarget(RollTarget? target) => target == null
      ? this
      : _copy(
          diceCount: diceCount,
          bonusModifier: bonusModifier,
          bonusModifierLabel: bonusModifierLabel,
          target: target,
        );

  // This roll against [targetNumber], such as an attack against the Defence
  // of its target, which [isHidden] keeps from the players. Unchanged for
  // null.
  DiceRoll withTargetNumber(int? targetNumber, {bool isHidden = false}) =>
      targetNumber == null
      ? this
      : _copy(
          diceCount: diceCount,
          bonusModifier: bonusModifier,
          bonusModifierLabel: bonusModifierLabel,
          targetNumber: targetNumber,
          hidesTargetNumber: isHidden,
        );

  // This attack, against a Defence only another device knows.
  DiceRoll asAskedAttack(String attackId) => _copy(
    diceCount: diceCount,
    bonusModifier: bonusModifier,
    bonusModifierLabel: bonusModifierLabel,
    hidesTargetNumber: true,
    askedAttackId: attackId,
  );

  DiceRoll _copy({
    required int diceCount,
    required int? bonusModifier,
    required String? bonusModifierLabel,
    List<StuntPointBonus>? stuntPointBonuses,
    List<StuntPointBonus>? sureStuntPoints,
    bool? givesStuntPoints,
    DiceReroll? reroll,
    RollTarget? target,
    int? targetNumber,
    bool? hidesTargetNumber,
    String? askedAttackId,
    int? penetratingBonus,
  }) {
    return DiceRoll(
      type: type,
      diceCount: diceCount,
      diceSides: diceSides,
      modifier: modifier,
      modifierLabel: modifierLabel,
      extraModifier: extraModifier,
      extraModifierLabel: extraModifierLabel,
      bonusModifier: bonusModifier,
      bonusModifierLabel: bonusModifierLabel,
      targetDieIndex: targetDieIndex,
      targetNumber: targetNumber ?? this.targetNumber,
      hidesTargetNumber: hidesTargetNumber ?? this.hidesTargetNumber,
      givesStuntPoints: givesStuntPoints ?? this.givesStuntPoints,
      stuntPointBonuses: stuntPointBonuses ?? this.stuntPointBonuses,
      sureStuntPoints: sureStuntPoints ?? this.sureStuntPoints,
      reroll: reroll ?? this.reroll,
      subject: subject,
      target: target ?? this.target,
      askedAttackId: askedAttackId ?? this.askedAttackId,
      penetratingBonus: penetratingBonus ?? this.penetratingBonus,
    );
  }
}
