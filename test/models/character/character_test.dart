//test/models/character/character_test.dart

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';

import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/armor_type.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';

void main() {
  group('Character', () {
    test('has correct default values', () {
      final character = Character();

      expect(character.id, isNotEmpty);
      expect(character.status, CharacterStatus.draft);
      expect(character.creationStep, isNull);
      expect(character.info, isA<CharacterInfo>());
      expect(character.attributes, hasLength(8));
    });

    test('has no level while being created', () {
      expect(Character().level, isNull);
    });

    test('copyWith keeps and updates the level', () {
      final character = Character(level: 3);

      expect(character.copyWith().level, 3);
      expect(character.copyWith(level: 4).level, 4);
    });

    test('rejects a level outside 1-20', () {
      expect(() => Character(level: 0), throwsArgumentError);
      expect(() => Character(level: 21), throwsArgumentError);
    });

    test('has no starting money roll by default', () {
      expect(Character().startingMoneyRoll, isNull);
    });

    test('copyWith keeps, updates and clears the starting money roll', () {
      final rolled = Character().copyWith(startingMoneyRoll: 11);

      expect(rolled.startingMoneyRoll, 11);
      expect(rolled.copyWith().startingMoneyRoll, 11);
      expect(
        rolled.copyWith(clearStartingMoneyRoll: true).startingMoneyRoll,
        isNull,
      );
    });

    test('rejects a starting money roll outside 3d6', () {
      expect(() => Character(startingMoneyRoll: 2), throwsArgumentError);
      expect(() => Character(startingMoneyRoll: 19), throwsArgumentError);
    });

    test('copyWith keeps, updates and clears health', () {
      final health = CharacterHealth.starting(
        baseHealth: 25,
        constitution: 2,
        roll: 5,
      );
      final rolled = Character().copyWith(health: health);

      expect(Character().health, isNull);
      expect(rolled.health, health);
      expect(rolled.copyWith().health, health);
      expect(rolled.copyWith(clearHealth: true).health, isNull);
    });

    test('copyWith keeps, updates and clears mana', () {
      final mana = CharacterMana.starting(baseMana: 10, magic: 3, roll: 5);
      final rolled = Character().copyWith(mana: mana);

      expect(Character().mana, isNull);
      expect(rolled.mana, mana);
      expect(rolled.copyWith().mana, mana);
      expect(rolled.copyWith(clearMana: true).mana, isNull);
    });

    test('creates character with custom creation step', () {
      final character = Character(
        creationStep: CharacterCreationStep.attributes,
      );

      expect(character.creationStep, CharacterCreationStep.attributes);
      expect(character.status, CharacterStatus.draft);
    });

    test('copyWith updates creation step', () {
      final character = Character(
        creationStep: CharacterCreationStep.attributes,
      );

      final updatedCharacter = character.copyWith(
        creationStep: CharacterCreationStep.race,
      );

      expect(updatedCharacter.creationStep, CharacterCreationStep.race);
      expect(character.creationStep, CharacterCreationStep.attributes);
    });

    test('copyWith preserves creation step when not provided', () {
      final character = Character(creationStep: CharacterCreationStep.race);

      final updatedCharacter = character.copyWith(
        info: const CharacterInfo(name: 'Test Character'),
      );

      expect(updatedCharacter.creationStep, CharacterCreationStep.race);
      expect(updatedCharacter.info.name, 'Test Character');
    });

    test('copyWith updates status to completed', () {
      final character = Character(
        creationStep: CharacterCreationStep.equipment,
      );

      final completedCharacter = character.copyWith(
        status: CharacterStatus.completed,
        clearCreationStep: true,
      );

      expect(completedCharacter.status, CharacterStatus.completed);
      expect(completedCharacter.creationStep, isNull);

      expect(character.status, CharacterStatus.draft);
      expect(character.creationStep, CharacterCreationStep.equipment);
    });

    test('copyWith preserves status when not provided', () {
      final character = Character(status: CharacterStatus.completed);

      final updatedCharacter = character.copyWith(
        creationStep: CharacterCreationStep.attributes,
      );

      expect(updatedCharacter.status, CharacterStatus.completed);
      expect(updatedCharacter.creationStep, CharacterCreationStep.attributes);
    });

    test('copyWith preserves character ID', () {
      final character = Character();

      final updatedCharacter = character.copyWith(
        creationStep: CharacterCreationStep.race,
      );

      expect(updatedCharacter.id, character.id);
    });

    test('clearCreationStep clears an existing step', () {
      final character = Character(
        creationStep: CharacterCreationStep.characterClass,
      );

      final updatedCharacter = character.copyWith(clearCreationStep: true);

      expect(updatedCharacter.creationStep, isNull);
    });

    test('preserves avatar when character is completed', () {
      final avatarBytes = Uint8List.fromList([1, 2, 3]);

      final character = Character(
        info: CharacterInfo(name: 'Test Character', avatarBytes: avatarBytes),
      );

      final completedCharacter = character.copyWith(
        status: CharacterStatus.completed,
        clearCreationStep: true,
      );

      expect(completedCharacter.status, CharacterStatus.completed);
      expect(completedCharacter.info.avatarBytes, avatarBytes);
      expect(character.info.avatarBytes, avatarBytes);
    });

    group('equippedMeleeWeapon', () {
      final dagger = MeleeWeapon(id: 'dagger', name: 'Dagger');

      test('is the Fist when no melee weapon is equipped', () {
        final character = Character(
          inventory: CharacterInventory(meleeWeapons: [dagger]),
        );

        expect(character.equippedMeleeWeapon, EquipmentCatalog.fist);
      });

      test('the Fist deals 1d3, and 1d6 with Unarmed Style', () {
        expect(Character().equippedMeleeWeapon.damageDieSides, 3);

        for (final level in TalentLevel.values) {
          final character = Character(
            talents: [
              CharacterTalent(
                talentId: 'unarmed_style',
                level: level,
                source: const CharacterTalentSource(
                  type: CharacterTalentSourceType.other,
                  id: 'test',
                ),
              ),
            ],
          );

          expect(character.equippedMeleeWeapon.id, EquipmentCatalog.fistId);
          expect(character.equippedMeleeWeapon.damageDieSides, 6);
        }
      });

      test('is the equipped weapon from the inventory', () {
        final character = Character(
          inventory: CharacterInventory(meleeWeapons: [dagger]),
          equipment: const CharacterEquipment(equippedMeleeWeaponId: 'dagger'),
        );

        expect(character.equippedMeleeWeapon, dagger);
      });

      test('is the Fist when the equipped weapon is no longer owned', () {
        final character = Character(
          equipment: const CharacterEquipment(equippedMeleeWeaponId: 'dagger'),
        );

        expect(character.equippedMeleeWeapon, EquipmentCatalog.fist);
      });

      group('in plate armour', () {
        Armor armor({required bool isPlate}) => Armor(
          id: 'armour',
          name: 'Armour',
          armorRating: 8,
          armorPenalty: -4,
          cost: 0,
          type: isPlate ? ArmorType.plate : ArmorType.mail,
        );

        Character wearing(Armor armour, {String? equippedArmorId}) {
          return Character(
            inventory: CharacterInventory(
              meleeWeapons: [dagger],
              armors: [armour],
            ),
            equipment: CharacterEquipment(equippedArmorId: equippedArmorId),
          );
        }

        test('is the Gauntlet when no melee weapon is equipped', () {
          final character = wearing(
            armor(isPlate: true),
            equippedArmorId: 'armour',
          );

          expect(character.equippedMeleeWeapon, EquipmentCatalog.plateGauntlet);
        });

        test('is still the equipped weapon from the inventory', () {
          final character = Character(
            inventory: CharacterInventory(
              meleeWeapons: [dagger],
              armors: [armor(isPlate: true)],
            ),
            equipment: const CharacterEquipment(
              equippedArmorId: 'armour',
              equippedMeleeWeaponId: 'dagger',
            ),
          );

          expect(character.equippedMeleeWeapon, dagger);
        });

        test('is the Fist when the plate armour is not worn', () {
          final character = wearing(armor(isPlate: true));

          expect(character.equippedMeleeWeapon, EquipmentCatalog.fist);
        });

        test('is the Fist when the worn armour is not plate', () {
          final character = wearing(
            armor(isPlate: false),
            equippedArmorId: 'armour',
          );

          expect(character.equippedMeleeWeapon, EquipmentCatalog.fist);
        });
      });
    });

    group('Arcane Lance', () {
      final staff = MeleeWeapon(id: 'staff', name: 'Staff', isMageWeapon: true);
      final sword = MeleeWeapon(id: 'sword', name: 'Sword');
      final bow = RangedWeapon(
        id: 'bow',
        name: 'Bow',
        shortRange: 10,
        longRange: 20,
        reload: ReloadAction.minorAction,
        weaponGroup: WeaponGroup.bows,
      );
      final knife = RangedWeapon(
        id: 'knife',
        name: 'Knife',
        shortRange: 6,
        longRange: 12,
        reload: ReloadAction.minorAction,
      );

      Character character({
        String classId = 'mage',
        String? equippedMeleeWeaponId = 'staff',
        String? equippedThrownWeaponId,
        String? equippedRangedWeaponId,
        bool isBowInHands = false,
      }) {
        return Character(
          info: CharacterInfo(characterClassId: classId),
          inventory: CharacterInventory(
            meleeWeapons: [staff, sword],
            rangedWeapons: [bow, knife],
          ),
          equipment: CharacterEquipment(
            equippedMeleeWeaponId: equippedMeleeWeaponId,
            equippedThrownWeaponId: equippedThrownWeaponId,
            equippedRangedWeaponId: equippedRangedWeaponId,
            isBowInHands: isBowInHands,
          ),
        );
      }

      test('a Mage holding a Staff has it', () {
        expect(character().hasArcaneLance, isTrue);
      });

      test('a Mage holding a weapon that is not a Mage Weapon does not '
          'have it', () {
        expect(
          character(equippedMeleeWeaponId: 'sword').hasArcaneLance,
          isFalse,
        );
      });

      test('a Mage without a Staff in hand does not have it', () {
        expect(character(equippedMeleeWeaponId: null).hasArcaneLance, isFalse);
      });

      test('other classes holding a Staff do not have it', () {
        expect(character(classId: 'warrior').hasArcaneLance, isFalse);
      });

      test('is the ranged weapon while the bow is put away', () {
        for (final hero in [
          character(),
          character(equippedRangedWeaponId: 'bow'),
        ]) {
          expect(hero.rangedWeaponInHands, EquipmentCatalog.arcaneLance);
        }
      });

      test('a drawn bow takes its place', () {
        final hero = character(
          equippedRangedWeaponId: 'bow',
          isBowInHands: true,
        );

        expect(hero.mainHandRangedWeapon, EquipmentCatalog.arcaneLance);
        expect(hero.rangedWeaponInHands, bow);
      });

      test('a thrown weapon in the main hand is the ranged weapon until the '
          'bow is drawn', () {
        Character hero({required bool isBowInHands}) => character(
          equippedMeleeWeaponId: null,
          equippedThrownWeaponId: 'knife',
          equippedRangedWeaponId: 'bow',
          isBowInHands: isBowInHands,
        );

        expect(hero(isBowInHands: false).rangedWeaponInHands, knife);
        expect(hero(isBowInHands: true).rangedWeaponInHands, bow);
      });

      test('without it no ranged weapon is in the hands by default', () {
        expect(
          character(equippedMeleeWeaponId: null).rangedWeaponInHands,
          isNull,
        );
      });
    });

    group('armorStrain', () {
      final armour = Armor(
        id: 'armour',
        name: 'Armour',
        armorRating: 5,
        armorPenalty: -2,
        strain: 3,
        cost: 0,
      );

      test('is the strain of the equipped armour', () {
        final character = Character(
          inventory: CharacterInventory(armors: [armour]),
          equipment: const CharacterEquipment(equippedArmorId: 'armour'),
        );

        expect(character.armorStrain, 3);
      });

      test('is 0 when the armour is not worn', () {
        final character = Character(
          inventory: CharacterInventory(armors: [armour]),
        );

        expect(character.armorStrain, 0);
      });
    });
  });
}
