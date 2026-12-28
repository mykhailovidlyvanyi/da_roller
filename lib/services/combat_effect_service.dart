//lib/services/combat_effect_service.dart

import 'dart:math';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

// What one effect changes now. All zero for an effect the app only reminds
// of, and for a style whose weapons are no longer in hand.
typedef EffectModifiers = ({
  int defence,

  // Defence against melee attacks only.
  int meleeDefence,
  int attack,

  // Added to every test, attack and spellcasting rolls included.
  int tests,
});

// An effect of the character with what it changes now.
typedef ActiveEffect = ({
  CombatEffect effect,
  EffectModifiers modifiers,

  // False while a fighting style has the wrong weapons in hand.
  bool isWorking,
});

// The effects of actions that last, such as the +2 Defence of Defend.
class CombatEffectService {
  CombatEffectService._();

  static const int defendBonus = 2;

  // Of Defensive Stance and Mana Shield.
  static const int stuntDefenceBonus = 2;
  static const int stayAwareBonus = 1;

  static List<ActiveEffect> activeEffects(Character character) {
    return [
      for (final effect in character.combat.effects)
        (
          effect: effect,
          modifiers: _modifiers(
            character,
            effect,
            // What Aim gives depends on the weapon.
            weapon:
                effect.kind == CombatEffectKind.aim && character.isBowInHands
                ? character.equippedBow
                : null,
          ),
          isWorking: _hasWeaponsFor(character, effect.kind),
        ),
    ];
  }

  // [roll] with the bonuses and penalties of the effects. Damage and the
  // rolls of rest stay as they are.
  static DiceRoll applyTo(
    DiceRoll roll, {
    required Character character,
    required String Function(CombatEffect effect) nameOf,
  }) =>
      roll.withEffects(rollEffects(roll, character: character, nameOf: nameOf));

  // What every effect adds to [roll], without those that add nothing.
  static List<RollEffect> rollEffects(
    DiceRoll roll, {
    required Character character,
    required String Function(CombatEffect effect) nameOf,
  }) {
    final isAttack = roll.type == DiceRollType.attack;
    if (!isTest(roll)) return const [];

    final subject = roll.subject;
    final weapon = subject is AttackRollSubject ? subject.weapon : null;
    final effects = <RollEffect>[];

    for (final effect in character.combat.effects) {
      if (effect.kind == CombatEffectKind.stayAware) continue;

      final modifiers = _modifiers(character, effect, weapon: weapon);
      final bonus = modifiers.tests + (isAttack ? modifiers.attack : 0);

      if (bonus != 0) {
        effects.add((
          name: nameOf(effect),
          bonus: bonus,
          extraDice: 0,
          isPenetrating: false,
        ));
      }
    }

    // Stay Aware does not stack with other bonuses, only with a focus.
    final hasBonus =
        (roll.bonusModifier ?? 0) > 0 ||
        effects
            .followedBy(
              ActiveSpellService.rollEffects(
                roll,
                character: character,
                nameOf: (spell) => spell.id,
              ),
            )
            .any((effect) => effect.bonus > 0);

    for (final effect in character.combat.effects) {
      if (effect.kind != CombatEffectKind.stayAware || hasBonus) continue;
      effects.add((
        name: nameOf(effect),
        bonus: stayAwareBonus,
        extraDice: 0,
        isPenetrating: false,
      ));
    }

    return effects;
  }

  // Attacks and spellcasting are tests too. Any of them uses up Stay Aware.
  static bool isTest(DiceRoll roll) =>
      isAction(roll) || roll.type == DiceRollType.attribute;

  // Whether the roll is an action of its own, which uses up Aim. A test may
  // be an answer to someone else's action.
  static bool isAction(DiceRoll roll) =>
      roll.type == DiceRollType.attack ||
      roll.type == DiceRollType.spellcasting;

  // [weapon] is the one attacked with, or null to tell what the effect gives
  // with the weapons in hand.
  static EffectModifiers _modifiers(
    Character character,
    CombatEffect effect, {
    Weapon? weapon,
  }) {
    EffectModifiers give({
      int defence = 0,
      int meleeDefence = 0,
      int attack = 0,
      int tests = 0,
    }) => (
      defence: defence,
      meleeDefence: meleeDefence,
      attack: attack,
      tests: tests,
    );

    if (!_hasWeaponsFor(character, effect.kind)) return give();

    return switch (effect.kind) {
      CombatEffectKind.aim => give(attack: _aimBonus(character, weapon)),
      CombatEffectKind.guardUp => give(
        defence: effect.amount,
        tests: -effect.amount,
      ),
      CombatEffectKind.defend => give(defence: defendBonus),
      CombatEffectKind.defensiveStance ||
      CombatEffectKind.manaShield => give(defence: stuntDefenceBonus),
      CombatEffectKind.stayAware => give(tests: stayAwareBonus),
      CombatEffectKind.allOutAttack => give(defence: -1),
      CombatEffectKind.singleWeapon => give(
        defence: _singleWeaponDefence(character),
      ),
      CombatEffectKind.dualWeaponAttack => give(
        attack: weapon == null || weapon is MeleeWeapon ? 1 : 0,
      ),
      CombatEffectKind.dualWeaponDefence => give(meleeDefence: 1),
      CombatEffectKind.standFirm ||
      CombatEffectKind.pressTheAttack ||
      CombatEffectKind.prepare ||
      CombatEffectKind.polearm ||
      CombatEffectKind.heroicGesture => give(),
    };
  }

  // +2 with a bow or a crossbow for Archery Style (Novice), otherwise +1.
  static int _aimBonus(Character character, Weapon? weapon) {
    final isArcher = CharacterTalentService.hasLevel(
      character.talents,
      'archery_style',
      TalentLevel.novice,
    );

    return isArcher && weapon?.weaponGroup == WeaponGroup.bows ? 2 : 1;
  }

  // +1 for a Novice, +2 for an Expert, and +3 for a Master who is also an
  // Evasive rogue.
  static int _singleWeaponDefence(Character character) {
    final level = CharacterTalentService.highestLevel(
      character.talents,
      'single_weapon_style',
    );
    final isEvasive = ClassLevelPowerService.sheetPowers(character)
        .any((power) => power.id == 'rogue_evasive');

    if (level == TalentLevel.master && isEvasive) return 3;

    return min(level?.index ?? -1, 1) + 1;
  }

  static bool _hasWeaponsFor(Character character, CombatEffectKind kind) =>
      switch (kind) {
        CombatEffectKind.singleWeapon => fitsSingleWeapon(character),
        CombatEffectKind.dualWeaponAttack ||
        CombatEffectKind.dualWeaponDefence => fitsDualWeapon(character),
        CombatEffectKind.polearm => fitsPolearm(character),
        _ => true,
      };

  // A one-handed melee weapon and nothing in the other hand.
  static bool fitsSingleWeapon(Character character) {
    final weapon = character.equippedMeleeWeapon;

    return !character.isBowInHands &&
        weapon.id != character.unarmedWeapon.id &&
        !weapon.isTwoHanded &&
        character.equippedOffHandWeapon == null &&
        character.equippedShield == null;
  }

  static bool fitsDualWeapon(Character character) =>
      !character.isBowInHands && character.equippedOffHandWeapon != null;

  // A weapon of the polearms group or a pike.
  static bool fitsPolearm(Character character) {
    final weapon = character.equippedMeleeWeapon;

    return !character.isBowInHands &&
        (weapon.weaponGroup == WeaponGroup.polearms ||
            (weapon.weaponGroup == WeaponGroup.spears && weapon.isTwoHanded));
  }
}
