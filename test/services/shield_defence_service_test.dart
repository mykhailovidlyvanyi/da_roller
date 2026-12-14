//test/services/shield_defence_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/shield_defence_service.dart';

void main() {
  Shield catalogShield(String id) =>
      EquipmentCatalog.shields.firstWhere((shield) => shield.catalogId == id);

  List<CharacterTalent> style(TalentLevel level) => [
    for (final rank in TalentLevel.values.take(level.index + 1))
      CharacterTalent(
        talentId: 'weapon_and_shield_style',
        level: rank,
        source: const CharacterTalentSource(
          type: CharacterTalentSourceType.other,
          id: 'test',
        ),
      ),
  ];

  int bonus(String shieldId, {List<CharacterTalent> talents = const []}) =>
      ShieldDefenceService.bonus(
        shield: catalogShield(shieldId),
        talents: talents,
      );

  test('is 0 without a shield', () {
    expect(
      ShieldDefenceService.bonus(
        shield: null,
        talents: style(TalentLevel.master),
      ),
      0,
    );
  });

  group('without Weapon and Shield Style', () {
    test('a light shield gives its +1', () {
      expect(bonus('light_shield'), 1);
    });

    test('medium and heavy shields give only +1', () {
      expect(bonus('medium_shield'), 1);
      expect(bonus('heavy_shield'), 1);
    });
  });

  group('with Weapon and Shield Style', () {
    test('Novice gives the full bonus of the shield', () {
      final talents = style(TalentLevel.novice);

      expect(bonus('light_shield', talents: talents), 1);
      expect(bonus('medium_shield', talents: talents), 2);
      expect(bonus('heavy_shield', talents: talents), 3);
    });

    test('Expert gives the full bonus of the shield', () {
      expect(bonus('heavy_shield', talents: style(TalentLevel.expert)), 3);
    });

    test('Master adds +1 to the bonus of the shield', () {
      final talents = style(TalentLevel.master);

      expect(bonus('light_shield', talents: talents), 2);
      expect(bonus('medium_shield', talents: talents), 3);
      expect(bonus('heavy_shield', talents: talents), 4);
    });
  });
}
