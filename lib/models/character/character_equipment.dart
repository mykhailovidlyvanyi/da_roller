//lib/models/character/character_equipment.dart

class CharacterEquipment {
  final String? equippedMeleeWeaponId;
  final String? equippedRangedWeaponId;
  final String? equippedAmmunitionId;
  final String? equippedArmorId;
  final String? equippedShieldId;

  const CharacterEquipment({
    this.equippedMeleeWeaponId,
    this.equippedRangedWeaponId,
    this.equippedAmmunitionId,
    this.equippedArmorId,
    this.equippedShieldId,
  });

  CharacterEquipment copyWith({
    String? equippedMeleeWeaponId,
    String? equippedRangedWeaponId,
    String? equippedAmmunitionId,
    String? equippedArmorId,
    String? equippedShieldId,
    bool clearEquippedMeleeWeaponId = false,
    bool clearEquippedRangedWeaponId = false,
    bool clearEquippedAmmunitionId = false,
    bool clearEquippedArmorId = false,
    bool clearEquippedShieldId = false,
  }) {
    return CharacterEquipment(
      equippedMeleeWeaponId: clearEquippedMeleeWeaponId
          ? null
          : equippedMeleeWeaponId ?? this.equippedMeleeWeaponId,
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
    );
  }
}
