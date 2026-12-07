//test/data/backgrounds_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/l10n/character_background/background_description_translations.dart';
import 'package:da_roller/data/l10n/character_background/background_name_translations.dart';
import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/models/character/home_county.dart';

void main() {
  group('Backgrounds', () {
    test('contains all 30 backgrounds', () {
      expect(backgrounds, hasLength(30));
    });

    test('contains all expected background IDs', () {
      expect(
        backgrounds.map((background) => background.id).toSet(),
        equals({
          'surface_dwarf',
          'high_born_dwarf',
          'low_born_dwarf',
          'duster',
          'antivan_wanderer',
          'apostate',
          'fereldan_artisan',
          'avvar',
          'nevarran_adventurer',
          'beresaad_qunari',
          'free_marcher_burgher',
          'seheron_convert',
          'escaped_tevinter_slave',
          'city_elf',
          'dalish_elf',
          'orlesian_scholar',
          'orlesian_exile',
          'fereldan_freeman',
          'circle_mage',
          'rivaini_merchant',
          'fereldan_noble',
          'orlesian_noble',
          'orlesian_commoner',
          'awakening_sea_reaver',
          'chasind_wildling',
          'ander_survivor',
          'tal_vashoth',
          'tevinter_altus',
          'tevinter_laetan',
          'tevinter_soporati',
        }),
      );
    });

    test('all backgrounds have a name, description and race restriction', () {
      for (final background in backgrounds) {
        expect(
          backgroundNameTranslations['en']![background.id]?.trim(),
          isNotNull,
          reason: '${background.id}: missing name',
        );
        expect(
          backgroundNameTranslations['en']![background.id]!.trim(),
          isNotEmpty,
          reason: '${background.id}: empty name',
        );
        expect(
          getBackgroundDescription(background.id, 'en').trim(),
          isNotNull,
          reason: '${background.id}: missing description',
        );
        expect(
          getBackgroundDescription(background.id, 'en').trim(),
          isNotEmpty,
          reason: '${background.id}: empty description',
        );
        expect(background.availableRaces, isNotEmpty);
      }
    });

    test('all backgrounds are available only for their assigned races', () {
      for (final background in backgrounds) {
        expect(
          background.isAvailableForRace('dwarf'),
          background.availableRaces.contains('dwarf'),
          reason: '${background.id}: incorrect dwarf availability',
        );

        expect(
          background.isAvailableForRace('human'),
          background.availableRaces.contains('human'),
          reason: '${background.id}: incorrect human availability',
        );

        expect(
          background.isAvailableForRace('elf'),
          background.availableRaces.contains('elf'),
          reason: '${background.id}: incorrect elf availability',
        );

        expect(
          background.isAvailableForRace('qunari'),
          background.availableRaces.contains('qunari'),
          reason: '${background.id}: incorrect qunari availability',
        );
      }
    });

    test('Surface Dwarf has the expected benefits', () {
      final background = backgrounds.firstWhere(
        (background) => background.id == 'surface_dwarf',
      );

      expect(background.backgroundBonusAttribute, ['Constitution +1']);

      expect(background.backgroundBonusFocus, [
        'constitution_stamina',
        'communication_bargaining',
      ]);

      expect(
        background.backgroundBonusLanguage
            .map((language) => language.languageId)
            .toList(),
        ['dwarven', 'trade_tongue'],
      );

      expect(background.backgroundClassChooseOne, ['warrior', 'rogue']);
    });

    test('High-Born Dwarf has the expected benefits', () {
      final background = backgrounds.firstWhere(
        (background) => background.id == 'high_born_dwarf',
      );

      expect(background.backgroundBonusAttribute, ['Strength +1']);
      expect(background.backgroundBonusFocus, [
        'dexterity_crafting',
        'strength_intimidation',
        'strength_might',
      ]);
      expect(
        background.backgroundBonusLanguage
            .map((language) => language.languageId)
            .toList(),
        ['dwarven', 'trade_tongue'],
      );
      expect(background.backgroundClassChooseOne, ['warrior', 'rogue']);
      expect(background.backgroundBonusCasteChooseOne, [
        'artisan',
        'craftsman',
        'warrior',
      ]);
      expect(background.backgroundBonusResistance, hasLength(1));
    });

    test('Beresaad Qunari is restricted to male Qunari', () {
      final background = backgrounds.firstWhere(
        (background) => background.id == 'beresaad_qunari',
      );

      expect(background.availableRaces, ['qunari']);
      expect(background.availableGenders, ['male']);
      expect(background.backgroundBonusResistance, hasLength(1));
    });

    test('Tal-Vashoth has the expected restrictions and resistance', () {
      final background = backgrounds.firstWhere(
        (background) => background.id == 'tal_vashoth',
      );

      expect(background.availableRaces, ['qunari']);
      expect(background.backgroundBonusResistance, hasLength(1));
    });

    test('all backgrounds have valid class options when defined', () {
      for (final background in backgrounds) {
        for (final characterClass in background.backgroundClassChooseOne) {
          expect(
            ['warrior', 'rogue', 'mage'],
            contains(characterClass),
            reason: '${background.id}: invalid class $characterClass',
          );
        }
      }
    });
  });
  group('Home County availability', () {
    test('all backgrounds have the expected Home Counties', () {
      const expectedHomeCounties = <String, List<HomeCounty>>{
        'surface_dwarf': [
          HomeCounty.orzammar,
          HomeCounty.antiva,
          HomeCounty.tevinterImperium,
          HomeCounty.anderfels,
          HomeCounty.rivain,
          HomeCounty.orlesianEmpire,
          HomeCounty.ferelden,
          HomeCounty.nevarra,
          HomeCounty.freeMarchesKirkwall,
          HomeCounty.freeMarchesStarkhaven,
          HomeCounty.freeMarchesTantervale,
          HomeCounty.freeMarchesWycome,
          HomeCounty.freeMarchesOstwick,
          HomeCounty.freeMarchesAnsburg,
          HomeCounty.freeMarchesMarkham,
          HomeCounty.freeMarchesHasmal,
          HomeCounty.freeMarchesHercinia,
          HomeCounty.freeMarchesKaiten,
        ],
        'high_born_dwarf': [HomeCounty.orzammar],
        'low_born_dwarf': [HomeCounty.orzammar],
        'duster': [HomeCounty.orzammar],
        'antivan_wanderer': [HomeCounty.antiva],
        'fereldan_artisan': [HomeCounty.ferelden],
        'avvar': [HomeCounty.ferelden],
        'nevarran_adventurer': [HomeCounty.nevarra],
        'beresaad_qunari': [HomeCounty.parVollen, HomeCounty.seheron],
        'free_marcher_burgher': [
          HomeCounty.freeMarchesKirkwall,
          HomeCounty.freeMarchesStarkhaven,
          HomeCounty.freeMarchesTantervale,
          HomeCounty.freeMarchesWycome,
          HomeCounty.freeMarchesOstwick,
          HomeCounty.freeMarchesAnsburg,
          HomeCounty.freeMarchesMarkham,
          HomeCounty.freeMarchesHasmal,
          HomeCounty.freeMarchesHercinia,
          HomeCounty.freeMarchesKaiten,
        ],
        'seheron_convert': [HomeCounty.seheron],
        'escaped_tevinter_slave': [HomeCounty.tevinterImperium],
        'city_elf': [
          HomeCounty.antiva,
          HomeCounty.tevinterImperium,
          HomeCounty.anderfels,
          HomeCounty.rivain,
          HomeCounty.dales,
          HomeCounty.orlesianEmpire,
          HomeCounty.ferelden,
          HomeCounty.nevarra,
          HomeCounty.freeMarchesKirkwall,
          HomeCounty.freeMarchesStarkhaven,
          HomeCounty.freeMarchesTantervale,
          HomeCounty.freeMarchesWycome,
          HomeCounty.freeMarchesOstwick,
          HomeCounty.freeMarchesAnsburg,
          HomeCounty.freeMarchesMarkham,
          HomeCounty.freeMarchesHasmal,
          HomeCounty.freeMarchesHercinia,
          HomeCounty.freeMarchesKaiten,
        ],
        'dalish_elf': [HomeCounty.dales],
        'orlesian_scholar': [
          HomeCounty.ferelden,
          HomeCounty.orlesianEmpire,
          HomeCounty.nevarra,
          HomeCounty.antiva,
          HomeCounty.rivain,
          HomeCounty.tevinterImperium,
          HomeCounty.anderfels,
          HomeCounty.freeMarchesTantervale,
          HomeCounty.freeMarchesWycome,
          HomeCounty.freeMarchesOstwick,
          HomeCounty.freeMarchesAnsburg,
          HomeCounty.freeMarchesMarkham,
          HomeCounty.freeMarchesHasmal,
          HomeCounty.freeMarchesHercinia,
          HomeCounty.freeMarchesKaiten,
        ],
        'orlesian_exile': [HomeCounty.orlesianEmpire],
        'fereldan_freeman': [HomeCounty.ferelden],
        'rivaini_merchant': [HomeCounty.rivain],
        'fereldan_noble': [HomeCounty.ferelden],
        'orlesian_noble': [HomeCounty.orlesianEmpire],
        'orlesian_commoner': [HomeCounty.orlesianEmpire],
        'awakening_sea_reaver': [
          HomeCounty.antiva,
          HomeCounty.orlesianEmpire,
          HomeCounty.rivain,
        ],
        'chasind_wildling': [HomeCounty.ferelden],
        'ander_survivor': [HomeCounty.anderfels],
        'tal_vashoth': [
          HomeCounty.antiva,
          HomeCounty.tevinterImperium,
          HomeCounty.anderfels,
          HomeCounty.rivain,
          HomeCounty.orlesianEmpire,
          HomeCounty.parVollen,
          HomeCounty.seheron,
          HomeCounty.ferelden,
          HomeCounty.nevarra,
          HomeCounty.freeMarchesKirkwall,
          HomeCounty.freeMarchesStarkhaven,
          HomeCounty.freeMarchesTantervale,
          HomeCounty.freeMarchesWycome,
          HomeCounty.freeMarchesOstwick,
          HomeCounty.freeMarchesAnsburg,
          HomeCounty.freeMarchesMarkham,
          HomeCounty.freeMarchesHasmal,
          HomeCounty.freeMarchesHercinia,
          HomeCounty.freeMarchesKaiten,
        ],
        'tevinter_altus': [HomeCounty.tevinterImperium],
        'tevinter_laetan': [HomeCounty.tevinterImperium],
        'tevinter_soporati': [HomeCounty.tevinterImperium],
      };

      for (final entry in expectedHomeCounties.entries) {
        final background = backgrounds.firstWhere(
          (background) => background.id == entry.key,
        );

        expect(
          background.getAvailableHomeCountiesForRace(
            background.availableRaces.first,
          ),
          unorderedEquals(entry.value),
          reason: '${entry.key}: incorrect Home County availability',
        );
      }
    });

    test('Apostate has race-specific Home County availability', () {
      final background = backgrounds.firstWhere(
        (background) => background.id == 'apostate',
      );

      expect(
        background.getAvailableHomeCountiesForRace('human'),
        isNot(contains(HomeCounty.dales)),
      );
      expect(
        background.getAvailableHomeCountiesForRace('human'),
        isNot(contains(HomeCounty.parVollen)),
      );
      expect(
        background.getAvailableHomeCountiesForRace('elf'),
        contains(HomeCounty.dales),
      );
      expect(
        background.getAvailableHomeCountiesForRace('elf'),
        isNot(contains(HomeCounty.parVollen)),
      );

      for (final race in ['human', 'elf']) {
        final counties = background.getAvailableHomeCountiesForRace(race);

        expect(counties, isNot(contains(HomeCounty.orzammar)));
        expect(counties, isNot(contains(HomeCounty.seheron)));
      }
    });

    test('Circle Mage has race-specific Home County availability', () {
      final background = backgrounds.firstWhere(
        (background) => background.id == 'circle_mage',
      );

      expect(
        background.getAvailableHomeCountiesForRace('human'),
        isNot(contains(HomeCounty.dales)),
      );
      expect(
        background.getAvailableHomeCountiesForRace('elf'),
        contains(HomeCounty.dales),
      );

      for (final race in ['human', 'elf']) {
        final counties = background.getAvailableHomeCountiesForRace(race);

        expect(counties, isNot(contains(HomeCounty.orzammar)));
        expect(counties, isNot(contains(HomeCounty.parVollen)));
        expect(counties, isNot(contains(HomeCounty.seheron)));
      }
    });

    test(
      'all backgrounds have Home County options for their assigned race',
      () {
        for (final background in backgrounds) {
          for (final race in background.availableRaces) {
            expect(
              background.getAvailableHomeCountiesForRace(race),
              isNotEmpty,
              reason: '${background.id}: no Home Counties available for $race',
            );
          }
        }
      },
    );
  });
}
