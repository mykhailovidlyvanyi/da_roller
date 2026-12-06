//test/widgets/character/creation/steps/race_step_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/creation/steps/race_step.dart';

void main() {
  Widget createTestWidget({
    String selectedRace = '',
    ValueChanged<String>? onSelectRace,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: RaceStep(
          selectedRace: selectedRace,
          onSelectRace: onSelectRace ?? (_) {},
        ),
      ),
    );
  }

  group('RaceStep', () {
    testWidgets('displays all available races', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Dwarf'), findsOneWidget);
      expect(find.text('Human'), findsOneWidget);
      expect(find.text('Qunari'), findsOneWidget);
      expect(find.text('Elf'), findsOneWidget);
    });

    testWidgets('does not select any race by default', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('shows a placeholder until a race is selected', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Choose a race'), findsOneWidget);
    });

    testWidgets('displays selected race in the list and details', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(selectedRace: 'human'));

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text('Choose a race'), findsNothing);
      expect(find.text('Human'), findsNWidgets(2));
    });

    testWidgets('calls onSelectRace when a race is tapped', (tester) async {
      String? selectedRace;

      await tester.pumpWidget(
        createTestWidget(onSelectRace: (race) => selectedRace = race),
      );

      await tester.tap(find.text('Qunari'));

      expect(selectedRace, 'qunari');
    });

    testWidgets('updates selected race after tapping another race', (
      tester,
    ) async {
      String selectedRace = 'human';

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: RaceStep(
                  selectedRace: selectedRace,
                  onSelectRace: (race) {
                    setState(() => selectedRace = race);
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(find.text('Elf'));
      await tester.pump();

      expect(selectedRace, 'elf');
      expect(find.byIcon(Icons.check), findsOneWidget);
    });
  });
}
