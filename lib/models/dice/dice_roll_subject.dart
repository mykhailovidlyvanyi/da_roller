//lib/models/dice/dice_roll_subject.dart

// What a roll of the character is for. Kept as ids rather than texts, so the
// roll history follows the language of the app.
sealed class DiceRollSubject {
  const DiceRollSubject();
}

// A test of an attribute, such as STRENGTH.
class AttributeRollSubject extends DiceRollSubject {
  final String attributeName;

  const AttributeRollSubject(this.attributeName);
}

// A test of a focus of an attribute.
class FocusRollSubject extends DiceRollSubject {
  final String attributeName;
  final String focusId;

  const FocusRollSubject({required this.attributeName, required this.focusId});
}

// The attack roll of a weapon.
class AttackRollSubject extends DiceRollSubject {
  // Catalog id and name of the weapon, as in Weapon.
  final String? weaponCatalogId;
  final String weaponName;

  const AttackRollSubject({this.weaponCatalogId, required this.weaponName});
}

// The damage roll of a weapon.
class DamageRollSubject extends DiceRollSubject {
  final String? weaponCatalogId;
  final String weaponName;

  const DamageRollSubject({this.weaponCatalogId, required this.weaponName});
}

// The spellcasting roll of a spell, by its id in the spell catalog.
class SpellcastingRollSubject extends DiceRollSubject {
  final String spellId;

  const SpellcastingRollSubject(this.spellId);
}

// The damage or healing roll of a spell, by its id in the spell catalog.
class SpellEffectRollSubject extends DiceRollSubject {
  final String spellId;
  final bool isHealing;

  const SpellEffectRollSubject({
    required this.spellId,
    required this.isHealing,
  });
}

// One hour of rest or meditation for Mana.
class RestManaRollSubject extends DiceRollSubject {
  const RestManaRollSubject();
}
