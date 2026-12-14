// test/services/character_background_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/genders.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/models/character/home_county.dart';
import 'package:da_roller/services/character_background_service.dart';

CharacterAttribute _attribute(Character character, String name) {
  return character.attributes.firstWhere((attribute) => attribute.name == name);
}

Character _human({String backgroundId = '', String classId = ''}) {
  return Character(
    info: CharacterInfo(
      race: 'human',
      gender: 'male',
      backgroundId: backgroundId,
      characterClassId: classId,
    ),
  );
}

// Human Fereldan Freeman: Constitution +1, Ferelden, trade tongue,
// warrior or rogue.
Character _freeman({String classId = ''}) {
  return CharacterBackgroundService.selectBackground(
    _human(classId: classId),
    'fereldan_freeman',
  )!;
}

CharacterRollBackgroundBonus _strengthBonus() {
  return CharacterRollBackgroundBonus.attribute(
    attribute: 'Strength',
    bonus: 1,
    diceResults: [1, 2],
  );
}

CharacterRollBackgroundBonus _bowsBonus() {
  return CharacterRollBackgroundBonus.weaponProficiency(
    weaponGroup: WeaponGroup.bows,
    diceResults: [3, 4],
  );
}

void main() {
  group('CharacterBackgroundService', () {
    group('findAvailable', () {
      test('returns a background available for race and gender', () {
        final background = CharacterBackgroundService.findAvailable(
          'fereldan_freeman',
          race: 'human',
          gender: 'female',
        );

        expect(background?.id, 'fereldan_freeman');
      });

      test('returns null for an unavailable race or unknown id', () {
        expect(
          CharacterBackgroundService.findAvailable(
            'fereldan_freeman',
            race: 'elf',
            gender: 'female',
          ),
          isNull,
        );
        expect(
          CharacterBackgroundService.findAvailable(
            'unknown',
            race: 'human',
            gender: 'female',
          ),
          isNull,
        );
      });
    });

    group('Beresaad Qunari', () {
      for (final gender in [femaleGenderId, nonBinaryGenderId]) {
        test('is unavailable for $gender', () {
          expect(
            CharacterBackgroundService.findAvailable(
              'beresaad_qunari',
              race: 'qunari',
              gender: gender,
            ),
            isNull,
          );
        });
      }

      test('is removed when gender changes to non-binary', () {
        final beresaad = CharacterBackgroundService.selectBackground(
          Character(
            info: const CharacterInfo(race: 'qunari', gender: maleGenderId),
          ),
          'beresaad_qunari',
        )!;

        final character = CharacterBackgroundService.changeRaceOrGender(
          beresaad,
          gender: nonBinaryGenderId,
        );

        expect(beresaad.info.backgroundId, 'beresaad_qunari');
        expect(character.info.gender, nonBinaryGenderId);
        expect(character.info.backgroundId, isEmpty);
      });
    });

    group('parseAttributeBonus', () {
      test('parses attribute name and bonus', () {
        final parsed = CharacterBackgroundService.parseAttributeBonus(
          'Constitution +1',
        );

        expect(parsed?.attributeName, 'CONSTITUTION');
        expect(parsed?.bonus, 1);
      });

      test('rejects malformed or zero bonuses', () {
        expect(
          CharacterBackgroundService.parseAttributeBonus('Strong'),
          isNull,
        );
        expect(
          CharacterBackgroundService.parseAttributeBonus('Strength +0'),
          isNull,
        );
      });
    });

    group('selectBackground', () {
      test('applies automatic benefits of the background', () {
        final character = _freeman();

        expect(character.info.backgroundId, 'fereldan_freeman');
        expect(character.info.homeCounty, HomeCounty.ferelden);
        expect(character.info.backgroundBonusAttribute, 'Constitution +1');
        expect(character.info.backgroundBonusLanguages, ['trade_tongue']);
        expect(
          _attribute(character, 'CONSTITUTION').bonuses,
          containsPair(CharacterBackgroundService.attributeBonusKey, 1),
        );
      });

      test('returns null for the same or an unavailable background', () {
        final character = _freeman();

        expect(
          CharacterBackgroundService.selectBackground(
            character,
            'fereldan_freeman',
          ),
          isNull,
        );
        expect(
          CharacterBackgroundService.selectBackground(character, 'city_elf'),
          isNull,
        );
      });

      test('keeps an allowed class and clears a forbidden one', () {
        expect(_freeman(classId: 'warrior').info.characterClassId, 'warrior');
        expect(_freeman(classId: 'mage').info.characterClassId, isEmpty);
      });

      test('removes roll bonuses and benefits of the previous background', () {
        final withRoll = CharacterBackgroundService.addRollBonus(
          _freeman(),
          _strengthBonus(),
        );

        final character = CharacterBackgroundService.selectBackground(
          withRoll,
          'antivan_wanderer',
        )!;

        expect(character.rollBackgroundBonuses, isEmpty);
        expect(_attribute(character, 'STRENGTH').bonuses, isEmpty);
        expect(_attribute(character, 'CONSTITUTION').bonuses, isEmpty);
        expect(
          _attribute(character, 'COMMUNICATION').bonuses,
          containsPair(CharacterBackgroundService.attributeBonusKey, 1),
        );
      });
    });

    group('selectFocus', () {
      test('assigns the focus to its attribute with a background source', () {
        final character = CharacterBackgroundService.selectFocus(
          _freeman(),
          'willpower_courage',
        )!;

        final focuses = _attribute(character, 'WILLPOWER').focuses;

        expect(character.info.backgroundBonusFocus, 'willpower_courage');
        expect(focuses, hasLength(1));
        expect(focuses.single.source.type, CharacterFocusSourceType.background);
        expect(focuses.single.source.id, 'fereldan_freeman');
      });

      test('replaces the previous background focus', () {
        final first = CharacterBackgroundService.selectFocus(
          _freeman(),
          'willpower_courage',
        )!;

        final second = CharacterBackgroundService.selectFocus(
          first,
          'constitution_stamina',
        )!;

        expect(_attribute(second, 'WILLPOWER').focuses, isEmpty);
        expect(_attribute(second, 'CONSTITUTION').focuses, hasLength(1));
      });

      test('rejects a focus the background does not offer', () {
        expect(
          CharacterBackgroundService.selectFocus(
            _freeman(),
            'cunning_natural_lore',
          ),
          isNull,
        );
      });

      test('returns null without a background', () {
        expect(
          CharacterBackgroundService.selectFocus(_human(), 'willpower_courage'),
          isNull,
        );
      });
    });

    group('selectHomeCounty', () {
      test('rejects a home county the background does not offer', () {
        expect(
          CharacterBackgroundService.selectHomeCounty(
            _freeman(),
            HomeCounty.antiva,
          ),
          isNull,
        );
      });

      test('allows clearing the home county', () {
        final character = CharacterBackgroundService.selectHomeCounty(
          _freeman(),
          null,
        )!;

        expect(character.info.homeCounty, isNull);
      });
    });

    group('changeRaceOrGender', () {
      test('removes a background unavailable for the new race', () {
        final withRoll = CharacterBackgroundService.addRollBonus(
          _freeman(classId: 'warrior'),
          _strengthBonus(),
        );

        final character = CharacterBackgroundService.changeRaceOrGender(
          withRoll,
          race: 'elf',
        );

        expect(character.info.race, 'elf');
        expect(character.info.backgroundId, isEmpty);
        expect(character.info.homeCounty, isNull);
        expect(character.info.backgroundBonusLanguages, isEmpty);
        expect(character.rollBackgroundBonuses, isEmpty);
        expect(character.info.characterClassId, 'warrior');
        expect(_attribute(character, 'CONSTITUTION').bonuses, isEmpty);
        expect(_attribute(character, 'STRENGTH').bonuses, isEmpty);
      });

      test('keeps a background available for the new race '
          'but discards roll bonuses', () {
        final apostate = CharacterBackgroundService.selectBackground(
          _human(),
          'apostate',
        )!;

        final withRoll = CharacterBackgroundService.addRollBonus(
          apostate,
          _strengthBonus(),
        );

        final character = CharacterBackgroundService.changeRaceOrGender(
          withRoll,
          race: 'elf',
        );

        expect(character.info.backgroundId, 'apostate');
        expect(character.rollBackgroundBonuses, isEmpty);
        expect(_attribute(character, 'STRENGTH').bonuses, isEmpty);
        expect(
          _attribute(character, 'WILLPOWER').bonuses,
          containsPair(CharacterBackgroundService.attributeBonusKey, 1),
        );
      });

      test('keeps roll bonuses when only gender changes', () {
        final withRoll = CharacterBackgroundService.addRollBonus(
          _freeman(),
          _strengthBonus(),
        );

        final character = CharacterBackgroundService.changeRaceOrGender(
          withRoll,
          gender: 'female',
        );

        expect(character.info.gender, 'female');
        expect(character.rollBackgroundBonuses, hasLength(1));
        expect(
          _attribute(character, 'STRENGTH').bonuses,
          containsPair('background_roll_1', 1),
        );
      });
    });

    group('roll bonuses', () {
      test('adds bonuses with sequential keys', () {
        var character = CharacterBackgroundService.addRollBonus(
          _freeman(),
          _strengthBonus(),
        );
        character = CharacterBackgroundService.addRollBonus(
          character,
          _bowsBonus(),
        );

        expect(character.rollBackgroundBonuses, hasLength(2));
        expect(
          _attribute(character, 'STRENGTH').bonuses,
          containsPair('background_roll_1', 1),
        );
        expect(character.weaponGroups, contains(WeaponGroup.bows));
      });

      test('detects duplicates and the roll limit', () {
        final character = CharacterBackgroundService.addRollBonus(
          _freeman(),
          _strengthBonus(),
        );

        expect(
          CharacterBackgroundService.isDuplicateRollBonus(
            character,
            _strengthBonus(),
          ),
          isTrue,
        );
        expect(CharacterBackgroundService.canAddRollBonus(character), isTrue);

        final full = CharacterBackgroundService.addRollBonus(
          character,
          _bowsBonus(),
        );

        expect(CharacterBackgroundService.canAddRollBonus(full), isFalse);
      });

      test('cannot roll without a background', () {
        expect(CharacterBackgroundService.canAddRollBonus(_human()), isFalse);
      });
    });

    group('removeAllEffects', () {
      test('keeps bonuses from other sources', () {
        final character = CharacterBackgroundService.addRollBonus(
          _freeman(),
          _strengthBonus(),
        );

        final attributes = character.attributes.map((attribute) {
          if (attribute.name != 'STRENGTH') return attribute;

          return attribute.copyWith(
            bonuses: {...attribute.bonuses, 'talent': 2},
          );
        }).toList();

        final cleared = CharacterBackgroundService.removeAllEffects(attributes);

        expect(cleared.firstWhere((a) => a.name == 'STRENGTH').bonuses, {
          'talent': 2,
        });
        expect(
          cleared.firstWhere((a) => a.name == 'CONSTITUTION').bonuses,
          isEmpty,
        );
      });
    });

    group('selectCaste', () {
      Character dwarf(String backgroundId) {
        return CharacterBackgroundService.selectBackground(
          Character(
            info: CharacterInfo(race: 'dwarf', gender: 'male'),
          ),
          backgroundId,
        )!;
      }

      test('stores a caste the background offers and clears it', () {
        final character = CharacterBackgroundService.selectCaste(
          dwarf('high_born_dwarf'),
          'artisan',
        )!;

        expect(character.info.backgroundCaste, 'artisan');
        expect(
          CharacterBackgroundService.selectCaste(
            character,
            '',
          )!.info.backgroundCaste,
          isEmpty,
        );
      });

      test('rejects a caste the background does not offer', () {
        expect(
          CharacterBackgroundService.selectCaste(
            dwarf('high_born_dwarf'),
            'miner',
          ),
          isNull,
        );
        expect(
          CharacterBackgroundService.selectCaste(_freeman(), 'warrior'),
          isNull,
        );
      });

      test('is cleared when the background changes', () {
        final highBorn = CharacterBackgroundService.selectCaste(
          dwarf('high_born_dwarf'),
          'warrior',
        )!;

        final lowBorn = CharacterBackgroundService.selectBackground(
          highBorn,
          'low_born_dwarf',
        )!;

        expect(lowBorn.info.backgroundCaste, isEmpty);
      });

      test('is required to complete the step', () {
        var character = CharacterBackgroundService.selectFocus(
          dwarf('low_born_dwarf'),
          'constitution_stamina',
        )!;
        character = CharacterBackgroundService.addRollBonus(
          character,
          _strengthBonus(),
        );
        character = CharacterBackgroundService.addRollBonus(
          character,
          _bowsBonus(),
        );

        expect(
          CharacterBackgroundService.isSelectionComplete(character),
          isFalse,
        );

        character = CharacterBackgroundService.selectCaste(character, 'miner')!;

        expect(
          CharacterBackgroundService.isSelectionComplete(character),
          isTrue,
        );
      });
    });

    group('isSelectionComplete', () {
      test('requires a focus and two roll bonuses', () {
        final freeman = _freeman();

        expect(
          CharacterBackgroundService.isSelectionComplete(freeman),
          isFalse,
        );

        var character = CharacterBackgroundService.selectFocus(
          freeman,
          'willpower_courage',
        )!;
        character = CharacterBackgroundService.addRollBonus(
          character,
          _strengthBonus(),
        );

        expect(
          CharacterBackgroundService.isSelectionComplete(character),
          isFalse,
        );

        character = CharacterBackgroundService.addRollBonus(
          character,
          _bowsBonus(),
        );

        expect(
          CharacterBackgroundService.isSelectionComplete(character),
          isTrue,
        );
      });
    });

    group('resetStep', () {
      test('clears the background and its benefits', () {
        final character = CharacterBackgroundService.resetStep(
          CharacterBackgroundService.addRollBonus(_freeman(), _bowsBonus()),
        );

        expect(character.info.backgroundId, isEmpty);
        expect(character.info.homeCounty, isNull);
        expect(character.rollBackgroundBonuses, isEmpty);
        expect(character.weaponGroups, isNot(contains(WeaponGroup.bows)));
        expect(_attribute(character, 'CONSTITUTION').bonuses, isEmpty);
      });
    });
  });

  group('resistances', () {
    test('a dwarf Background resists magic', () {
      final character = Character(
        info: const CharacterInfo(race: 'dwarf', backgroundId: 'duster'),
      );

      final resistances = CharacterBackgroundService.resistances(character);

      expect(resistances.map((resistance) => resistance.id), ['magic_attacks']);
      expect(resistances.single.bonus, 2);
    });

    test('a Qunari Background is weaker against magic', () {
      final character = Character(
        info: const CharacterInfo(
          race: 'qunari',
          backgroundId: 'beresaad_qunari',
        ),
      );

      final resistances = CharacterBackgroundService.resistances(character);

      expect(resistances.single.id, 'magic_effects');
      expect(resistances.single.bonus, -1);
    });

    test('is empty for a Background without resistances', () {
      expect(
        CharacterBackgroundService.resistances(
          _human(backgroundId: 'fereldan_freeman'),
        ),
        isEmpty,
      );
    });
  });
}
