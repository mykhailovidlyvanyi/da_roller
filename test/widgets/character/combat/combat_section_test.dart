//test/widgets/character/combat/combat_section_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_combat.dart';

import 'package:da_roller/widgets/character/combat/combat_section.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';

void main() {
  Widget createTestWidget({
    int dexterity = 0,
    int constitution = 0,
    String race = 'Human',
    CharacterCombat? initialCombat,
  }) {
    final combat = initialCombat ?? CharacterCombat();

    return MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: CombatSection(
                combat: combat,
                dexterity: dexterity,
                constitution: constitution,
                race: race,
                onChanged: (_) {
                  setState(() {});
                },
              ),
            );
          },
        ),
      ),
    );
  }

  group('CombatSection', () {
    testWidgets('displays all six columns', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('DEFENSE'), findsOneWidget);
      expect(find.text('ARMOR'), findsOneWidget);
      expect(find.text('MOVEMENT'), findsOneWidget);
      expect(find.text('HEALTH'), findsOneWidget);
      expect(find.text('MANA'), findsOneWidget);
      expect(find.text('DAMAGE'), findsOneWidget);
    });

    testWidgets('displays all combat statistics', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Defence'), findsOneWidget);
      expect(find.text('Shield bonus'), findsOneWidget);
      expect(find.text('Shield active'), findsOneWidget);

      expect(find.text('Armor'), findsOneWidget);
      expect(find.text('Armor penalty'), findsOneWidget);

      expect(find.text('Speed'), findsOneWidget);
      expect(find.text('Charge'), findsOneWidget);
      expect(find.text('Run'), findsOneWidget);
      expect(find.text('Mounted'), findsOneWidget);

      expect(find.text('Max health'), findsOneWidget);
      expect(find.text('Current health'), findsOneWidget);

      expect(find.text('Max mana'), findsOneWidget);
      expect(find.text('Current mana'), findsOneWidget);

      expect(find.text('Damage taken'), findsOneWidget);
      expect(find.text('Include armor'), findsOneWidget);
    });

    testWidgets('calculates Defence from Dexterity', (tester) async {
      await tester.pumpWidget(createTestWidget(dexterity: 4));

      final defenceCard = find.ancestor(
        of: find.text('Defence'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: defenceCard, matching: find.text('14')),
        findsOneWidget,
      );
    });

    testWidgets('updates Defence when Dexterity changes', (tester) async {
      await tester.pumpWidget(createTestWidget(dexterity: 2));

      final defenceCard = find.ancestor(
        of: find.text('Defence'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: defenceCard, matching: find.text('12')),
        findsOneWidget,
      );

      await tester.pumpWidget(createTestWidget(dexterity: 6));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: defenceCard, matching: find.text('16')),
        findsOneWidget,
      );

      expect(
        find.descendant(of: defenceCard, matching: find.text('12')),
        findsNothing,
      );
    });

    testWidgets('Defence cannot be edited manually', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final defenceCard = find.ancestor(
        of: find.text('Defence'),
        matching: find.byType(CombatStatCard),
      );

      await tester.tap(defenceCard);
      await tester.pumpAndSettle();

      final field = find.descendant(
        of: defenceCard,
        matching: find.byType(TextField),
      );

      expect(field, findsNothing);
    });

    testWidgets('displays calculated movement values', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Speed = 10, Charge = 10 ~/ 2, Run = 10 * 2.
      expect(find.text('5'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
    });

    testWidgets('updates Speed when Armor penalty changes', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final penaltyCard = find.ancestor(
        of: find.text('Armor penalty'),
        matching: find.byType(CombatStatCard),
      );

      await tester.tap(penaltyCard);
      await tester.pumpAndSettle();

      final field = find.descendant(
        of: penaltyCard,
        matching: find.byType(TextField),
      );

      await tester.enterText(field, '2');
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();

      final speedCard = find.ancestor(
        of: find.text('Speed'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: speedCard, matching: find.text('8')),
        findsOneWidget,
      );

      expect(find.text('4'), findsOneWidget);
      expect(find.text('16'), findsOneWidget);
    });

    testWidgets('Armor penalty does not reduce incoming damage', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      // Set Armor to 5.
      final armorCard = find.ancestor(
        of: find.text('Armor'),
        matching: find.byType(CombatStatCard),
      );

      await tester.tap(armorCard);
      await tester.pumpAndSettle();

      var field = find.descendant(
        of: armorCard,
        matching: find.byType(TextField),
      );

      await tester.enterText(field, '5');
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();

      // Set Armor penalty to 2.
      final penaltyCard = find.ancestor(
        of: find.text('Armor penalty'),
        matching: find.byType(CombatStatCard),
      );

      await tester.tap(penaltyCard);
      await tester.pumpAndSettle();

      field = find.descendant(
        of: penaltyCard,
        matching: find.byType(TextField),
      );

      await tester.enterText(field, '2');
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();

      // Apply 8 damage. Only Armor (5) should mitigate it.
      final damageField = find.byType(TextField);

      await tester.enterText(damageField, '8');
      await tester.pump();

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final healthCard = find.ancestor(
        of: find.text('Current health'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: healthCard, matching: find.text('27')),
        findsOneWidget,
      );
    });

    testWidgets('keeps Damage taken permanently editable', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('displays default combat values', (tester) async {
      await tester.pumpWidget(createTestWidget());

      for (final value in [
        '10', // Defence and Speed
        '0', // Shield bonus, Armor, Armor penalty
        '5', // Charge
        '20', // Run
        '30', // Max health and Current health
      ]) {
        expect(find.text(value), findsWidgets);
      }

      final maxManaCard = find.ancestor(
        of: find.text('Max mana'),
        matching: find.byType(CombatStatCard),
      );

      final currentManaCard = find.ancestor(
        of: find.text('Current mana'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: maxManaCard, matching: find.text('-')),
        findsOneWidget,
      );

      expect(
        find.descendant(of: currentManaCard, matching: find.text('-')),
        findsOneWidget,
      );
    });

    testWidgets('initializes toggles with default values', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();

      expect(switches, hasLength(3));
      expect(switches[0].value, false);
      expect(switches[1].value, false);
      expect(switches[2].value, true);
    });

    testWidgets('toggles Mounted', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final mountedSwitch = find.descendant(
        of: find.byKey(const ValueKey('combat_mounted')),
        matching: find.byType(Switch),
      );

      await tester.ensureVisible(mountedSwitch);
      await tester.tap(mountedSwitch);
      await tester.pumpAndSettle();

      expect(tester.widget<Switch>(mountedSwitch).value, true);
    });

    testWidgets('negative damage does not restore health', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final damageField = find.byType(TextField);

      await tester.enterText(damageField, '-5');
      await tester.pump();

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final healthCard = find.ancestor(
        of: find.text('Current health'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: healthCard, matching: find.text('30')),
        findsOneWidget,
      );
    });

    testWidgets('armor exceeding damage does not restore health', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      // Set Armor to 10.
      final armorCard = find.ancestor(
        of: find.text('Armor'),
        matching: find.byType(CombatStatCard),
      );

      await tester.tap(armorCard);
      await tester.pumpAndSettle();

      final armorField = find.descendant(
        of: armorCard,
        matching: find.byType(TextField),
      );

      await tester.enterText(armorField, '10');
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();

      // Apply 5 damage.
      final damageField = find.byType(TextField);

      await tester.enterText(damageField, '5');
      await tester.pump();

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final healthCard = find.ancestor(
        of: find.text('Current health'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: healthCard, matching: find.text('30')),
        findsOneWidget,
      );
    });

    testWidgets('damage cannot reduce health below zero', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final damageField = find.byType(TextField);

      await tester.enterText(damageField, '100');
      await tester.pump();

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final healthCard = find.ancestor(
        of: find.text('Current health'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: healthCard, matching: find.text('0')),
        findsOneWidget,
      );
    });

    testWidgets('clears Damage taken after applying damage', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final damageField = find.byType(TextField);

      await tester.enterText(damageField, '5');
      await tester.pump();

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(damageField).controller!.text, '');
    });

    testWidgets('Speed cannot be edited manually', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final speedCard = find.ancestor(
        of: find.text('Speed'),
        matching: find.byType(CombatStatCard),
      );

      await tester.tap(speedCard);
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: speedCard, matching: find.byType(TextField)),
        findsNothing,
      );
    });

    testWidgets('calculates Speed based on race and Dexterity', (tester) async {
      await tester.pumpWidget(createTestWidget(race: 'Elf', dexterity: 3));

      final speedCard = find.ancestor(
        of: find.text('Speed'),
        matching: find.byType(CombatStatCard),
      );

      expect(
        find.descendant(of: speedCard, matching: find.text('15')),
        findsOneWidget,
      );
    });

    group('dying rounds', () {
      Future<void> applyDamage(WidgetTester tester, String damage) async {
        await tester.enterText(find.byType(TextField), damage);
        await tester.pump();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
      }

      bool isChecked(WidgetTester tester, int round) => tester
          .widget<Checkbox>(find.byKey(ValueKey('dying_round_$round')))
          .value!;

      testWidgets('shows Constitution + 2 rounds once Health drops to 0', (
        tester,
      ) async {
        await tester.pumpWidget(createTestWidget(constitution: 3));

        expect(find.byKey(const ValueKey('dying_rounds_card')), findsNothing);

        await applyDamage(tester, '50');

        expect(find.byKey(const ValueKey('dying_rounds_card')), findsOneWidget);
        expect(find.text('Rounds until death'), findsOneWidget);
        expect(find.byType(Checkbox), findsNWidgets(5));
      });

      testWidgets('checking a round marks every round before it', (
        tester,
      ) async {
        final combat = CharacterCombat(currentHealth: 0);
        await tester.pumpWidget(
          createTestWidget(constitution: 1, initialCombat: combat),
        );

        await tester.tap(find.byKey(const ValueKey('dying_round_1')));
        await tester.pumpAndSettle();

        expect(combat.dyingRoundsPassed, 2);
        expect(isChecked(tester, 0), isTrue);
        expect(isChecked(tester, 1), isTrue);
        expect(isChecked(tester, 2), isFalse);

        await tester.tap(find.byKey(const ValueKey('dying_round_0')));
        await tester.pumpAndSettle();

        expect(combat.dyingRoundsPassed, 0);
        expect(isChecked(tester, 1), isFalse);
      });

      testWidgets('says no rounds are left once every round is checked', (
        tester,
      ) async {
        final combat = CharacterCombat(currentHealth: 0);
        await tester.pumpWidget(
          createTestWidget(constitution: 0, initialCombat: combat),
        );

        expect(find.text('No rounds left without healing'), findsNothing);

        await tester.tap(find.byKey(const ValueKey('dying_round_1')));
        await tester.pumpAndSettle();

        expect(find.text('No rounds left without healing'), findsOneWidget);
      });
    });
  });
}
