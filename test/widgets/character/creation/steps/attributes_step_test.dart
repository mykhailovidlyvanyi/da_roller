//test/widgets/character/creation/steps/attributes_step_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/widgets/character/creation/steps/attributes_step.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';

void main() {
  Widget createTestWidget({
    Character? character,
    bool isRolling = false,
    int? rollingAttributeIndex,
    ValueChanged<int>? onRollAttribute,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AttributesStep(
          character: character ?? Character(),
          isRolling: isRolling,
          rollingAttributeIndex: rollingAttributeIndex,
          onRollAttribute: onRollAttribute ?? (_) {},
        ),
      ),
    );
  }

  List<DiceRollButton> rollButtons(WidgetTester tester) {
    return tester
        .widgetList<DiceRollButton>(find.byType(DiceRollButton))
        .toList();
  }

  group('AttributesStep', () {
    testWidgets('explains the roll and shows the progress', (tester) async {
      final base = Character();
      final attributes = [
        for (var i = 0; i < base.attributes.length; i++)
          i < 3
              ? base.attributes[i].copyWith(baseValue: 1)
              : base.attributes[i],
      ];

      await tester.pumpWidget(
        createTestWidget(character: base.copyWith(attributes: attributes)),
      );

      expect(
        find.text(
          'Roll 3d6 for each attribute. The total sets the attribute value.',
        ),
        findsOneWidget,
      );
      expect(find.text('3 of 8 rolled'), findsOneWidget);
      expect(find.byType(DiceRollButton), findsNWidgets(5));
    });

    testWidgets('rolls 3d6 for an attribute without a value', (tester) async {
      int? rolledIndex;

      await tester.pumpWidget(
        createTestWidget(onRollAttribute: (index) => rolledIndex = index),
      );

      expect(rollButtons(tester).first.diceCount, 3);
      expect(find.text('🎲 🎲 🎲'), findsWidgets);
      expect(find.byTooltip('Roll Communication'), findsOneWidget);

      await tester.tap(find.byType(DiceRollButton).first);

      expect(rolledIndex, 0);
    });

    testWidgets('shows the rolling state only on the rolled attribute', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(isRolling: true, rollingAttributeIndex: 1),
      );

      final buttons = rollButtons(tester);

      expect(find.byTooltip('Rolling Constitution'), findsOneWidget);
      expect(buttons[1].isRolling, isTrue);
      expect(buttons.every((button) => button.onPressed == null), isTrue);
    });
  });
}
