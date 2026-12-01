//test/data/backgrounds_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/backgrounds.dart';
import 'package:da_roller/data/background_descriptions.dart';

void main() {
  group('Backgrounds', () {
    test('contains all 30 backgrounds', () {
      expect(backgrounds, hasLength(30));
    });

    test('contains all expected background names', () {
      expect(
        backgrounds.map((background) => background.name).toSet(),
        equals({
          'Surface Dwarf',
          'High-Born Dwarf',
          'Low-Born Dwarf',
          'Duster',
          'Antivan Wanderer',
          'Apostate',
          'Fereldan Artisan',
          'Avvar',
          'Nevarran Adventurer',
          'Beresaad Qunari',
          'Free Marcher Burgher',
          'Seheron Convert',
          'Escaped Tevinter Slave',
          'City Elf',
          'Dalish Elf',
          'Orlesian Scholar',
          'Orlesian Exile',
          'Fereldan Freeman (Freewoman)',
          'Circle Mage',
          'Rivaini Merchant',
          'Fereldan Noble',
          'Orlesian Noble',
          'Orlesian Commoner',
          'Awakening Sea Reaver',
          'Chasind Wildling',
          'Ander Survivor',
          'Tal-Vashoth',
          'Tevinter Altus',
          'Tevinter Laetan',
          'Tevinter Soporati',
        }),
      );
    });

    test('all backgrounds have a name, description and race restriction', () {
      for (final background in backgrounds) {
        expect(background.name.trim(), isNotEmpty);
        expect(backgroundDescriptions[background.name]!.trim(), isNotEmpty);
        expect(background.availableRaces, isNotEmpty);
      }
    });

    test('all backgrounds are available only for their assigned races', () {
      for (final background in backgrounds) {
        expect(
          background.isAvailableForRace('Dwarf'),
          background.availableRaces.contains('Dwarf'),
          reason: '${background.name}: incorrect Dwarf availability',
        );

        expect(
          background.isAvailableForRace('Human'),
          background.availableRaces.contains('Human'),
          reason: '${background.name}: incorrect Human availability',
        );

        expect(
          background.isAvailableForRace('Elf'),
          background.availableRaces.contains('Elf'),
          reason: '${background.name}: incorrect Elf availability',
        );

        expect(
          background.isAvailableForRace('Qunari'),
          background.availableRaces.contains('Qunari'),
          reason: '${background.name}: incorrect Qunari availability',
        );
      }
    });

    test('Surface Dwarf has the expected benefits', () {
      final background = backgrounds.firstWhere(
        (background) => background.name == 'Surface Dwarf',
      );

      expect(background.backgroundBonusAttributeChooseOne, ['Constitution +1']);

      expect(background.backgroundBonusFocusChooseOne, [
        'constitution_stamina',
        'communication_bargaining',
      ]);

      expect(background.backgroundBonusLanguageChooseAll, [
        'Dwarven',
        'Language of Business',
      ]);

      expect(background.backgroundClassChooseOne, ['Warrior', 'Rogue']);
    });

    test('High-Born Dwarf has the expected benefits', () {
      final background = backgrounds.firstWhere(
        (background) => background.name == 'High-Born Dwarf',
      );

      expect(background.backgroundBonusAttributeChooseOne, ['Strength +1']);
      expect(background.backgroundBonusFocusChooseOne, [
        'dexterity_crafting',
        'strength_intimidation',
        'strength_might',
      ]);
      expect(background.backgroundBonusLanguageChooseAll, [
        'Dwarven',
        'Language of Business',
      ]);
      expect(background.backgroundClassChooseOne, ['Warrior', 'Rogue']);
      expect(background.backgroundBonusCasteChooseOne, [
        'Artisan',
        'Craftsman',
        'Warrior',
      ]);
      expect(background.backgroundBonusResistance, hasLength(1));
    });

    test('Beresaad Qunari is restricted to male Qunari', () {
      final background = backgrounds.firstWhere(
        (background) => background.name == 'Beresaad Qunari',
      );

      expect(background.availableRaces, ['Qunari']);
      expect(background.availableGenders, ['Male']);
      expect(background.backgroundBonusResistance, hasLength(1));
    });

    test('Tal-Vashoth has the expected restrictions and resistance', () {
      final background = backgrounds.firstWhere(
        (background) => background.name == 'Tal-Vashoth',
      );

      expect(background.availableRaces, ['Qunari']);
      expect(background.backgroundBonusResistance, hasLength(1));
    });

    test('all backgrounds have valid class options when defined', () {
      for (final background in backgrounds) {
        for (final characterClass in background.backgroundClassChooseOne) {
          expect(
            ['Warrior', 'Rogue', 'Mage'],
            contains(characterClass),
            reason: '${background.name}: invalid class $characterClass',
          );
        }
      }
    });
  });
}
