//lib/models/spells/spell_modifiers.dart

// What a spell forbids. The app greys these actions, the player may still take
// them: the game master may allow more.
enum SpellRestriction {
  none,

  // The turn has no major action.
  noMajorAction,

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
  final int armor;
  final int speed;
  final int attack;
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

  // Added to the attributes, by their names, and so to all that depends on them.
  final Map<String, int> attributes;

  // The cost of Lightning Attack, which may then be bought several times a round.
  // Null when the spell does not change it.
  final int? lightningAttackCost;

  final SpellRestriction restriction;
  final bool isImmuneToDamage;

  const SpellModifiers({
    this.defence = 0,
    this.shieldDefence,
    this.armor = 0,
    this.speed = 0,
    this.attack = 0,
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
    this.attributes = const {},
    this.lightningAttackCost,
    this.restriction = SpellRestriction.none,
    this.isImmuneToDamage = false,
  });

  int attribute(String name) => attributes[name] ?? 0;

  SpellModifiers copyWith({
    int? shieldDefence,
    int? armor,
    int? meleeDamage,
    int? penetratingMeleeDamage,
  }) => SpellModifiers(
    defence: defence,
    shieldDefence: shieldDefence ?? this.shieldDefence,
    armor: armor ?? this.armor,
    speed: speed,
    attack: attack,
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
    attributes: attributes,
    lightningAttackCost: lightningAttackCost,
    restriction: restriction,
    isImmuneToDamage: isImmuneToDamage,
  );

  // How much it changes in all, to tell whether that has changed for one cast, see
  // TokenEffect.
  int get weight => [
    defence,
    shieldDefence ?? 0,
    armor,
    speed,
    attack,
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
    ...attributes.values,
    if (lightningAttackCost != null) 1,
    restriction.index,
    if (isImmuneToDamage) 1,
  ].fold(0, (sum, value) => sum + value.abs());
}
