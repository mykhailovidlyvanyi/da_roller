//test/data/stunts/combat_stunts_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/data/stunts/class_stunts.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/stunts/stunt_tables.dart';
import 'package:da_roller/models/stunts/stunt.dart';

void main() {
  test('custom stunts go before the others of the same cost', () {
    const custom = [
      Stunt(id: 'custom_b', cost: 3, customName: 'B'),
      Stunt(id: 'custom_a', cost: 6, customName: 'A'),
    ];
    final ids = [
      for (final stunt in withOwnStunts(combatStunts, custom)) stunt.id,
    ];

    expect(ids.indexOf('custom_b'), ids.indexOf('lightning_attack') - 1);
    expect(ids.indexOf('custom_b'), ids.indexOf('threaten') + 1);
    expect(ids.last, 'custom_a');
    expect(
      ids.where((id) => !id.startsWith('custom_')),
      combatStunts.map((stunt) => stunt.id),
    );
  });

  const languages = ['en', 'uk'];

  group('Combat stunts', () {
    test('ids are unique', () {
      final ids = combatStunts.map((stunt) => stunt.id).toSet();

      expect(ids.length, combatStunts.length);
    });

    test('are sorted by cost', () {
      final costs = combatStunts.map((stunt) => stunt.cost).toList();

      expect(costs, [...costs]..sort());
    });

    test('skirmish is the only scalable stunt', () {
      final scalable = combatStunts.where((stunt) => stunt.isScalable);

      expect(scalable.map((stunt) => stunt.id), ['skirmish']);
    });

    for (final language in languages) {
      test('every stunt has a $language name and description', () {
        final translations = stuntTranslations[language]!;

        for (final stunt in [...combatStunts, punctureStunt, spellLanceStunt]) {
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

      test('$language stunt texts use a plain dash', () {
        for (final text in stuntTranslations[language]!.values) {
          expect(text, isNot(contains('–')));
          expect(text, isNot(contains('—')));
        }
      });
    }

    test('falls back to English and then to the id', () {
      expect(getStuntText('stunt.mighty_blow.name', 'de'), 'Mighty Blow');
      expect(getStuntText('stunt.unknown.name', 'uk'), 'stunt.unknown.name');
    });
  });

  group('Stunt', () {
    const stunt = Stunt(id: 'dual_strike', cost: 4);

    test('builds translation ids from its id', () {
      expect(stunt.nameId, 'stunt.dual_strike.name');
      expect(stunt.descriptionId, 'stunt.dual_strike.description');
    });

    test('shows its cost, open-ended or capped when scalable', () {
      expect(stunt.costLabel, '4');
      expect(const Stunt(id: 'a', cost: 1, isScalable: true).costLabel, '1+');
      expect(
        const Stunt(id: 'b', cost: 1, isScalable: true, maxCost: 3).costLabel,
        '1-3',
      );
    });

    test('is affordable when the stunt points cover its cost', () {
      expect(stunt.isAffordable(3), isFalse);
      expect(stunt.isAffordable(4), isTrue);
      expect(stunt.isAffordable(6), isTrue);
    });
  });
}
