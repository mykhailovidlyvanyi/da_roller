//test/widgets/character/creation/steps/class_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/creation/steps/class_step.dart';

void main() {
  Widget createTestWidget({
    required List<String> availableClasses,
    String selectedClass = '',
    ValueChanged<String>? onSelectClass,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: ClassStep(
          availableClasses: availableClasses,
          selectedClass: selectedClass,
          onSelectClass: onSelectClass ?? (_) {},
        ),
      ),
    );
  }

  group('ClassStep', () {
    testWidgets('displays all available classes', (tester) async {
      await tester.pumpWidget(
        createTestWidget(availableClasses: ['Warrior', 'Rogue', 'Mage']),
      );

      expect(find.text('Warrior'), findsOneWidget);
      expect(find.text('Rogue'), findsOneWidget);
      expect(find.text('Mage'), findsOneWidget);
    });

    testWidgets('displays only available classes', (tester) async {
      await tester.pumpWidget(createTestWidget(availableClasses: ['Rogue']));

      expect(find.text('Rogue'), findsOneWidget);
      expect(find.text('Warrior'), findsNothing);
      expect(find.text('Mage'), findsNothing);
    });

    testWidgets('marks selected class', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          availableClasses: ['Warrior', 'Rogue', 'Mage'],
          selectedClass: 'Mage',
        ),
      );

      final selectedTile = tester.widget<ListTile>(
        find.ancestor(of: find.text('Mage'), matching: find.byType(ListTile)),
      );

      expect(selectedTile.selected, isTrue);
      expect(selectedTile.trailing, isA<Icon>());
      expect((selectedTile.trailing as Icon).icon, Icons.check);
    });

    testWidgets('does not mark any class when none is selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(availableClasses: ['Warrior', 'Rogue', 'Mage']),
      );

      final tiles = tester.widgetList<ListTile>(find.byType(ListTile));

      expect(tiles.every((tile) => tile.selected != true), isTrue);
    });

    testWidgets('calls onSelectClass when a class is tapped', (tester) async {
      String? selectedClass;

      await tester.pumpWidget(
        createTestWidget(
          availableClasses: ['Warrior', 'Rogue', 'Mage'],
          onSelectClass: (value) => selectedClass = value,
        ),
      );

      await tester.tap(find.text('Rogue'));

      expect(selectedClass, 'Rogue');
    });

    testWidgets('displays empty state when no classes are available', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(availableClasses: []));

      expect(find.text('No classes available.'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
    });
  });
}
