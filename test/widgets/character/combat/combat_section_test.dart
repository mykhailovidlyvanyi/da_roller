//test/widgets/character/combat/combat_section_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/character/character_talent.dart';

import 'package:da_roller/widgets/character/combat/combat_section.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';

void main() {
  Finder fieldIn(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );

  // find.byTooltip looks for the Tooltip of flutter/material, not the one
  // of material_ui.
  Finder withTooltip(String message) => find.byWidgetPredicate(
    (widget) => widget is Tooltip && widget.message == message,
  );

  Finder damageTakenField() => fieldIn('combat_damage_taken');
  Finder healingField() => fieldIn('combat_healing_received');

  Widget createTestWidget({
    int dexterity = 0,
    int constitution = 0,
    int level = 1,
    int magic = 0,
    String race = 'Human',
    CharacterCombat? initialCombat,
    VoidCallback? onRestManaHour,
    int armorStrain = 0,
    bool showArmorStrain = false,
    int shieldBonus = 0,
    bool hasShield = false,
    List<CharacterTalent> talents = const [],
    int armorRating = 0,
    int penetratingArmorRating = 0,
    int armorPenalty = 0,
    int dexterityPenalty = 0,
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
                level: level,
                magic: magic,
                race: race,
                onRestManaHour: onRestManaHour,
                armorStrain: armorStrain,
                showArmorStrain: showArmorStrain,
                shieldBonus: shieldBonus,
                hasShield: hasShield,
                talents: talents,
                armorRating: armorRating,
                penetratingArmorRating: penetratingArmorRating,
                armorPenalty: armorPenalty,
                dexterityPenalty: dexterityPenalty,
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
    testWidgets('adds the shield bonus to Defence', (tester) async {
      await tester.pumpWidget(
        createTestWidget(dexterity: 2, shieldBonus: 3, hasShield: true),
      );

      final shield = tester.widget<CombatStatCard>(
        find.byKey(const ValueKey('combat_shield_bonus')),
      );
      final defence = tester.widget<CombatStatCard>(
        find.widgetWithText(CombatStatCard, 'Defence'),
      );

      expect(shield.value, 3);
      expect(shield.isEditable, isFalse);
      expect(defence.value, 15);
    });

    testWidgets('the shield bonus tells what Weapon and Shield Style gives', (
      tester,
    ) async {
      List<CharacterTalent> style(TalentLevel level) => [
        CharacterTalent(
          talentId: 'weapon_and_shield_style',
          level: level,
          source: const CharacterTalentSource(
            type: CharacterTalentSourceType.other,
            id: 'test',
          ),
        ),
      ];

      await tester.pumpWidget(createTestWidget(hasShield: true));
      expect(
        withTooltip(
          'Without Weapon and Shield Style a shield gives at most +1',
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(
        createTestWidget(hasShield: true, talents: style(TalentLevel.novice)),
      );
      expect(
        withTooltip('Weapon and Shield Style: the full bonus of the shield'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        createTestWidget(hasShield: true, talents: style(TalentLevel.master)),
      );
      expect(
        withTooltip(
          'Weapon and Shield Style (Master): the bonus of the shield +1',
        ),
        findsOneWidget,
      );
    });

    testWidgets('turning the shield off leaves its bonus out of Defence', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(dexterity: 2, shieldBonus: 3, hasShield: true),
      );

      final shieldSwitch = find.descendant(
        of: find.byKey(const ValueKey('combat_shield_active')),
        matching: find.byType(Switch),
      );
      expect(tester.widget<Switch>(shieldSwitch).value, isTrue);

      await tester.ensureVisible(shieldSwitch);
      await tester.tap(shieldSwitch);
      await tester.pumpAndSettle();

      final defence = tester.widget<CombatStatCard>(
        find.widgetWithText(CombatStatCard, 'Defence'),
      );
      expect(tester.widget<Switch>(shieldSwitch).value, isFalse);
      expect(defence.value, 12);
    });

    testWidgets('shows the shield toggle only with a shield equipped', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byKey(const ValueKey('combat_shield_active')), findsNothing);

      await tester.pumpWidget(createTestWidget(hasShield: true));

      expect(
        find.byKey(const ValueKey('combat_shield_active')),
        findsOneWidget,
      );
    });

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

    testWidgets('takes the armor penalty off Speed', (tester) async {
      await tester.pumpWidget(createTestWidget(armorPenalty: 2));

      final speed = tester.widget<CombatStatCard>(
        find.byKey(const ValueKey('combat_speed')),
      );
      final penalty = tester.widget<CombatStatCard>(
        find.byKey(const ValueKey('combat_armor_penalty')),
      );

      expect(speed.value, 8);
      expect(penalty.value, -2);
      expect(penalty.isEditable, isFalse);
    });

    testWidgets('takes the Dexterity penalty off Defence, not twice off '
        'Speed', (tester) async {
      await tester.pumpWidget(
        createTestWidget(dexterity: 3, armorPenalty: 2, dexterityPenalty: 2),
      );

      final defence = tester.widget<CombatStatCard>(
        find.byKey(const ValueKey('combat_defence')),
      );
      final speed = tester.widget<CombatStatCard>(
        find.byKey(const ValueKey('combat_speed')),
      );

      expect(defence.value, 11);
      expect(speed.value, 11);
    });

    testWidgets('Armor penalty does not reduce incoming damage', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(armorRating: 5, armorPenalty: 2),
      );

      // Apply 8 damage. Only Armor (5) should mitigate it.
      await tester.enterText(damageTakenField(), '8');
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

      expect(damageTakenField(), findsOneWidget);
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

      // Mounted, Penetrating damage, then Include armor.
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

      final damageField = damageTakenField();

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

    group('penetrating damage', () {
      // Health left after 8 damage with armour 5; Armor Training Master
      // keeps 2 of it against penetrating damage.
      Future<int> healthAfter8(
        WidgetTester tester, {
        required bool penetrating,
        required bool includeArmor,
        required bool hasMaster,
      }) async {
        final combat = CharacterCombat(
          penetratingDamage: penetrating,
          includeArmor: includeArmor,
        );
        await tester.pumpWidget(
          createTestWidget(
            initialCombat: combat,
            armorRating: 5,
            penetratingArmorRating: hasMaster ? 2 : 0,
          ),
        );

        await tester.enterText(damageTakenField(), '8');
        await tester.pump();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        return combat.currentHealth;
      }

      testWidgets('ignores armour without Armor Training Master', (
        tester,
      ) async {
        expect(
          await healthAfter8(
            tester,
            penetrating: true,
            includeArmor: true,
            hasMaster: false,
          ),
          22,
        );
        expect(
          withTooltip(
            'Penetrating damage ignores armor, subtracted in full: from '
            'bonus Health first, then from current Health',
          ),
          findsOneWidget,
        );
      });

      testWidgets('takes half the armour off with Armor Training Master', (
        tester,
      ) async {
        expect(
          await healthAfter8(
            tester,
            penetrating: true,
            includeArmor: true,
            hasMaster: true,
          ),
          24,
        );
        expect(
          withTooltip(
            'Penetrating damage, subtracted after half the armor (2, Armor '
            'Training Master): from bonus Health first, then from current '
            'Health',
          ),
          findsOneWidget,
        );
      });

      testWidgets('is taken in full without Include armor, even with '
          'Armor Training Master', (tester) async {
        expect(
          await healthAfter8(
            tester,
            penetrating: true,
            includeArmor: false,
            hasMaster: true,
          ),
          22,
        );
      });

      testWidgets('switched off, the full armour counts again', (tester) async {
        expect(
          await healthAfter8(
            tester,
            penetrating: false,
            includeArmor: true,
            hasMaster: true,
          ),
          27,
        );
      });

      testWidgets('the toggle sits between Damage taken and Include armor', (
        tester,
      ) async {
        await tester.pumpWidget(createTestWidget());

        double top(String key) =>
            tester.getTopLeft(find.byKey(ValueKey(key))).dy;

        expect(
          top('combat_damage_taken'),
          lessThan(top('combat_penetrating_damage')),
        );
        expect(
          top('combat_penetrating_damage'),
          lessThan(top('combat_include_armor')),
        );
      });

      testWidgets('toggles penetrating damage', (tester) async {
        final combat = CharacterCombat();
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        final toggle = find.descendant(
          of: find.byKey(const ValueKey('combat_penetrating_damage')),
          matching: find.byType(Switch),
        );
        await tester.ensureVisible(toggle);
        await tester.tap(toggle);
        await tester.pumpAndSettle();

        expect(combat.penetratingDamage, isTrue);
      });
    });

    testWidgets('armor exceeding damage does not restore health', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(armorRating: 10));

      await tester.enterText(damageTakenField(), '5');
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

      final damageField = damageTakenField();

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

      final damageField = damageTakenField();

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
        await tester.enterText(damageTakenField(), damage);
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

    group('damage and healing fields', () {
      bool isEnabled(WidgetTester tester, Finder field) =>
          tester.widget<TextField>(field).enabled ?? true;

      testWidgets('damage is off at 0 Health and healing at full Health', (
        tester,
      ) async {
        await tester.pumpWidget(createTestWidget());

        expect(isEnabled(tester, damageTakenField()), isTrue);
        expect(isEnabled(tester, healingField()), isFalse);
        expect(withTooltip('Health is full: nothing to heal'), findsOneWidget);

        await tester.enterText(damageTakenField(), '50');
        await tester.pump();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        expect(isEnabled(tester, damageTakenField()), isFalse);
        expect(isEnabled(tester, healingField()), isTrue);
        expect(
          withTooltip(
            'Health is 0: the character is already dying, there is no '
            'Health left to lose',
          ),
          findsOneWidget,
        );
      });

      testWidgets('tooltips explain damage and healing', (tester) async {
        final combat = CharacterCombat(currentHealth: 26);
        await tester.pumpWidget(
          createTestWidget(initialCombat: combat, armorRating: 3),
        );

        expect(
          withTooltip(
            'Subtracted after armor (3): from bonus Health first, then from '
            'current Health',
          ),
          findsOneWidget,
        );
        expect(
          withTooltip(
            "Potions, spells or an ally's help. Added to Health, up to 4",
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.descendant(
            of: find.ancestor(
              of: find.text('Include armor'),
              matching: find.byType(CombatStatCard),
            ),
            matching: find.byType(Switch),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          withTooltip(
            'Subtracted in full, armor is not counted: from bonus Health '
            'first, then from current Health',
          ),
          findsOneWidget,
        );
      });
    });

    group('bonus Health and Mana', () {
      Finder valueIn(String key, String value) => find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.text(value),
      );

      Future<void> submit(
        WidgetTester tester,
        Finder field,
        String text,
      ) async {
        await tester.ensureVisible(field);
        await tester.enterText(field, text);
        await tester.pump();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
      }

      testWidgets('damage takes bonus Health first, then current Health', (
        tester,
      ) async {
        final combat = CharacterCombat(
          currentHealth: 30,
          bonusHealth: 1,
          includeArmor: false,
        );
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        await submit(tester, damageTakenField(), '5');

        expect(combat.bonusHealth, 0);
        expect(combat.currentHealth, 26);
        expect(valueIn('combat_bonus_health', '0'), findsOneWidget);
      });

      testWidgets('armor reduces damage before bonus Health takes it', (
        tester,
      ) async {
        final combat = CharacterCombat(bonusHealth: 4);
        await tester.pumpWidget(
          createTestWidget(initialCombat: combat, armorRating: 3),
        );

        await submit(tester, damageTakenField(), '5');

        expect(combat.bonusHealth, 2);
        expect(combat.currentHealth, 30);
      });

      testWidgets('a dying character gets no bonus and takes no damage', (
        tester,
      ) async {
        final combat = CharacterCombat(
          currentHealth: 0,
          maxMana: 20,
          currentMana: 5,
          bonusMana: 3,
        );
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        for (final key in ['combat_bonus_health', 'combat_bonus_mana']) {
          await tester.ensureVisible(find.byKey(ValueKey(key)));
          await tester.tap(find.byKey(ValueKey(key)));
          await tester.pumpAndSettle();
          expect(fieldIn(key), findsNothing);
        }

        expect(
          withTooltip(
            'Health is 0: the character is dying and needs healing before '
            'getting a bonus',
          ),
          findsNWidgets(2),
        );
        expect(tester.widget<TextField>(damageTakenField()).enabled, isFalse);

        // Bonus Mana the character had stays and can still be cleared.
        expect(combat.bonusMana, 3);
        final clearMana = find.descendant(
          of: find.byKey(const ValueKey('combat_bonus_mana')),
          matching: find.byKey(const ValueKey('combat_stat_clear')),
        );
        await tester.ensureVisible(clearMana);
        await tester.tap(clearMana);
        await tester.pumpAndSettle();
        expect(combat.bonusMana, 0);
      });

      testWidgets('setting current Health to 0 clears bonus Health', (
        tester,
      ) async {
        final combat = CharacterCombat(bonusHealth: 5);
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        await tester.tap(find.text('Current health'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, '0');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(combat.currentHealth, 0);
        expect(combat.bonusHealth, 0);
      });

      testWidgets('rest does not restore bonus Health', (tester) async {
        final combat = CharacterCombat(currentHealth: 25, bonusHealth: 2);
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        await tester.ensureVisible(
          find.byKey(const ValueKey('recovery_sleep')),
        );
        await tester.tap(find.byKey(const ValueKey('recovery_sleep')));
        await tester.pumpAndSettle();

        expect(combat.currentHealth, 30);
        expect(combat.bonusHealth, 2);
      });

      testWidgets('bonus Health and Mana are edited and kept at 0 or more', (
        tester,
      ) async {
        final combat = CharacterCombat(maxMana: 10, currentMana: 10);
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        for (final key in ['combat_bonus_health', 'combat_bonus_mana']) {
          await tester.ensureVisible(find.byKey(ValueKey(key)));
          await tester.tap(find.byKey(ValueKey(key)));
          await tester.pumpAndSettle();
          await tester.enterText(fieldIn(key), '-4');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
        }

        expect(combat.bonusHealth, 0);
        expect(combat.bonusMana, 0);

        await tester.tap(find.byKey(const ValueKey('combat_bonus_health')));
        await tester.pumpAndSettle();
        await tester.enterText(fieldIn('combat_bonus_health'), '45');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(combat.bonusHealth, 45);
        expect(combat.currentHealth, 30);
        expect(valueIn('combat_bonus_health', '45'), findsOneWidget);
      });
    });

    group('clear bonus buttons', () {
      Finder clearIn(String key) => find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byKey(const ValueKey('combat_stat_clear')),
      );

      bool isClearEnabled(WidgetTester tester, String key) =>
          tester.widget<IconButton>(clearIn(key)).onPressed != null;

      testWidgets('clear bonus Health and Mana without editing them', (
        tester,
      ) async {
        final combat = CharacterCombat(
          currentHealth: 25,
          maxMana: 20,
          currentMana: 12,
          bonusHealth: 7,
          bonusMana: 4,
        );
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        for (final key in ['combat_bonus_health', 'combat_bonus_mana']) {
          expect(isClearEnabled(tester, key), isTrue);
          await tester.ensureVisible(clearIn(key));
          await tester.tap(clearIn(key));
          await tester.pumpAndSettle();
          expect(isClearEnabled(tester, key), isFalse);
          expect(fieldIn(key), findsNothing);
        }

        expect(combat.bonusHealth, 0);
        expect(combat.bonusMana, 0);
        expect(combat.currentHealth, 25);
        expect(combat.currentMana, 12);
      });

      testWidgets('clear buttons are off at 0 bonus', (tester) async {
        await tester.pumpWidget(createTestWidget());

        expect(isClearEnabled(tester, 'combat_bonus_health'), isFalse);
        expect(isClearEnabled(tester, 'combat_bonus_mana'), isFalse);
      });
    });

    group('recovery', () {
      Finder currentHealthValue(String value) => find.descendant(
        of: find.ancestor(
          of: find.text('Current health'),
          matching: find.byType(CombatStatCard),
        ),
        matching: find.text(value),
      );

      Future<void> tapRecovery(WidgetTester tester, String key) async {
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
      }

      testWidgets('Healing received adds Health up to max Health', (
        tester,
      ) async {
        final combat = CharacterCombat(currentHealth: 20);
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        await tester.enterText(healingField(), '6');
        await tester.pump();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        expect(combat.currentHealth, 26);
        expect(currentHealthValue('26'), findsOneWidget);
        expect(tester.widget<TextField>(healingField()).controller!.text, '');

        await tester.enterText(healingField(), '50');
        await tester.pump();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        expect(combat.currentHealth, 30);
      });

      testWidgets('Healing received brings a dying character back', (
        tester,
      ) async {
        final combat = CharacterCombat(currentHealth: 0);
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        await tester.enterText(healingField(), '4');
        await tester.pump();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        expect(combat.currentHealth, 4);
        expect(find.byKey(const ValueKey('dying_rounds_card')), findsNothing);
      });

      testWidgets('a breather restores 5 + Constitution + level', (
        tester,
      ) async {
        final combat = CharacterCombat(currentHealth: 10);
        await tester.pumpWidget(
          createTestWidget(constitution: 2, level: 3, initialCombat: combat),
        );

        expect(find.text('+10'), findsOneWidget);

        await tapRecovery(tester, 'recovery_breather');

        expect(combat.currentHealth, 20);
      });

      testWidgets('rests show no more Health than is missing', (tester) async {
        final combat = CharacterCombat(currentHealth: 26);
        await tester.pumpWidget(
          createTestWidget(constitution: 2, level: 3, initialCombat: combat),
        );

        String shown(String key) => tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(ValueKey(key)),
                matching: find.textContaining('+'),
              ),
            )
            .data!;

        expect(shown('recovery_breather'), '+4');
        expect(shown('recovery_sleep'), '+4');

        await tapRecovery(tester, 'recovery_breather');

        expect(combat.currentHealth, 30);
        expect(shown('recovery_breather'), '+0');
        expect(shown('recovery_sleep'), '+0');
      });

      testWidgets('sleep restores 10 + Constitution + level', (tester) async {
        final combat = CharacterCombat(currentHealth: 10);
        await tester.pumpWidget(
          createTestWidget(constitution: 2, level: 3, initialCombat: combat),
        );

        await tapRecovery(tester, 'recovery_sleep');

        expect(combat.currentHealth, 25);
      });

      testWidgets('a dying character cannot take a breather or sleep', (
        tester,
      ) async {
        final combat = CharacterCombat(currentHealth: 0);
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        await tapRecovery(tester, 'recovery_breather');
        await tapRecovery(tester, 'recovery_sleep');

        expect(combat.currentHealth, 0);
      });

      testWidgets('a full rest restores all Mana', (tester) async {
        final combat = CharacterCombat(maxMana: 20, currentMana: 5);
        await tester.pumpWidget(createTestWidget(initialCombat: combat));

        expect(find.text('+15'), findsOneWidget);

        await tapRecovery(tester, 'recovery_mana_full');

        expect(combat.currentMana, 20);
      });

      testWidgets('an hour of rest asks for the Mana roll', (tester) async {
        var rolls = 0;
        await tester.pumpWidget(
          createTestWidget(
            initialCombat: CharacterCombat(maxMana: 20, currentMana: 5),
            onRestManaHour: () => rolls++,
          ),
        );

        await tapRecovery(tester, 'recovery_mana_hour');

        expect(rolls, 1);
      });

      testWidgets('rests are off when nothing is missing', (tester) async {
        var rolls = 0;
        final combat = CharacterCombat(maxMana: 20, currentMana: 20);
        await tester.pumpWidget(
          createTestWidget(
            initialCombat: combat,
            onRestManaHour: () => rolls++,
          ),
        );

        expect(
          withTooltip('Health is full: nothing to restore'),
          findsNWidgets(2),
        );
        expect(
          withTooltip('Mana is full: nothing to restore'),
          findsNWidgets(2),
        );

        await tapRecovery(tester, 'recovery_mana_hour');

        expect(rolls, 0);
      });

      testWidgets('a dying character is told rest does not help', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            initialCombat: CharacterCombat(
              currentHealth: 0,
              maxMana: 20,
              currentMana: 5,
            ),
          ),
        );

        expect(
          withTooltip(
            'Health is 0: rest does not help, the character needs healing',
          ),
          findsNWidgets(4),
        );
      });

      testWidgets('tooltips explain what a rest restores', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            constitution: 2,
            level: 3,
            magic: 3,
            initialCombat: CharacterCombat(
              currentHealth: 26,
              maxMana: 20,
              currentMana: 5,
            ),
          ),
        );

        expect(
          withTooltip(
            'Only after an encounter: 5 + Constitution (2) + level (3) = 10. '
            'Restores 4 Health',
          ),
          findsOneWidget,
        );
        expect(
          withTooltip(
            'At least 6 h of quiet sleep: 10 + Constitution (2) + level (3) '
            '= 15. Restores 4 Health',
          ),
          findsOneWidget,
        );
        expect(
          withTooltip(
            'Each hour of rest or meditation: 1d6 + Magic (3), rolled on the '
            'dice panel. Up to 9 Mana per roll',
          ),
          findsOneWidget,
        );
        expect(
          withTooltip(
            '8 h of rest or meditation without a break: restores 15 Mana',
          ),
          findsOneWidget,
        );
      });

      testWidgets('the Mana roll tooltip shows no more than is missing', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            magic: 3,
            initialCombat: CharacterCombat(maxMana: 20, currentMana: 18),
          ),
        );

        expect(
          withTooltip(
            'Each hour of rest or meditation: 1d6 + Magic (3), rolled on the '
            'dice panel. Up to 2 Mana per roll',
          ),
          findsOneWidget,
        );
      });

      testWidgets('Mana rests are offered only to characters with Mana', (
        tester,
      ) async {
        await tester.pumpWidget(createTestWidget());

        expect(find.byKey(const ValueKey('recovery_mana_hour')), findsNothing);
        expect(find.byKey(const ValueKey('recovery_mana_full')), findsNothing);
      });
    });

    group('spells', () {
      Finder spellCostField() => fieldIn('combat_spell_cost');

      Future<void> castSpell(WidgetTester tester, String cost) async {
        await tester.enterText(spellCostField(), cost);
        await tester.pump();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
      }

      testWidgets('a spell spends its cost plus the armour strain', (
        tester,
      ) async {
        final combat = CharacterCombat(maxMana: 20, currentMana: 20);
        await tester.pumpWidget(
          createTestWidget(
            initialCombat: combat,
            armorStrain: 4,
            showArmorStrain: true,
          ),
        );

        expect(
          withTooltip(
            'Extra Mana for each spell cast in the equipped armor: +4',
          ),
          findsOneWidget,
        );

        await castSpell(tester, '3');

        expect(combat.currentMana, 13);
        expect(tester.widget<TextField>(spellCostField()).controller!.text, '');
      });

      testWidgets('a spell without enough Mana spends nothing', (tester) async {
        final combat = CharacterCombat(maxMana: 20, currentMana: 5);
        await tester.pumpWidget(
          createTestWidget(initialCombat: combat, armorStrain: 6),
        );

        await castSpell(tester, '1');

        expect(combat.currentMana, 5);
        expect(
          find.text(
            'Not enough Mana: the spell needs 7 with armor strain, only 5 left',
          ),
          findsOneWidget,
        );
      });

      testWidgets('spells are offered only to characters with Mana', (
        tester,
      ) async {
        await tester.pumpWidget(createTestWidget());

        expect(find.byKey(const ValueKey('combat_spell_cost')), findsNothing);
      });

      testWidgets('armour strain is shown only to Mages', (tester) async {
        final combat = CharacterCombat(maxMana: 20, currentMana: 20);
        await tester.pumpWidget(
          createTestWidget(initialCombat: combat, armorStrain: 2),
        );
        expect(find.byKey(const ValueKey('combat_armor_strain')), findsNothing);

        await tester.pumpWidget(
          createTestWidget(
            initialCombat: combat,
            armorStrain: 2,
            showArmorStrain: true,
          ),
        );
        expect(
          find.byKey(const ValueKey('combat_armor_strain')),
          findsOneWidget,
        );
      });
    });
  });
}
