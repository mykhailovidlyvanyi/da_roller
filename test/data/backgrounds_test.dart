//test/data/backgrounds_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/backgrounds.dart';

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
          'High-Caste Dwarf',
          'Low-Caste Dwarf',
          'Dust Dwarf',
          'Wanderer Antivanus',
          'Apostate',
          'Fereldenian Artisan',
          'Avvar',
          'Nevarran Adventurer',
          'Beresaad Qunari',
          'Bourgeois of Free Plains',
          'Converted Seheron',
          'Fugitive Slave Elf',
          'Urban Elf',
          'Valeano Elf',
          'Orlesian Student',
          'Orlesian Exile',
          'Free Man (Woman) Fereldenian (a)',
          'Circle Wizard',
          'Rivaini Merchant',
          'Noble Fereldenian',
          'Noble Orlesian',
          'Orlesian Plebeian',
          'Looter of the Awakened Sea',
          'Wild chasind',
          'Survivor ander',
          'Tal-Vashoth',
          'Tevinter, Altus',
          'Tevinter, Laetan',
          'Tevinter, Soporati',
        }),
      );
    });

    test('all backgrounds have a name, description and race restriction', () {
      for (final background in backgrounds) {
        expect(background.name.trim(), isNotEmpty);
        expect(background.description.trim(), isNotEmpty);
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
        'Constitution (Endurance)',
        'Communication (Bargaining)',
      ]);

      expect(background.backgroundBonusLanguageChooseAll, [
        'Dwarven',
        'Language of Business',
      ]);

      expect(background.backgroundClassChooseOne, ['Warrior', 'Rogue']);
    });

    test('High-Caste Dwarf has the expected benefits', () {
      final background = backgrounds.firstWhere(
        (background) => background.name == 'High-Caste Dwarf',
      );

      expect(background.backgroundBonusAttributeChooseOne, ['Strength +1']);
      expect(background.backgroundBonusFocusChooseOne, [
        'Dexterity (Crafts)',
        'Strength (Intimidation)',
        'Strength (Might)',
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
            ['Warrior', 'Rogue', 'Wizard', 'Mage'],
            contains(characterClass),
            reason: '${background.name}: invalid class $characterClass',
          );
        }
      }
    });
  });
}
