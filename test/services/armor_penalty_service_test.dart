//test/services/armor_penalty_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/armor_penalty_service.dart';

void main() {
  Armor catalogArmor(String id) =>
      EquipmentCatalog.armors.firstWhere((armor) => armor.catalogId == id);

  List<CharacterTalent> armorTraining(TalentLevel level) => [
    for (final rank in TalentLevel.values.take(level.index + 1))
      CharacterTalent(
        talentId: 'armor_training',
        level: rank,
        source: const CharacterTalentSource(
          type: CharacterTalentSourceType.other,
          id: 'test',
        ),
      ),
  ];

  Character wearing(
    String? armorId, {
    String classId = 'mage',
    List<CharacterTalent> talents = const [],
  }) {
    final armors = [if (armorId != null) catalogArmor(armorId)];

    return Character(
      level: 1,
      info: CharacterInfo(characterClassId: classId),
      inventory: CharacterInventory(armors: armors),
      equipment: CharacterEquipment(equippedArmorId: armors.firstOrNull?.id),
      talents: talents,
    );
  }

  test('without armour there is no rating and no penalty', () {
    final character = wearing(null);

    expect(ArmorPenaltyService.armorRating(character), 0);
    expect(ArmorPenaltyService.speedPenalty(character), 0);
    expect(ArmorPenaltyService.dexterityPenalty(character), 0);
  });

  test('takes the rating and the size of the penalty from the armour', () {
    final character = wearing('heavy_mail_armour');

    expect(ArmorPenaltyService.armorRating(character), 7);
    expect(ArmorPenaltyService.speedPenalty(character), 3);
  });

  test('armour not in the inventory list is not worn', () {
    final character = Character(
      equipment: const CharacterEquipment(equippedArmorId: 'gone'),
    );

    expect(ArmorPenaltyService.armorRating(character), 0);
  });

  group('without Armor Training', () {
    test('the penalty lowers Dexterity too', () {
      expect(
        ArmorPenaltyService.dexterityPenalty(wearing('light_mail_armour')),
        2,
      );
    });
  });

  group('Armor Training', () {
    test('Novice covers leather and mail: only Speed is lowered', () {
      final talents = armorTraining(TalentLevel.novice);

      for (final id in ['heavy_leather_armour', 'heavy_mail_armour']) {
        final character = wearing(id, talents: talents);

        expect(ArmorPenaltyService.dexterityPenalty(character), 0, reason: id);
        expect(ArmorPenaltyService.speedPenalty(character), greaterThan(0));
      }
    });

    test('Novice does not cover plate', () {
      final character = wearing(
        'light_plate_armour',
        talents: armorTraining(TalentLevel.novice),
      );

      expect(ArmorPenaltyService.dexterityPenalty(character), 4);
    });

    test('Expert covers plate', () {
      final character = wearing(
        'heavy_plate_armour',
        talents: armorTraining(TalentLevel.expert),
      );

      expect(ArmorPenaltyService.dexterityPenalty(character), 0);
      expect(ArmorPenaltyService.speedPenalty(character), 5);
    });
  });

  group('against penetrating damage', () {
    test('armour does not protect without Armor Training Master', () {
      for (final level in [null, TalentLevel.novice, TalentLevel.expert]) {
        final character = wearing(
          'light_mail_armour',
          talents: level == null ? const [] : armorTraining(level),
        );

        expect(
          ArmorPenaltyService.penetratingArmorRating(character),
          0,
          reason: '$level',
        );
      }
    });

    test('Master keeps half the rating, rounded down', () {
      final talents = armorTraining(TalentLevel.master);

      expect(
        ArmorPenaltyService.penetratingArmorRating(
          wearing('light_mail_armour', talents: talents),
        ),
        2,
      );
      expect(
        ArmorPenaltyService.penetratingArmorRating(
          wearing('heavy_plate_armour', talents: talents),
        ),
        5,
      );
    });

    test('Master without armour has nothing to keep', () {
      expect(
        ArmorPenaltyService.penetratingArmorRating(
          wearing(null, talents: armorTraining(TalentLevel.master)),
        ),
        0,
      );
    });
  });

  group('Rogue Armor', () {
    test('a rogue wears leather without any penalty', () {
      final character = wearing('heavy_leather_armour', classId: 'rogue');

      expect(ArmorPenaltyService.speedPenalty(character), 0);
      expect(ArmorPenaltyService.dexterityPenalty(character), 0);
      expect(ArmorPenaltyService.armorRating(character), 4);
    });

    test('does not cover mail', () {
      final character = wearing('light_mail_armour', classId: 'rogue');

      expect(ArmorPenaltyService.speedPenalty(character), 2);
      expect(ArmorPenaltyService.dexterityPenalty(character), 2);
    });

    test('other classes get the penalty from leather', () {
      final character = wearing('heavy_leather_armour');

      expect(ArmorPenaltyService.speedPenalty(character), 1);
      expect(ArmorPenaltyService.dexterityPenalty(character), 1);
    });
  });

  test('a positive penalty entered by hand counts the same', () {
    final armor = Armor(
      name: 'Custom',
      armorRating: 5,
      armorPenalty: 2,
      cost: 0,
    );
    final character = Character(
      inventory: CharacterInventory(armors: [armor]),
      equipment: CharacterEquipment(equippedArmorId: armor.id),
    );

    expect(ArmorPenaltyService.speedPenalty(character), 2);
    expect(ArmorPenaltyService.dexterityPenalty(character), 2);
  });
}
