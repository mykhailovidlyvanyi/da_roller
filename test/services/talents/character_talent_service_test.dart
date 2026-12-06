//test/services/talents/character_talent_service_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

void main() {
  group('CharacterTalentService', () {
    test('grants Warrior automatic and selected talents', () {
      final talents = CharacterTalentService.syncClassTalents(
        currentTalents: [],
        characterClassId: 'warrior',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'warrior_initial_talents': ['archery_style', 'dual_weapon_style'],
          },
        ),
      );

      expect(talents, hasLength(3));
      expect(
        talents.map((talent) => talent.talentId),
        containsAll(['armor_training', 'archery_style', 'dual_weapon_style']),
      );

      expect(
        talents.every((talent) => talent.level == TalentLevel.novice),
        isTrue,
      );

      expect(
        talents.every(
          (talent) =>
              talent.source.type == CharacterTalentSourceType.classPower,
        ),
        isTrue,
      );
    });

    test('grants selected Rogue talent', () {
      final talents = CharacterTalentService.syncClassTalents(
        currentTalents: [],
        characterClassId: 'rogue',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'rogue_initial_talent': ['scouting'],
          },
        ),
      );

      expect(talents, hasLength(1));
      expect(talents.single.talentId, 'scouting');
      expect(talents.single.level, TalentLevel.novice);
    });

    test('grants selected Mage talent', () {
      final talents = CharacterTalentService.syncClassTalents(
        currentTalents: [],
        characterClassId: 'mage',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'mage_initial_talent': ['knowledge'],
          },
        ),
      );

      expect(talents, hasLength(1));
      expect(talents.single.talentId, 'knowledge');
      expect(talents.single.level, TalentLevel.novice);
    });

    test('preserves talents from other sources', () {
      const backgroundTalent = CharacterTalent(
        talentId: 'scouting',
        level: TalentLevel.expert,
        source: CharacterTalentSource(
          type: CharacterTalentSourceType.background,
          id: 'criminal',
        ),
      );

      final talents = CharacterTalentService.syncClassTalents(
        currentTalents: [backgroundTalent],
        characterClassId: 'rogue',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'rogue_initial_talent': ['scouting'],
          },
        ),
      );

      expect(talents, hasLength(2));
      expect(
        talents.where(
          (talent) =>
              talent.source.type == CharacterTalentSourceType.background,
        ),
        hasLength(1),
      );
      expect(
        talents.where(
          (talent) =>
              talent.source.type == CharacterTalentSourceType.classPower,
        ),
        hasLength(1),
      );
    });

    test('does not duplicate class talents when synchronized repeatedly', () {
      final firstSync = CharacterTalentService.syncClassTalents(
        currentTalents: [],
        characterClassId: 'warrior',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'warrior_initial_talents': ['archery_style', 'dual_weapon_style'],
          },
        ),
      );

      final secondSync = CharacterTalentService.syncClassTalents(
        currentTalents: firstSync,
        characterClassId: 'warrior',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'warrior_initial_talents': ['archery_style', 'dual_weapon_style'],
          },
        ),
      );

      expect(secondSync, hasLength(3));
    });

    test('removes old class talents when class changes', () {
      final warriorTalents = CharacterTalentService.syncClassTalents(
        currentTalents: [],
        characterClassId: 'warrior',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'warrior_initial_talents': ['archery_style', 'dual_weapon_style'],
          },
        ),
      );

      final mageTalents = CharacterTalentService.syncClassTalents(
        currentTalents: warriorTalents,
        characterClassId: 'mage',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'mage_initial_talent': ['knowledge'],
          },
        ),
      );

      expect(mageTalents, hasLength(1));
      expect(mageTalents.single.talentId, 'knowledge');
    });

    test('removes class talents when no class is selected', () {
      final talents = CharacterTalentService.syncClassTalents(
        currentTalents: [
          CharacterTalent(
            talentId: 'armor_training',
            level: TalentLevel.novice,
            source: const CharacterTalentSource(
              type: CharacterTalentSourceType.classPower,
              id: 'armor_training',
            ),
          ),
        ],
        characterClassId: null,
        classSelection: CharacterClassSelection(),
      );

      expect(talents, isEmpty);
    });
  });
}
