//test/widgets/character/creation/steps/creation_list_details_layout_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/creation/steps/creation_list_details_layout.dart';

void main() {
  Future<void> pumpLayout(WidgetTester tester, double width) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              height: 600,
              child: const CreationListDetailsLayout(
                list: Text('List'),
                details: Text('Details'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('CreationListDetailsLayout', () {
    testWidgets('shows details beside the list on wide screens', (
      tester,
    ) async {
      await pumpLayout(tester, 800);

      final list = tester.getTopLeft(find.text('List'));
      final details = tester.getTopLeft(find.text('Details'));

      expect(details.dx, greaterThan(list.dx));
      expect(find.byType(Divider), findsNothing);
    });

    testWidgets('shows details below the list on narrow screens', (
      tester,
    ) async {
      await pumpLayout(tester, 400);

      final list = tester.getTopLeft(find.text('List'));
      final details = tester.getTopLeft(find.text('Details'));

      expect(details.dy, greaterThan(list.dy));
      expect(find.byType(Divider), findsOneWidget);
    });
  });
}
