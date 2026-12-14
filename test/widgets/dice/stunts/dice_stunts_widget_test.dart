//test/widgets/dice/stunts/dice_stunts_widget_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/dice/stunts/dice_stunts.dart';

void main() {
  Widget createTestWidget({
    int? stuntPoints,
    VoidCallback? onPressed,
    VoidCallback? onDismiss,
  }) {
    return MaterialApp(
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: DiceStunts(
            stuntPoints: stuntPoints,
            onPressed: onPressed,
            onDismiss: onDismiss,
          ),
        ),
      ),
    );
  }

  group('DiceStunts', () {
    testWidgets('does not show stunts without stunt points', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Stunts'), findsNothing);
    });

    testWidgets('shows the stunt points', (tester) async {
      await tester.pumpWidget(
        createTestWidget(stuntPoints: 6, onPressed: () {}),
      );

      expect(find.text('Stunts'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.byTooltip('Show stunts'), findsOneWidget);
    });

    testWidgets('the x drops the stunt points', (tester) async {
      var dismissed = false;
      var opened = false;

      await tester.pumpWidget(
        createTestWidget(
          stuntPoints: 4,
          onPressed: () => opened = true,
          onDismiss: () => dismissed = true,
        ),
      );

      await tester.tap(find.byTooltip('Dismiss stunts'));

      expect(dismissed, isTrue);
      expect(opened, isFalse);
    });

    testWidgets('centres the x on the top right corner of the button', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 72,
                height: 40,
                child: DiceStunts(
                  stuntPoints: 4,
                  onPressed: () {},
                  onDismiss: () {},
                ),
              ),
            ),
          ),
        ),
      );

      final button = tester.getRect(find.byTooltip('Show stunts'));
      final dismiss = tester.getRect(find.byTooltip('Dismiss stunts'));

      expect(dismiss.center, button.topRight);
    });

    testWidgets('has no x without onDismiss', (tester) async {
      await tester.pumpWidget(createTestWidget(stuntPoints: 4));

      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('only shows the stunt points without onPressed', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(stuntPoints: 3));

      expect(find.text('3'), findsOneWidget);
      expect(find.byTooltip('Show stunts'), findsNothing);
    });
  });
}
