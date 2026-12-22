//test/widgets/dice/history/roll_history_drawer_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/common/side_drawer.dart';
import 'package:da_roller/widgets/dice/history/roll_history_drawer.dart';
import 'package:da_roller/widgets/dice/history/roll_history_panel.dart';

void main() {
  const show = 'Show the roll history';
  const hide = 'Hide the roll history';

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final history = ValueNotifier(0);
    addTearDown(history.dispose);
    var isOpen = false;

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: StatefulBuilder(
          builder: (context, setState) => RollHistoryDrawer(
            isOpen: isOpen,
            onToggle: () => setState(() => isOpen = !isOpen),
            history: history,
            entriesOf: () => const [],
          ),
        ),
      ),
    );
  }

  testWidgets('starts hidden and slides in from the right edge and back', (
    tester,
  ) async {
    await pump(tester, const Size(1280, 800));
    final panel = find.byType(RollHistoryPanel);
    expect(panel, findsNothing);
    expect(tester.getTopRight(find.byTooltip(show)).dx, 1280);

    await tester.tap(find.byTooltip(show));
    await tester.pump();
    await tester.pump(SideDrawer.duration ~/ 4);
    final midway = tester.getTopLeft(panel).dx;
    expect(midway, lessThan(1280));

    await tester.pumpAndSettle();
    final left = tester.getTopLeft(panel).dx;
    expect(left, lessThan(midway));
    expect(tester.getTopRight(panel).dx, 1280);
    expect(tester.getTopRight(find.byTooltip(hide)).dx, left);
    expect(tester.getTopLeft(panel).dy, SideDrawer.topGap);
    expect(tester.getBottomLeft(panel).dy, 800);
    expect(
      tester.getBottomLeft(find.byTooltip(hide)).dy,
      800 - SideDrawer.handleInset,
    );

    await tester.tap(find.byTooltip(hide));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(tester.getTopRight(find.byTooltip(show)).dx, 1280);
  });

  testWidgets('leaves room for the handle on a narrow screen', (tester) async {
    await pump(tester, const Size(320, 600));
    await tester.tap(find.byTooltip(show));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byTooltip(hide)).dx, 0);
    expect(tester.getTopRight(find.byType(RollHistoryPanel)).dx, 320);
  });
}
