//lib/models/spells/spell_modifiers.dart

import 'package:collection/collection.dart';

// What a spell forbids. The app greys these actions, the player may still take
// them: the game master may allow more.
enum SpellRestriction {
  none,

  // No Run and no charge. The Move is free.
  noRun,

  // The turn has no major action.
  noMajorAction,

  // The feet are held. The rest of the actions are free.
  noMove,

  // No movement and no attacks, spells that attack included.
  noMoveOrAttack,

  // Nothing at all.
  noActions,
}

// What a spell in effect changes on the sheet.
class SpellModifiers {
  final int defence;

  // Defence set to the spellpower, as Arcane Shield does. Null otherwise.
  final int? shieldDefence;

  // Added to Defence against ranged attacks only.
  final int rangedDefence;
  final int armor;
  final int speed;
  final int attack;

  // Added to the attacks with melee weapons or with ranged ones only.
  final int meleeAttack;
  final int rangedAttack;

  // Added to the casting rolls only.
  final int spellcasting;

  // Added to the damage of any weapon, and of bare hands.
  final int damage;
  final int meleeDamage;

  // Melee damage that pierces armour, though the rest of the damage does not.
  final int penetratingMeleeDamage;

  // Extra d6 of melee damage.
  final int meleeDamageDice;

  // Damage of primal attack spells.
  final int primalDamage;
  final int spellpower;

  // Extra Mana for every spell cast.
  final int castingCost;

  // Added to the stunt points of a roll that generates them.
  final int stuntPoints;

  // How much less Pierce Armor costs with a melee weapon.
  final int pierceArmorDiscount;

  // Added to every test, attack and spellcasting rolls included.
  final int tests;

  // Added to the tests against the spellpower of somebody's spell only.
  final int testsAgainstSpellpower;

  // Added to the tests of Willpower and of its focuses only.
  final int willpowerTests;

  // Added to the attributes, by their names, and so to all that depends on them.
  final Map<String, int> attributes;

  // The cost of Lightning Attack, which may then be bought several times a round.
  // Null when the spell does not change it.
  final int? lightningAttackCost;

  final SpellRestriction restriction;
  final bool isImmuneToDamage;

  // The number Defence or Speed is, whatever else changes it but the player by hand.
  // Null when the spell does not set it.
  final int? setDefence;
  final int? setSpeed;

  // Whether Dexterity above 0 adds nothing to Defence or to Speed.
  final bool losesDexterityToDefence;
  final bool losesDexterityToSpeed;

  // How many percent of Speed are gone. What is taken off is rounded up.
  final int speedCutPercent;

  // Whether nothing gives Health back.
  final bool blocksHealing;

  // Whether no roll gives stunt points.
  final bool blocksStuntPoints;

  // Whether the target can cast no spells.
  final bool blocksCasting;

  // What everybody who attacks the target gets: added to the attack, to the damage,
  // and the stunt points of a hit, without doubles too.
  final int attackAgainst;
  final int damageAgainst;
  final int stuntPointsAgainst;

  const SpellModifiers({
    this.defence = 0,
    this.shieldDefence,
    this.rangedDefence = 0,
    this.armor = 0,
    this.speed = 0,
    this.attack = 0,
    this.meleeAttack = 0,
    this.rangedAttack = 0,
    this.spellcasting = 0,
    this.damage = 0,
    this.meleeDamage = 0,
    this.penetratingMeleeDamage = 0,
    this.meleeDamageDice = 0,
    this.primalDamage = 0,
    this.spellpower = 0,
    this.castingCost = 0,
    this.stuntPoints = 0,
    this.pierceArmorDiscount = 0,
    this.tests = 0,
    this.testsAgainstSpellpower = 0,
    this.willpowerTests = 0,
    this.attributes = const {},
    this.lightningAttackCost,
    this.restriction = SpellRestriction.none,
    this.isImmuneToDamage = false,
    this.setDefence,
    this.setSpeed,
    this.losesDexterityToDefence = false,
    this.losesDexterityToSpeed = false,
    this.speedCutPercent = 0,
    this.blocksHealing = false,
    this.blocksStuntPoints = false,
    this.blocksCasting = false,
    this.attackAgainst = 0,
    this.damageAgainst = 0,
    this.stuntPointsAgainst = 0,
  });

