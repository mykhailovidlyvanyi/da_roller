//lib/models/dice/dice_roll_subject.dart

import 'package:da_roller/models/weapons/weapon.dart';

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

  // The weapon itself, as talents and class powers lower stunt costs or give
  // stunts only with some weapons. Not sent to the table: the history shows
  // only the name.
  final Weapon? weapon;

  const AttackRollSubject({
    this.weaponCatalogId,
    required this.weaponName,
    this.weapon,
  });
}

// The damage roll of a weapon.
class DamageRollSubject extends DiceRollSubject {
  final String? weaponCatalogId;
  final String weaponName;

  // The weapon itself, as some spells add damage only to melee weapons. Not
  // sent to the table, as in AttackRollSubject.
  final Weapon? weapon;

  const DamageRollSubject({
    this.weaponCatalogId,
    required this.weaponName,
    this.weapon,
  });
}

// The spellcasting roll of a spell, by its id in the spell catalog.
class SpellcastingRollSubject extends DiceRollSubject {
  final String spellId;

  // The power step the spell was cast at, so a magic mishap knows its cost
  // and its effect. Not sent to the table: the history shows only the spell.
  final int step;

  // The name of a custom spell, which the catalog does not know.
  final String? spellName;

  const SpellcastingRollSubject(this.spellId, {this.step = 0, this.spellName});
}

// The damage or healing roll of a spell, by its id in the spell catalog.
class SpellEffectRollSubject extends DiceRollSubject {
  final String spellId;
  final bool isHealing;

  // Whether it is for Mana, given or taken, and not for Health.
  final bool isMana;

  // The name of a custom spell, which the catalog does not know.
  final String? spellName;

  const SpellEffectRollSubject({
    required this.spellId,
    required this.isHealing,
    this.isMana = false,
    this.spellName,
  });
}

// The initiative roll at the start of an encounter.
class InitiativeRollSubject extends DiceRollSubject {
  const InitiativeRollSubject();
}

// One hour of rest or meditation for Mana.
class RestManaRollSubject extends DiceRollSubject {
  const RestManaRollSubject();
}

// What a roll made while a magic mishap is handled is for.
enum MagicMishapRollKind {
  // The Willpower (Self-Discipline) test against the target number of the
  // spell, right after the mishap.
  selfDiscipline,

  // 1d6 rounds the mage cannot cast spells, for Backlash.
  backlashRounds,

  // 2d6 minutes the mage is lost in the Fade, for Lost in the Fade and
  // Torment.
  tranceMinutes,

  // The Willpower tests against TN 13 of Torment, against possession.
  tormentFaith,
  tormentSelfDiscipline,

  // The damage or healing of the spell that hit the wrong target.
  wrongTargetDamage,
  wrongTargetHealing,
}

// A roll of a magic mishap of a spell, by its id in the spell catalog. The
// roll history marks it as part of the mishap.
class MagicMishapRollSubject extends DiceRollSubject {
  final String spellId;
  final MagicMishapRollKind kind;

  const MagicMishapRollSubject({required this.spellId, required this.kind});
}
