//test/widgets/character/attributes/compact_attributes_panel_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/widgets/character/attributes/compact_attributes_panel.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';

void main() {
  late List<DiceRoll> rolls;
  late int unfolds;

  final bows = CharacterFocusAssignment.manual('dexterity_bows');
  final brawling = CharacterFocusAssignment.manual('dexterity_brawling');

  final attributes = [
    const CharacterAttribute(name: 'STRENGTH', baseValue: 2),
    CharacterAttribute(
      name: 'DEXTERITY',
      baseValue: 3,
      focuses: [bows, brawling],
    ),
  ];

  setUp(() {
    rolls = [];
    unfolds = 0;
  });

  Future<void> pumpPanel(
    WidgetTester tester, {
    bool canRoll = true,
    int dexterityPenalty = 0,
    bool canUnfold = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: CompactAttributesPanel.width,
            height: 800,
            child: CompactAttributesPanel(
              attributes: attributes,
              onRoll: rolls.add,
              canRoll: canRoll,
              dexterityPenalty: dexterityPenalty,
              onUnfold: canUnfold ? () => unfolds++ : null,
            ),
          ),
        ),
      ),
    );
  }

  Finder focusLetter(String attribute) =>
      find.byKey(ValueKey('compact-focus-$attribute'));

  testWidgets('shows the short name and value of every attribute', (
    tester,
  ) async {
    await pumpPanel(tester);

    expect(find.text('STR'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('DEX'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('shows the focus letter only for attributes with focuses', (
    tester,
  ) async {
    await pumpPanel(tester);

    expect(focusLetter('DEXTERITY'), findsOneWidget);
    expect(focusLetter('STRENGTH'), findsNothing);
    expect(find.text('f'), findsOneWidget);
  });

  testWidgets('a tap on a value rolls the attribute', (tester) async {
    await pumpPanel(tester);

    await tester.tap(find.byKey(const ValueKey('compact-value-DEXTERITY')));
    await tester.pump(const Duration(milliseconds: 500));

    expect(rolls, hasLength(1));
    expect(rolls.single.diceCount, 3);
    expect(rolls.single.modifier, 3);
    expect(rolls.single.extraModifier, isNull);
    expect(
      (rolls.single.subject! as AttributeRollSubject).attributeName,
      'DEXTERITY',
    );
  });

  testWidgets('the focus letter lists the focuses and rolls the picked one', (
    tester,
  ) async {
    await pumpPanel(tester);

    await tester.tap(focusLetter('DEXTERITY'));
    await tester.pumpAndSettle();

    expect(find.text('Bows'), findsOneWidget);
    expect(find.text('Brawling'), findsOneWidget);
    expect(rolls, isEmpty);

    await tester.tap(find.text('Brawling'));
    await tester.pumpAndSettle();

    expect(rolls, hasLength(1));
    expect(rolls.single.modifier, 3);
    expect(rolls.single.extraModifier, brawling.bonus);
    final subject = rolls.single.subject! as FocusRollSubject;
    expect(subject.attributeName, 'DEXTERITY');
    expect(subject.focusId, 'dexterity_brawling');
  });

  testWidgets('the armour penalty shows and lowers Dexterity tests', (
    tester,
  ) async {
    await pumpPanel(tester, dexterityPenalty: 2);

    expect(find.text('-2'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('compact-value-DEXTERITY')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(focusLetter('DEXTERITY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bows'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('compact-value-STRENGTH')));
    await tester.pump(const Duration(milliseconds: 500));

    expect(rolls.map((roll) => roll.modifier), [1, 1, 2]);
  });

  testWidgets('a character who cannot act rolls nothing', (tester) async {
    await pumpPanel(tester, canRoll: false);

    await tester.tap(find.byKey(const ValueKey('compact-value-STRENGTH')));
    await tester.tap(focusLetter('DEXTERITY'));
    await tester.pumpAndSettle();

    expect(find.text('Bows'), findsNothing);
    expect(rolls, isEmpty);
  });

  testWidgets('the arrow unfolds the attributes', (tester) async {
    await pumpPanel(tester);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_right));

    expect(unfolds, 1);
  });

  testWidgets('without a way to unfold there is no arrow, and the attributes '
      'still roll', (tester) async {
    await pumpPanel(tester, canUnfold: false);

    expect(find.byIcon(Icons.keyboard_arrow_right), findsNothing);

    await tester.tap(find.byKey(const ValueKey('compact-value-STRENGTH')));
    await tester.pump(const Duration(milliseconds: 500));

    expect(rolls.single.modifier, 2);
  });

  test('a folded column leaves room only for the narrow panel', () {
    expect(
      CharacterSheet.attributesColumnWidth(1000, attributesFolded: true),
      lessThan(CharacterSheet.attributesColumnWidth(1000)),
    );
    expect(
      CharacterSheet.attributesColumnWidth(1000, attributesFolded: true),
      greaterThan(CompactAttributesPanel.width),
    );
  });
}
