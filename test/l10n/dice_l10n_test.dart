//test/l10n/dice_l10n_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_set_skin.dart';
import 'package:da_roller/screens/skin_selection_screen.dart';
import 'package:da_roller/widgets/dice/results/dice_results.dart';

void main() {
  Widget localized(Widget child) {
    return MaterialApp(
      locale: const Locale('uk'),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }

  testWidgets('shows dice results in Ukrainian', (tester) async {
    await tester.pumpWidget(
      localized(
        const Scaffold(
          body: DiceResults(
            results: [1, 2, 3],
            diceCount: 3,
            modifier: 2,
            modifierLabel: '',
            selectedSingleDieIndex: null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Кубик 1'), findsOneWidget);
    expect(find.text('Кубик дракона'), findsOneWidget);
    expect(find.text('Сума кубиків'), findsOneWidget);
    expect(find.text('Модифікатор'), findsOneWidget);
    expect(find.text('Разом'), findsOneWidget);
  });

  testWidgets('shows dice skins in Ukrainian', (tester) async {
    await tester.pumpWidget(
      localized(
        const SkinSelectionScreen(selectedSkinSet: DiceSetSkin.classic),
      ),
    );
    await tester.pump();

    expect(find.text('ВИГЛЯД КУБИКІВ'), findsOneWidget);
    expect(find.text('Класичний'), findsOneWidget);
    expect(find.text('ЗАСТОСУВАТИ'), findsOneWidget);
  });

  test('uses Ukrainian plural forms for stunts', () {
    final l10n = lookupAppLocalizations(const Locale('uk'));

    expect(l10n.stuntCount(1), '1 трюк');
    expect(l10n.stuntCount(3), '3 трюки');
    expect(l10n.stuntCount(5), '5 трюків');
  });
}
