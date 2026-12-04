// test/services/character_class_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/services/character_class_service.dart';

Character _character({String backgroundId = '', String classId = ''}) {
  return Character(
    info: CharacterInfo(
      race: 'human',
      gender: 'male',
      backgroundId: backgroundId,
      characterClassId: classId,
    ),
  );
}

void main() {
  group('CharacterClassService', () {
    group('availableClasses', () {
      test('returns all classes without a background', () {
        expect(
          CharacterClassService.availableClassesFor(_character()),
          characterClasses,
        );
      });

      test('returns classes allowed by the background', () {
        expect(
          CharacterClassService.availableClassesFor(
            _character(backgroundId: 'fereldan_freeman'),
          ),
          ['warrior', 'rogue'],
        );
      });

      test('ignores a background unavailable for the race', () {
        expect(
          CharacterClassService.availableClasses(
            race: 'human',
            gender: 'male',
            backgroundId: 'city_elf',
          ),
          characterClasses,
        );
      });
    });

    group('isSelectionComplete', () {
      test('is false without a class or with an unknown class', () {
        expect(
          CharacterClassService.isSelectionComplete(_character()),
          isFalse,
        );
        expect(
          CharacterClassService.isSelectionComplete(
            _character(classId: 'bard'),
          ),
          isFalse,
        );
      });

      test('is false while required class selections are missing', () {
        final warrior = CharacterClassService.findById('warrior')!;

        // Warrior has to pick additional weapon groups.
        expect(warrior.additionalWeaponGroupSelection, isNotNull);
        expect(
          CharacterClassService.isSelectionComplete(
            _character(classId: 'warrior'),
          ),
          isFalse,
        );
      });
    });

    group('isStepComplete', () {
      test('is false when the class is not allowed by the background', () {
        expect(
          CharacterClassService.isStepComplete(
            _character(backgroundId: 'fereldan_freeman', classId: 'mage'),
          ),
          isFalse,
        );
      });
    });

    group('weaponProficiencies', () {
      test('includes groups granted by the class', () {
        expect(
          CharacterClassService.weaponProficiencies(
            _character(classId: 'warrior'),
          ),
          contains(WeaponGroup.brawling),
        );
      });

      test('ignores a class not allowed by the background', () {
        expect(
          CharacterClassService.weaponProficiencies(
            _character(backgroundId: 'fereldan_freeman', classId: 'mage'),
          ),
          isEmpty,
        );
      });

      test('includes groups granted by background rolls', () {
        final character = _character().copyWith(
          rollBackgroundBonuses: [
            CharacterRollBackgroundBonus.weaponProficiency(
              weaponGroup: WeaponGroup.bows,
              diceResults: [1, 1],
            ),
          ],
        );

        expect(CharacterClassService.weaponProficiencies(character), [
          WeaponGroup.bows,
        ]);
      });
    });
  });
}
