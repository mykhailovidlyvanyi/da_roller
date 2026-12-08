// test/widgets/dice/results/dice_results_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/widgets/dice/results/dice_results.dart';

void main() {
  Widget createTestWidget({
    int? extraModifier,
    String extraModifierLabel = '',
    int? bonusModifier,
    String bonusModifierLabel = '',
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: DiceResults(
          results: const [1, 2, 3],
          diceCount: 3,
          modifier: 1,
          modifierLabel: 'Attribute',
          extraModifier: extraModifier,
          extraModifierLabel: extraModifierLabel,
          bonusModifier: bonusModifier,
          bonusModifierLabel: bonusModifierLabel,
          selectedSingleDieIndex: null,
        ),
      ),
    );
  }

  group('DiceResults', () {
    testWidgets('shows the extra modifier in its own slot', (tester) async {
      await tester.pumpWidget(
        createTestWidget(extraModifier: 2, extraModifierLabel: 'Focus'),
      );

      expect(find.text('Attribute'), findsOneWidget);
      expect(find.text('Focus'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
    });

    testWidgets('adds both modifiers to the total', (tester) async {
      await tester.pumpWidget(
        createTestWidget(extraModifier: 2, extraModifierLabel: 'Focus'),
      );

      // Dice 1 + 2 + 3, attribute 1, focus 2.
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('keeps the total in place without an extra modifier', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(extraModifier: 2, extraModifierLabel: 'Focus'),
      );
      final withFocus = tester.getTopLeft(find.text('Total'));

      await tester.pumpWidget(createTestWidget());
      final withoutFocus = tester.getTopLeft(find.text('Total'));

      expect(find.text('Focus'), findsNothing);
      expect(withoutFocus, withFocus);
    });

    testWidgets('total has only the modifier without an extra one', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Focus'), findsNothing);
      expect(find.text('7'), findsOneWidget);
    });

    testWidgets('adds the bonus modifier in its own slot to the total', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          extraModifier: 2,
          extraModifierLabel: 'Focus',
          bonusModifier: 3,
          bonusModifierLabel: 'Attack Bonus',
        ),
      );

      // Dice 1 + 2 + 3, attribute 1, focus 2, attack bonus 3.
      expect(find.text('Attack Bonus'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('keeps the total in place without a bonus modifier', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(bonusModifier: 3, bonusModifierLabel: 'Attack Bonus'),
      );
      final withBonus = tester.getTopLeft(find.text('Total'));

      await tester.pumpWidget(createTestWidget());

      expect(tester.getTopLeft(find.text('Total')), withBonus);
    });
  });
}
