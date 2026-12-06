//test/widgets/character/creation/steps/gender_step_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/creation/steps/gender_step.dart';

void main() {
  Widget createTestWidget({
    String selectedGender = '',
    ValueChanged<String>? onSelectGender,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: GenderStep(
          selectedGender: selectedGender,
          onSelectGender: onSelectGender ?? (_) {},
        ),
      ),
    );
  }

  group('GenderStep', () {
    testWidgets('displays all genders', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Male'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Non-binary'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNothing);
      expect(find.text('Choose a gender'), findsOneWidget);
    });

    testWidgets('marks the selected gender like the race step', (tester) async {
      await tester.pumpWidget(createTestWidget(selectedGender: 'non_binary'));

      final tile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Non-binary'),
          matching: find.byType(ListTile),
        ),
      );

      expect(tile.selected, isTrue);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text('Choose a gender'), findsNothing);
      expect(find.text('Non-binary'), findsNWidgets(2));
    });

    testWidgets('returns the gender id when tapped', (tester) async {
      String? selectedGender;

      await tester.pumpWidget(
        createTestWidget(onSelectGender: (gender) => selectedGender = gender),
      );

      await tester.tap(find.text('Non-binary'));

      expect(selectedGender, 'non_binary');
    });
  });
}
