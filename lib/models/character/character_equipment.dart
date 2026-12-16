//lib/models/character/character_equipment.dart

// What the character has at hand, in two sets: the main and the off hand, and
// the bow or crossbow on the back. One set is in the hands at a time, see
// [isBowInHands]; the other one gives nothing until it is drawn.
class CharacterEquipment {
  /// The melee weapon in the main hand. The main hand holds either it or
  /// [equippedThrownWeaponId].
  final String? equippedMeleeWeaponId;

  /// The thrown weapon in the main hand.
  final String? equippedThrownWeaponId;

  /// The second melee weapon of Dual Weapon Style (see DualWeaponService).
  final String? equippedOffHandWeaponId;

  /// The bow or crossbow, with a slot of its own (see RangedWeapon.isThrown).
  final String? equippedRangedWeaponId;
  final String? equippedAmmunitionId;
  final String? equippedArmorId;
  final String? equippedShieldId;

  /// Whether the bow or crossbow is drawn, so the weapons of the main and the
  /// off hand and the shield are put away.
  final bool isBowInHands;

  const CharacterEquipment({
    this.equippedMeleeWeaponId,
    this.equippedThrownWeaponId,
    this.equippedOffHandWeaponId,
    this.equippedRangedWeaponId,
    this.equippedAmmunitionId,
    this.equippedArmorId,
    this.equippedShieldId,
    this.isBowInHands = false,
  });

  CharacterEquipment copyWith({
    String? equippedMeleeWeaponId,
    String? equippedThrownWeaponId,
    String? equippedOffHandWeaponId,
    String? equippedRangedWeaponId,
    String? equippedAmmunitionId,
    String? equippedArmorId,
    String? equippedShieldId,
    bool? isBowInHands,
    bool clearEquippedMeleeWeaponId = false,
    bool clearEquippedThrownWeaponId = false,
    bool clearEquippedOffHandWeaponId = false,
    bool clearEquippedRangedWeaponId = false,
    bool clearEquippedAmmunitionId = false,
    bool clearEquippedArmorId = false,
    bool clearEquippedShieldId = false,
  }) {
    return CharacterEquipment(
      equippedMeleeWeaponId: clearEquippedMeleeWeaponId
          ? null
          : equippedMeleeWeaponId ?? this.equippedMeleeWeaponId,
      equippedThrownWeaponId: clearEquippedThrownWeaponId
          ? null
          : equippedThrownWeaponId ?? this.equippedThrownWeaponId,
      equippedOffHandWeaponId: clearEquippedOffHandWeaponId
          ? null
          : equippedOffHandWeaponId ?? this.equippedOffHandWeaponId,
      equippedRangedWeaponId: clearEquippedRangedWeaponId
          ? null
          : equippedRangedWeaponId ?? this.equippedRangedWeaponId,
      equippedAmmunitionId: clearEquippedAmmunitionId
          ? null
          : equippedAmmunitionId ?? this.equippedAmmunitionId,
      equippedArmorId: clearEquippedArmorId
          ? null
          : equippedArmorId ?? this.equippedArmorId,
      equippedShieldId: clearEquippedShieldId
          ? null
          : equippedShieldId ?? this.equippedShieldId,
      // Without a bow the hands take their own weapons back.
      isBowInHands:
          !clearEquippedRangedWeaponId && (isBowInHands ?? this.isBowInHands),
    );
  }
}
