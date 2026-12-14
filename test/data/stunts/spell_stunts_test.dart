//test/data/stunts/spell_stunts_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/stunts/spell_stunts.dart';

void main() {
  const languages = ['en', 'uk'];

  group('Spell stunts', () {
    test('ids are unique and differ from combat stunt ids', () {
      final ids = spellStunts.map((stunt) => stunt.id).toSet();
      final combatIds = combatStunts.map((stunt) => stunt.id).toSet();

      expect(ids.length, spellStunts.length);
      expect(ids.intersection(combatIds), isEmpty);
    });

    test('are sorted by cost', () {
      final costs = spellStunts.map((stunt) => stunt.cost).toList();

      expect(costs, [...costs]..sort());
    });

    test('powerful casting costs 1 to 3 stunt points', () {
      final scalable = spellStunts.where((stunt) => stunt.isScalable);

      expect(scalable.map((stunt) => stunt.id), ['powerful_casting']);
      expect(scalable.single.costLabel, '1-3');
    });

    for (final language in languages) {
      test('every stunt has a $language name and description', () {
        final translations = stuntTranslations[language]!;

        for (final stunt in spellStunts) {
          expect(
            translations[stunt.nameId],
            isNotNull,
            reason: '${stunt.id} has no $language name',
          );
          expect(
            translations[stunt.descriptionId],
            isNotNull,
            reason: '${stunt.id} has no $language description',
          );
        }
      });
    }
  });
}
