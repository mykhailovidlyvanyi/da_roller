//test/widgets/dice/stunts/stunts_widgets_test.dart

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/stunts/class_stunts.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/stunts/stunt.dart';
import 'package:da_roller/models/stunts/stunt_cost_reduction.dart';
import 'package:da_roller/models/stunts/stunt_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/widgets/dice/stunts/dice_stunts.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_drawer.dart';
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

    testWidgets('crosses out a lowered cost and tells the talent on a tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        localized(
          StuntsTable(
            title: 'Combat Stunts',
            stunts: stunts,
            stuntPoints: 1,
            costReductions: const {
              'mighty_blow': StuntCostReduction(
                cost: 1,
                sources: [
                  TalentStuntSource(
                    talentId: 'two_handed_style',
                    level: TalentLevel.expert,
                  ),
                ],
              ),
            },
            onClose: () {},
          ),
        ),
      );

      final row = find.byKey(const ValueKey('stunt_mighty_blow'));
      TextStyle styleOf(String text) => tester
          .widget<Text>(find.descendant(of: row, matching: find.text(text)))
          .style!;

      expect(styleOf('2').decoration, TextDecoration.lineThrough);
      expect(styleOf('1').color, AppColors.gainable);
      // One stunt point is enough for the new cost.
      expect(nameColor(tester, 'MIGHTY BLOW'), AppColors.foreground);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);

      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        await tester.tap(find.byIcon(Icons.info_outline), kind: kind);
        await tester.pumpAndSettle();
        expect(find.text('Two-Handed Style (Expert)'), findsOneWidget);

        await tester.tapAt(Offset.zero);
        await tester.pumpAndSettle();
        expect(find.text('Two-Handed Style (Expert)'), findsNothing);
      }
    });

    testWidgets('lists every source of a lowered cost', (tester) async {
      await tester.pumpWidget(
        localized(
          StuntsTable(
            title: 'Бойові трюки',
            stunts: combatStunts,
            stuntPoints: 1,
            costReductions: const {
              'pierce_armor': StuntCostReduction(
                cost: 1,
                sources: [
                  TalentStuntSource(
                    talentId: 'polearm_style',
                    level: TalentLevel.master,
                  ),
                  ClassPowerStuntSource(classId: 'rogue', level: 2),
                ],
              ),
            },
            onClose: () {},
          ),
          locale: 'uk',
        ),
      );

      final message = tester
          .widget<Tooltip>(
            find.ancestor(
              of: find.byIcon(Icons.info_outline),
              matching: find.byType(Tooltip),
            ),
          )
          .message!;

      expect(message.split('\n'), hasLength(2));
      expect(message, endsWith('\nПройдисвіт, рівень 2'));
    });

    testWidgets('tells where a stunt of a class power is from', (tester) async {
      await tester.pumpWidget(
        localized(
          StuntsTable(
            title: 'Combat Stunts',
            stunts: const [...stunts, punctureStunt],
            stuntPoints: 2,
            stuntSources: const {
              'puncture': ClassPowerStuntSource(classId: 'rogue', level: 15),
            },
            onToggleFavorite: (_) {},
            onClose: () {},
          ),
        ),
      );

      final row = find.byKey(const ValueKey('stunt_puncture'));
      Finder inRow(Finder finder) => find.descendant(of: row, matching: finder);

      expect(inRow(find.byTooltip('Rogue, level 15')), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
      // The usual cost, not crossed out, and no star yet.
      expect(
        tester.widget<Text>(inRow(find.text('2'))).style!.decoration,
        isNull,
      );
      expect(inRow(find.byIcon(Icons.star_border)), findsOneWidget);
    });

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

    // On the web wheel events come faster than frames: the next one must
    // find the panel laid out.
    testWidgets('takes two wheel events within one frame in the drawer', (
      tester,
    ) async {
      await tester.pumpWidget(
        localized(
          Align(
            alignment: Alignment.bottomCenter,
            child: StuntsDrawer(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: StuntsTable(
                  title: 'Combat Stunts',
                  stunts: combatStunts,
                  stuntPoints: 3,
                  onClose: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final top = tester.getTopLeft(find.text('SKIRMISH')).dy;
      final mouse = TestPointer(1, PointerDeviceKind.mouse)
        ..hover(tester.getCenter(find.byType(StuntsTable)));

      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 20)));
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 20)));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.text('SKIRMISH')).dy, top - 40);
    });

    testWidgets('a star can be tapped, for a stunt out of reach too', (
      tester,
    ) async {
      final toggled = <String>[];

      await tester.pumpWidget(
        localized(
          StuntsTable(
            title: 'Combat Stunts',
            stunts: stunts,
            stuntPoints: 1,
            onClose: () {},
            favoriteStuntIds: const ['skirmish'],
            onToggleFavorite: toggled.add,
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsNWidgets(2));

      await tester.tap(find.byTooltip('Remove from favorites'));
      await tester.tap(find.byTooltip('Add to favorites').last);

      expect(toggled, ['skirmish', 'lethal_blow']);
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