  int attribute(String name) => attributes[name] ?? 0;

  SpellModifiers copyWith({
    int? shieldDefence,
    int? armor,
    int? speed,
    int? meleeDamage,
    int? penetratingMeleeDamage,
  }) => SpellModifiers(
    defence: defence,
    shieldDefence: shieldDefence ?? this.shieldDefence,
    rangedDefence: rangedDefence,
    armor: armor ?? this.armor,
    speed: speed ?? this.speed,
    attack: attack,
    meleeAttack: meleeAttack,
    rangedAttack: rangedAttack,
    spellcasting: spellcasting,
    damage: damage,
    meleeDamage: meleeDamage ?? this.meleeDamage,
    penetratingMeleeDamage:
        penetratingMeleeDamage ?? this.penetratingMeleeDamage,
    meleeDamageDice: meleeDamageDice,
    primalDamage: primalDamage,
    spellpower: spellpower,
    castingCost: castingCost,
    stuntPoints: stuntPoints,
    pierceArmorDiscount: pierceArmorDiscount,
    tests: tests,
    testsAgainstSpellpower: testsAgainstSpellpower,
    willpowerTests: willpowerTests,
    attributes: attributes,
    lightningAttackCost: lightningAttackCost,
    restriction: restriction,
    isImmuneToDamage: isImmuneToDamage,
    setDefence: setDefence,
    setSpeed: setSpeed,
    losesDexterityToDefence: losesDexterityToDefence,
    losesDexterityToSpeed: losesDexterityToSpeed,
    speedCutPercent: speedCutPercent,
    blocksHealing: blocksHealing,
    blocksStuntPoints: blocksStuntPoints,
    blocksCasting: blocksCasting,
    attackAgainst: attackAgainst,
    damageAgainst: damageAgainst,
    stuntPointsAgainst: stuntPointsAgainst,
  );

  // The numbers it adds or takes, for which more is always the same way.
  List<int> get _numbers => [
    defence,
    rangedDefence,
    armor,
    speed,
    attack,
    meleeAttack,
    rangedAttack,
    spellcasting,
    damage,
    meleeDamage,
    penetratingMeleeDamage,
    meleeDamageDice,
    primalDamage,
    spellpower,
    castingCost,
    stuntPoints,
    pierceArmorDiscount,
    tests,
    testsAgainstSpellpower,
    willpowerTests,
    attackAgainst,
    damageAgainst,
    stuntPointsAgainst,
  ];

  // Whether one adds to what the other takes from, as an Entropic Cloud does for the
  // two sides.
  bool isOppositeOf(SpellModifiers other) =>
      _numbers.indexed.any(
        (one) => one.$2.sign * other._numbers[one.$1].sign < 0,
      ) ||
      attributes.entries.any(
        (one) => one.value.sign * other.attribute(one.key).sign < 0,
      );

  // The rest of what it changes, but for the attributes.
  List<Object?> get _others => [
    shieldDefence,
    lightningAttackCost,
    restriction,
    isImmuneToDamage,
    setDefence,
    setSpeed,
    losesDexterityToDefence,
    losesDexterityToSpeed,
    speedCutPercent,
    blocksHealing,
    blocksStuntPoints,
    blocksCasting,
  ];

  @override
  bool operator ==(Object other) =>
      identical(other, this) ||
      other is SpellModifiers &&
          const ListEquality<int>().equals(other._numbers, _numbers) &&
          const ListEquality<Object?>().equals(other._others, _others) &&
          const MapEquality<String, int>().equals(other.attributes, attributes);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(_numbers),
    Object.hashAll(_others),
    const MapEquality<String, int>().hash(attributes),
  );
}
