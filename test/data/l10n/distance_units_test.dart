//test/data/l10n/distance_units_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/l10n/action/action_translations.dart';
import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/data/l10n/equipment/weapon_description_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_description_translations.dart';

// The battle map counts the same numbers as metres in Ukrainian, so the
// Ukrainian rules texts do too.
void main() {
  const tables = {
    'actions': actionTranslations,
    'class powers': classPowerDescriptionTranslations,
    'weapons': weaponDescriptionTranslations,
    'spells': spellTranslations,
    'stunts': stuntTranslations,
    'talents': talentDescriptionTranslations,
  };

  for (final MapEntry(key: name, value: table) in tables.entries) {
    test('Ukrainian texts of $name give distances in metres', () {
      final yards = RegExp('ярд|миль', caseSensitive: false);

      for (final MapEntry(:key, :value) in table['uk']!.entries) {
        expect(value, isNot(matches(yards)), reason: key);
      }
    });
  }
}
