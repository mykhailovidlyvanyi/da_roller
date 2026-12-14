//test/widgets/dice/stunts/stunts_widgets_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/stunts/stunt.dart';
import 'package:da_roller/widgets/dice/stunts/dice_stunts.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_table.dart';

void main() {
  Widget localized(Widget child, {String locale = 'en'}) {
    return MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  group('DiceStunts', () {
    testWidgets('opens the stunts when tapped', (tester) async {
      var opened = false;

      await tester.pumpWidget(
        localized(
          Center(
            child: SizedBox(
              height: 32,
              child: DiceStunts(stuntPoints: 4, onPressed: () => opened = true),
            ),
          ),
        ),
      );

      expect(find.text('4'), findsOneWidget);

      await tester.tap(find.byTooltip('Show stunts'));

      expect(opened, isTrue);
    });

    testWidgets('offers to close the stunts when they are open', (
      tester,
    ) async {
      await tester.pumpWidget(
        localized(
          Center(
            child: SizedBox(
              height: 32,
              child: DiceStunts(stuntPoints: 4, isOpen: true, onPressed: () {}),
            ),
          ),
        ),
      );

      expect(find.byTooltip('Close stunts'), findsOneWidget);
      expect(find.byTooltip('Show stunts'), findsNothing);
    });
  });

  group('StuntsTable', () {
    const stunts = [
      Stunt(id: 'skirmish', cost: 1, isScalable: true),
      Stunt(id: 'mighty_blow', cost: 2),
      Stunt(id: 'lethal_blow', cost: 5),
    ];

    Color nameColor(WidgetTester tester, String name) {
      return tester.widget<Text>(find.text(name)).style!.color!;
    }

    testWidgets('greys out stunts that cost more than the stunt points', (
      tester,
    ) async {
      await tester.pumpWidget(
        localized(
          StuntsTable(
            title: 'Combat Stunts',
            stunts: stunts,
            stuntPoints: 2,
            onClose: () {},
          ),
        ),
      );

      expect(find.text('Stunt points: 2'), findsOneWidget);
      expect(find.text('1+'), findsOneWidget);
      expect(nameColor(tester, 'MIGHTY BLOW'), Colors.white);
      expect(nameColor(tester, 'LETHAL BLOW'), AppColors.faint);
    });

    testWidgets('shows stunts in Ukrainian', (tester) async {
      await tester.pumpWidget(
        localized(
          StuntsTable(
            title: 'Бойові трюки',
            stunts: stunts,
            stuntPoints: 5,
            onClose: () {},
          ),
          locale: 'uk',
        ),
      );

      expect(find.text('Очки трюків: 5'), findsOneWidget);
      expect(find.text('СМЕРТЕЛЬНИЙ УДАР'), findsOneWidget);
    });

    testWidgets('takes only the height its rows need', (tester) async {
      await tester.pumpWidget(
        localized(
          Align(
            alignment: Alignment.bottomCenter,
            child: StuntsTable(
              title: 'Combat Stunts',
              stunts: stunts,
              stuntPoints: 1,
              onClose: () {},
            ),
          ),
        ),
      );

      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        tester.getSize(find.byType(StuntsTable)).height,
        lessThan(screenHeight / 2),
      );
    });

    testWidgets('closes from the close button', (tester) async {
      var closed = false;

      await tester.pumpWidget(
        localized(
          StuntsTable(
            title: 'Combat Stunts',
            stunts: stunts,
            stuntPoints: 1,
            onClose: () => closed = true,
          ),
        ),
      );

      await tester.tap(find.byTooltip('Close stunts'));

      expect(closed, isTrue);
    });
  });
}
