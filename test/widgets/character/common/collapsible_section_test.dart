//test/widgets/character/common/collapsible_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/common/collapsible_section.dart';

void main() {
  Widget createTestWidget() {
    return const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: CollapsibleSection(
            title: 'NOTES',
            subtitle: 'Things to remember',
            child: TextField(key: ValueKey('notes_field')),
          ),
        ),
      ),
    );
  }

  final field = find.byKey(const ValueKey('notes_field'));

  testWidgets('starts unfolded with an up arrow', (tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.text('NOTES'), findsOneWidget);
    expect(find.text('Things to remember'), findsOneWidget);
    expect(field, findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_up), findsOneWidget);
  });

  testWidgets('tapping the title folds and unfolds the content', (
    tester,
  ) async {
    await tester.pumpWidget(createTestWidget());

    await tester.tap(find.text('NOTES'));
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);

    await tester.tap(find.text('Things to remember'));
    await tester.pumpAndSettle();
    expect(field, findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_up), findsOneWidget);
  });

  testWidgets('can start folded', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CollapsibleSection(
            title: 'NOTES',
            initiallyExpanded: false,
            child: TextField(key: ValueKey('notes_field')),
          ),
        ),
      ),
    );

    expect(field, findsNothing);

    await tester.tap(find.text('NOTES'));
    await tester.pumpAndSettle();

    expect(field, findsOneWidget);
  });

  testWidgets('folded content keeps typed text', (tester) async {
    await tester.pumpWidget(createTestWidget());

    await tester.enterText(field, 'owes 3 silver');
    await tester.tap(find.text('NOTES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NOTES'));
    await tester.pumpAndSettle();

    expect(find.text('owes 3 silver'), findsOneWidget);
  });
}
