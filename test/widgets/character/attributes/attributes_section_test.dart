//test/widgets/character/attributes/attributes_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/widgets/character/attributes/attributes_section.dart';
import 'package:da_roller/widgets/character/attributes/attribute_card.dart';

void main() {
  List<CharacterAttribute>? updatedAttributes;

  List<CharacterAttribute> createDefaultAttributes() {
    return [
      'COMMUNICATION',
      'CONSTITUTION',
      'CUNNING',
      'DEXTERITY',
      'MAGIC',
      'PERCEPTION',
      'STRENGTH',
      'WILLPOWER',
    ].map((name) => CharacterAttribute(name: name)).toList();
  }

  Widget createTestWidget({VoidCallback? onFold}) {
    updatedAttributes = null;

    var attributes = createDefaultAttributes();

    return MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            return AttributesSection(
              attributes: attributes,
              onChanged: (value) {
                setState(() {
                  attributes = value;
                  updatedAttributes = value;
                });
              },
              onRoll: (_) {},
              onFold: onFold,
            );
          },
        ),
      ),
    );
  }

  Future<void> setLargeScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> doubleTapFinder(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('AttributesSection', () {
    testWidgets('the arrow folds the column', (tester) async {
      await setLargeScreen(tester);
      var folds = 0;
      await tester.pumpWidget(createTestWidget(onFold: () => folds++));

      await tester.tap(find.byIcon(Icons.keyboard_arrow_left));

      expect(folds, 1);
    });

    testWidgets('shows no arrow without a fold callback', (tester) async {
      await setLargeScreen(tester);
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.keyboard_arrow_left), findsNothing);
    });

    testWidgets('displays all eight attributes', (tester) async {
      await setLargeScreen(tester);
      await tester.pumpWidget(createTestWidget());

      final attributeNames = [
        'COMMUNICATION',
        'CONSTITUTION',
        'CUNNING',
        'DEXTERITY',
        'MAGIC',
        'PERCEPTION',
        'STRENGTH',
        'WILLPOWER',
      ];

      for (final name in attributeNames) {
        expect(find.text(name), findsOneWidget);
      }

      expect(find.byType(AttributeCard), findsNWidgets(8));
    });

    testWidgets('all attributes have default value zero', (tester) async {
      await setLargeScreen(tester);
      await tester.pumpWidget(createTestWidget());

      expect(find.text('0'), findsNWidgets(8));

      for (final attribute in updatedAttributes ?? createDefaultAttributes()) {
        expect(attribute.baseValue, null);
        expect(attribute.bonuses, isEmpty);
        expect(attribute.value, 0);
      }
    });

    testWidgets('updates only the selected attribute custom value', (
      tester,
    ) async {
      await setLargeScreen(tester);
      await tester.pumpWidget(createTestWidget());

      final strengthCard = find.ancestor(
        of: find.text('STRENGTH'),
        matching: find.byType(AttributeCard),
      );

      final valueFinder = find.descendant(
        of: strengthCard,
        matching: find.text('0'),
      );

      await doubleTapFinder(tester, valueFinder);

      await tester.enterText(
        find.byKey(const ValueKey('attribute-value-Custom')),
        '5',
      );

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: strengthCard, matching: find.text('5')),
        findsOneWidget,
      );

      expect(
        find.descendant(of: strengthCard, matching: find.text('0')),
        findsNothing,
      );

      expect(find.text('0'), findsNWidgets(7));

      final strength = updatedAttributes!.firstWhere(
        (attribute) => attribute.name == 'STRENGTH',
      );

      expect(strength.baseValue, null);
      expect(strength.customValue, 5);
      expect(strength.bonuses, isEmpty);
      expect(strength.value, 5);

      for (final attribute in updatedAttributes!) {
        if (attribute.name != 'STRENGTH') {
          expect(attribute.baseValue, null);
          expect(attribute.value, 0);
        }
      }
    });

    testWidgets('updates Dexterity custom value', (tester) async {
      await setLargeScreen(tester);
      await tester.pumpWidget(createTestWidget());

      final dexterityCard = find.ancestor(
        of: find.text('DEXTERITY'),
        matching: find.byType(AttributeCard),
      );

      final valueFinder = find.descendant(
        of: dexterityCard,
        matching: find.text('0'),
      );

      await doubleTapFinder(tester, valueFinder);

      await tester.enterText(
        find.byKey(const ValueKey('attribute-value-Custom')),
        '5',
      );

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: dexterityCard, matching: find.text('5')),
        findsOneWidget,
      );

      final dexterity = updatedAttributes!.firstWhere(
        (attribute) => attribute.name == 'DEXTERITY',
      );

      expect(dexterity.baseValue, null);
      expect(dexterity.customValue, 5);
      expect(dexterity.bonuses, isEmpty);
      expect(dexterity.value, 5);
    });

    testWidgets('updates only the selected attribute focuses', (tester) async {
      await setLargeScreen(tester);
      await tester.pumpWidget(createTestWidget());

      final strengthCard = find.ancestor(
        of: find.text('STRENGTH'),
        matching: find.byType(AttributeCard),
      );

      final focusFinder = find.descendant(
        of: strengthCard,
        matching: find.text('No focuses yet'),
      );

      await doubleTapFinder(tester, focusFinder);

      await tester.tap(find.text('Climbing'));
      await tester.pump();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: strengthCard, matching: find.text('Climbing')),
        findsOneWidget,
      );

      expect(find.text('No focuses yet'), findsNWidgets(7));

      final strength = updatedAttributes!.firstWhere(
        (attribute) => attribute.name == 'STRENGTH',
      );

      expect(strength.focuses, hasLength(1));
      expect(strength.focuses.single.focusId, 'strength_climbing');
      expect(
        strength.focuses.single.source.type,
        CharacterFocusSourceType.custom,
      );

      expect(strength.baseValue, isNull);
      expect(strength.bonuses, isEmpty);
      expect(strength.value, 0);

      for (final attribute in updatedAttributes!) {
        if (attribute.name != 'STRENGTH') {
          expect(attribute.focuses, isEmpty);
        }
      }
    });
  });
}
