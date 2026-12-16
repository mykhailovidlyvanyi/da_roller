//lib/services/dual_weapon_service.dart

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

// Why a weapon cannot be taken in the off hand.
enum OffHandBlock {
  // No Dual Weapon Style, see [DualWeaponService.canUseOffHand].
  noTalent,

  // The off hand comes second: the main hand has no melee weapon yet.
  noMainWeapon,

  // The weapon is already in the main hand.
  inMainHand,

  // The weapon itself needs both hands.
  twoHanded,

  // The weapon in the main hand needs both hands.
  mainTwoHanded,

  // See [DualWeaponService.requiredStrength].
  notEnoughStrength,
}

// Dual Weapon Style: a second melee weapon in the off hand.
//
// TODO: Add the rest of Dual Weapon Style:
// - Novice: after the Activate action either +1 to melee attack rolls or +1
//   Defence against melee attacks until the end of the encounter.
// - Master: an off-hand attack as a minor action, which adds only half the
//   Strength to its damage.
class DualWeaponService {
  DualWeaponService._();

  static const String dualWeaponStyleId = 'dual_weapon_style';

  /// How much more Strength a weapon needs in the off hand.
  static const int offHandStrengthPenalty = 2;

  /// Whether the character can fight with a second weapon: Dual Weapon Style
  /// of any rank.
  static bool canUseOffHand(Character character) =>
      CharacterTalentService.hasLevel(
        character.talents,
        dualWeaponStyleId,
        TalentLevel.novice,
      );

  /// The Strength [weapon] needs in the off hand, or null when it needs none.
  static int? requiredStrength(Weapon weapon) {
    final minStrength = weapon.minStrength;

    return minStrength == null ? null : minStrength + offHandStrengthPenalty;
  }

  /// Why [weapon] cannot go in the off hand next to the weapon now in the
  /// main hand, or null when it can.
  static OffHandBlock? offHandBlock(Character character, MeleeWeapon weapon) {
    final mainId = character.equipment.equippedMeleeWeaponId;
    final main = character.inventory.meleeWeapons
        .where((item) => item.id == mainId)
        .firstOrNull;

    if (main == null) return OffHandBlock.noMainWeapon;
    if (main.id == weapon.id) return OffHandBlock.inMainHand;
    if (weapon.isTwoHanded) return OffHandBlock.twoHanded;
    if (main.isTwoHanded) return OffHandBlock.mainTwoHanded;

    final strength = requiredStrength(weapon);

    if (strength != null &&
        CharacterEquipmentService.getStrength(character) < strength) {
      return OffHandBlock.notEnoughStrength;
    }

    return null;
  }

  /// [character] with the weapon [weaponId] in the off hand, or with the off
  /// hand free for null. The shield is taken off, as it needs the same hand.
  /// Returns [character] unchanged when the weapon cannot be taken.
  static Character equipOffHandWeapon(Character character, String? weaponId) {
    final equipment = character.equipment;

    if (weaponId == null) {
      return character.copyWith(
        equipment: equipment.copyWith(clearEquippedOffHandWeaponId: true),
      );
    }

    final updated = character.copyWith(
      equipment: equipment.copyWith(
        equippedOffHandWeaponId: weaponId,
        clearEquippedShieldId: true,
      ),
    );

    return updated.equippedOffHandWeapon != null && _isOffHandAllowed(updated)
        ? updated
        : character;
  }

  /// [character] with the weapon [weaponId] in the main hand, or with none
  /// for null. A thrown weapon held there is taken off. When the weapon was in
  /// the off hand, the weapons change hands.
  static Character equipMainWeapon(Character character, String? weaponId) {
    final equipment = character.equipment;
    final changesHands =
        weaponId != null && weaponId == equipment.equippedOffHandWeaponId;

    return freeBlockedOffHand(
      character.copyWith(
        equipment: equipment.copyWith(
          equippedMeleeWeaponId: weaponId,
          clearEquippedMeleeWeaponId: weaponId == null,
          clearEquippedThrownWeaponId: true,
          equippedOffHandWeaponId: changesHands
              ? equipment.equippedMeleeWeaponId
              : null,
        ),
      ),
    );
  }

  /// [character] without the off-hand weapon when it cannot be held there any
  /// more. Called after weapons, attributes or the main hand change.
  static Character freeBlockedOffHand(Character character) {
    if (character.equipment.equippedOffHandWeaponId == null ||
        _isOffHandAllowed(character)) {
      return character;
    }

    return equipOffHandWeapon(character, null);
  }

  static bool _isOffHandAllowed(Character character) {
    final weapon = character.equippedOffHandWeapon;

    return weapon != null &&
        canUseOffHand(character) &&
        offHandBlock(character, weapon) == null;
  }
}
