//test/widgets/common/rising_drawer_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/common/rising_drawer.dart';

void main() {
  const panelKey = Key('panel');
  const panel = SizedBox(key: panelKey, width: 200, height: 100);

  Widget drawer(Widget? child) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: RisingDrawer(child: child),
        ),
      ),
    );
  }

  double panelTop(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(panelKey)).dy;

  group('RisingDrawer', () {
    testWidgets('slides the panel up from its bottom edge', (tester) async {
      await tester.pumpWidget(drawer(null));
      await tester.pumpWidget(drawer(panel));

      final bottom = tester.getBottomLeft(find.byType(RisingDrawer)).dy;
      expect(panelTop(tester), bottom);

      await tester.pump(RisingDrawer.defaultDuration ~/ 2);
      expect(panelTop(tester), lessThan(bottom));
      expect(panelTop(tester), greaterThan(bottom - 100));

      await tester.pumpAndSettle();
      expect(panelTop(tester), bottom - 100);
    });

    testWidgets('keeps the panel while sliding it back down', (tester) async {
      await tester.pumpWidget(drawer(panel));
      await tester.pumpAndSettle();

      await tester.pumpWidget(drawer(null));
      await tester.pump(RisingDrawer.defaultDuration ~/ 2);
      expect(find.byKey(panelKey), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byKey(panelKey), findsNothing);
    });
  });
}
