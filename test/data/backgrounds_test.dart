//test/data/backgrounds_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/background/background_descriptions.dart';
import 'package:da_roller/data/background/background_names.dart';
import 'package:da_roller/data/background/backgrounds.dart';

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
          backgroundNames[background.id]?.trim(),
          isNotNull,
          reason: '${background.id}: missing name',
        );
        expect(
          backgroundNames[background.id]!.trim(),
          isNotEmpty,
          reason: '${background.id}: empty name',
        );
        expect(
          backgroundDescriptions[background.id]?.trim(),
          isNotNull,
          reason: '${background.id}: missing description',
        );
        expect(
          backgroundDescriptions[background.id]!.trim(),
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

      expect(background.backgroundBonusAttributeChooseOne, ['Constitution +1']);

      expect(background.backgroundBonusFocusChooseOne, [
        'constitution_stamina',
        'communication_bargaining',
      ]);

      expect(
        background.backgroundBonusLanguageChooseAll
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

      expect(background.backgroundBonusAttributeChooseOne, ['Strength +1']);
      expect(background.backgroundBonusFocusChooseOne, [
        'dexterity_crafting',
        'strength_intimidation',
        'strength_might',
      ]);
      expect(
        background.backgroundBonusLanguageChooseAll
            .map((language) => language.languageId)
            .toList(),
        ['dwarven', 'trade_tongue'],
      );
      expect(background.backgroundClassChooseOne, ['warrior', 'rogue']);
      expect(background.backgroundBonusCasteChooseOne, [
        'Artisan',
        'Craftsman',
        'Warrior',
      ]);
      expect(background.backgroundBonusResistance, hasLength(1));
    });

    test('Beresaad Qunari is restricted to male Qunari', () {
      final background = backgrounds.firstWhere(
        (background) => background.id == 'beresaad_qunari',
      );

      expect(background.availableRaces, ['qunari']);
      expect(background.availableGenders, ['Male']);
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
}
