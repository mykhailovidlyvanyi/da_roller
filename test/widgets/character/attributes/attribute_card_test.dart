//test/widgets/character/attributes/attribute_card_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/widgets/character/attributes/attribute_card.dart';

import 'package:da_roller/models/dice/dice_roll.dart';

void main() {
  Widget createTestWidget({
    required CharacterAttribute attribute,
    ValueChanged<CharacterAttribute>? onChanged,
    ValueChanged<DiceRoll>? onRoll,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 400,
          height: 120,
          child: AttributeCard(
            attribute: attribute,
            onChanged: onChanged ?? (_) {},
            onRoll: onRoll ?? (_) {},
          ),
        ),
      ),
    );
  }

  group('AttributeCard', () {
    testWidgets('displays attribute name and value', (tester) async {
      const attribute = CharacterAttribute(name: 'STRENGTH', baseValue: 3);

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('STRENGTH'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('displays default value', (tester) async {
      const attribute = CharacterAttribute(name: 'STRENGTH');

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('displays focus when provided', (tester) async {
      final attribute = CharacterAttribute(
        name: 'STRENGTH',
        focuses: [CharacterFocusAssignment.custom('Melee combat')],
      );

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('Melee combat'), findsOneWidget);
    });

    testWidgets('displays placeholder when focus is empty', (tester) async {
      const attribute = CharacterAttribute(name: 'STRENGTH');

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('Add focus...'), findsOneWidget);
    });

    testWidgets('calls onRoll with attribute DiceRoll', (tester) async {
      DiceRoll? receivedRoll;

      const attribute = CharacterAttribute(name: 'STRENGTH', baseValue: 4);

      await tester.pumpWidget(
        createTestWidget(
          attribute: attribute,
          onRoll: (roll) => receivedRoll = roll,
        ),
      );

      await tester.tap(find.text('4'));

      // Чекаємо завершення розпізнавання одиночного натискання.
      await tester.pump(const Duration(milliseconds: 350));

      expect(receivedRoll, isNotNull);
      expect(receivedRoll!.type, DiceRollType.attribute);
      expect(receivedRoll!.diceCount, 3);
      expect(receivedRoll!.modifier, 4);
      expect(receivedRoll!.modifierLabel, 'Attribute');
    });

    testWidgets('displays total value including bonuses', (tester) async {
      const attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 3,
        bonuses: {'race': 2, 'background': 1},
      );

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('6'), findsOneWidget);
    });

    testWidgets('uses total attribute value as roll modifier', (tester) async {
      DiceRoll? receivedRoll;

      const attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 3,
        bonuses: {'race': 2, 'background': 1},
      );

      await tester.pumpWidget(
        createTestWidget(
          attribute: attribute,
          onRoll: (roll) => receivedRoll = roll,
        ),
      );

      await tester.tap(find.text('6'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(receivedRoll, isNotNull);
      expect(receivedRoll!.modifier, 6);
    });
  });
}
