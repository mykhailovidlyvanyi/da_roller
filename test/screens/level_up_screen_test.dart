//test/screens/level_up_screen_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_language_source.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/screens/level_up_screen.dart';
import 'package:da_roller/services/character_language_service.dart';
import 'package:da_roller/widgets/character/common/talent_chips.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';

import '../helpers/weapon_proficiencies.dart';

void main() {
  Character warrior({int level = 1, String classId = 'warrior'}) {
    return Character(
      info: CharacterInfo(name: 'Aveline', characterClassId: classId),
      level: level,
      attributes: [
        'COMMUNICATION',
        'CONSTITUTION',
        'CUNNING',
        'DEXTERITY',
        'MAGIC',
        'PERCEPTION',
        'STRENGTH',
        'WILLPOWER',
      ].map((name) => CharacterAttribute(name: name, baseValue: 2)).toList(),
      health: CharacterHealth.starting(
        baseHealth: 30,
        constitution: 2,
        roll: 4,
      ),
      combat: CharacterCombat(maxHealth: 36, currentHealth: 36),
    );
  }

  late DiceRollController dice;
  late bool closed;
  Character? popResult;

  setUp(() {
    dice = DiceRollController(
      roller: (roll) async => [5],
      waitForPanel: () async {},
    );
    closed = false;
    popResult = null;
  });

  tearDown(() => dice.dispose());

  Future<void> openScreen(WidgetTester tester, Character character) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                popResult = await Navigator.of(context).push<Character>(
                  MaterialPageRoute(
                    builder: (_) => LevelUpScreen(
                      character: character,
                      diceController: dice,
                    ),
                  ),
                );
                closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  ButtonStyleButton button(WidgetTester tester, String text) {
    return tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text(text),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
  }

  Future<void> rollHealth(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(DiceRollButton).first);
    await tester.pump();
    await tester.tap(find.byType(DiceRollButton).first);
    await tester.pump();
    await tester.pump();
  }

  Future<void> pickFocus(WidgetTester tester, String focusId) async {
    final option = find.byKey(ValueKey('level-up-focus-$focusId'));

    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pump();
  }

  Future<void> openFocusTab(WidgetTester tester, String tab) async {
    await tester.ensureVisible(find.text(tab));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tab));
    await tester.pumpAndSettle();
  }

  // The focus of the attribute of the level, as the tests pick it.
  String focusOf(String attribute) {
    return switch (attribute) {
      'STRENGTH' => 'strength_climbing',
      'CUNNING' => 'cunning_heraldry',
      _ => throw ArgumentError(attribute),
    };
  }

  // Takes the first option of every class power of the level.
  Future<void> chooseClassPowers(WidgetTester tester) async {
    final focusChips = find.byWidgetPredicate(
      (widget) => widget is FilterChip && widget.onSelected != null,
    );
    final chosenChips = find.byWidgetPredicate(
      (widget) =>
          widget is FilterChip && widget.selected && widget.onSelected != null,
    );

    if (focusChips.evaluate().isNotEmpty && chosenChips.evaluate().isEmpty) {
      await tester.ensureVisible(focusChips.first);
      await tester.pumpAndSettle();
      await tester.tap(focusChips.first);
      await tester.pump();
    }

    while (true) {
      final buttons = find.byWidgetPredicate((widget) {
        final key = widget.key;

        return key is ValueKey<String> &&
            key.value.startsWith('level-up-choose-');
      });

      if (buttons.evaluate().isEmpty) return;

      await tester.ensureVisible(buttons.first);
      await tester.tap(buttons.first);
      await tester.pumpAndSettle();

      // A spell is viewed in its own dialog, then chosen.
      final chooseSpell = find.byKey(const ValueKey('level-up-spell-choose'));

      if (chooseSpell.evaluate().isNotEmpty) {
        await tester.tap(
          find.byWidgetPredicate((widget) {
            final key = widget.key;

            return widget is ListTile &&
                key is ValueKey<String> &&
                key.value.startsWith('spell_option_');
          }).first,
        );
        await tester.pump();
        await tester.tap(chooseSpell);
        await tester.pumpAndSettle();
        continue;
      }

      await tester.tap(
        find
            .descendant(
              of: find.byType(AlertDialog),
              // A list row or a talent chip.
              matching: find.byWidgetPredicate((widget) {
                final key = widget.key;

                return key is ValueKey<String> &&
                    key.value.startsWith('level-up-option-');
              }),
            )
            .first,
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> chooseAndRoll(WidgetTester tester, String attribute) async {
    await tester.ensureVisible(
      find.byKey(ValueKey('level-up-spend-$attribute')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('level-up-spend-$attribute')));
    await tester.pump();
    await pickFocus(tester, focusOf(attribute));
    await chooseClassPowers(tester);
    await rollHealth(tester);
  }

  String advancePoints(WidgetTester tester) {
    return tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('level-up-advance-points')),
            matching: find.byType(Text),
          ),
        )
        .data!;
  }

  testWidgets('greets the player with the new level', (tester) async {
    await openScreen(tester, warrior());

    expect(
      find.text('Congratulations! Aveline reaches level 2'),
      findsOneWidget,
    );
    expect(find.text('Even level: add 1 to a primary attribute.'), findsOne);
    expect(
      find.byKey(const ValueKey('level-up-spend-STRENGTH')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('level-up-spend-CUNNING')), findsNothing);
  });

  testWidgets('Level up stays disabled until every choice is made', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    expect(button(tester, 'Level up').onPressed, isNull);
    expect(button(tester, 'Level up once more').onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('level-up-spend-STRENGTH')));
    await tester.pump();

    expect(button(tester, 'Level up').onPressed, isNull);

    await rollHealth(tester);

    expect(button(tester, 'Level up').onPressed, isNull);

    await pickFocus(tester, 'strength_climbing');

    expect(button(tester, 'Level up').onPressed, isNull);

    await chooseClassPowers(tester);

    expect(find.text('+7 Health.'), findsOneWidget);
    expect(button(tester, 'Level up').onPressed, isNotNull);
    expect(button(tester, 'Level up once more').onPressed, isNotNull);
  });

  testWidgets('Level up returns the raised character', (tester) async {
    await openScreen(tester, warrior());

    await chooseAndRoll(tester, 'STRENGTH');

    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    expect(closed, isTrue);
    expect(popResult!.level, 2);
    expect(popResult!.combat.maxHealth, 43);
    expect(find.byType(LevelUpScreen), findsNothing);
  });

  testWidgets('Back on the first level leaves without a change', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    await chooseAndRoll(tester, 'STRENGTH');

    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();

    expect(closed, isTrue);
    expect(popResult, isNull);
  });

  testWidgets('Level up once more shows the next level without saving', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    await chooseAndRoll(tester, 'STRENGTH');

    await tester.tap(find.text('Level up once more'));
    await tester.pump();

    expect(closed, isFalse);
    expect(
      find.text('Congratulations! Aveline reaches level 3'),
      findsOneWidget,
    );
    expect(find.text('Odd level: add 1 to a secondary attribute.'), findsOne);
    expect(button(tester, 'Level up').onPressed, isNull);
  });

  testWidgets('Back returns to the previous level with its choices', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    await chooseAndRoll(tester, 'STRENGTH');
    await tester.tap(find.text('Level up once more'));
    await tester.pump();

    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();

    expect(closed, isFalse);
    expect(
      find.text('Congratulations! Aveline reaches level 2'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('level-up-unspend-STRENGTH')),
      findsOneWidget,
    );
    expect(find.text('+7 Health.'), findsOneWidget);
    expect(button(tester, 'Level up').onPressed, isNotNull);

    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();

    expect(closed, isTrue);
    expect(popResult, isNull);
  });

  testWidgets('Level up after once more saves every level', (tester) async {
    await openScreen(tester, warrior());

    await chooseAndRoll(tester, 'STRENGTH');
    await tester.tap(find.text('Level up once more'));
    await tester.pump();

    await chooseAndRoll(tester, 'CUNNING');
    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    expect(popResult!.level, 3);
    // Constitution 2 + roll 5 at both levels.
    expect(popResult!.combat.maxHealth, 50);
    expect(
      popResult!.attributes
          .firstWhere((attribute) => attribute.name == 'CUNNING')
          .bonuses,
      {'level_3': 1},
    );
  });

  testWidgets('damage that comes between two levels stays', (tester) async {
    Future<int> raise({int damage = 0}) async {
      final hero = warrior();
      hero.combat.currentHealth = 20;
      await openScreen(tester, hero);
      await chooseAndRoll(tester, 'STRENGTH');
      await tester.tap(find.text('Level up once more'));
      await tester.pumpAndSettle();
      hero.combat.takeDamage(damage);
      await chooseAndRoll(tester, 'CUNNING');
      await tester.tap(find.text('Level up'));
      await tester.pumpAndSettle();
      return popResult!.combat.currentHealth;
    }

    final unhurt = await raise();
    expect(await raise(damage: 8), unhurt - 8);
  });

  testWidgets('needs no Health roll after level 10', (tester) async {
    await openScreen(tester, warrior(level: 10));

    expect(
      find.text(
        'At levels 11-20 Health grows by Constitution only. +2 Health.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('level-up-spend-CUNNING')));
    await tester.pump();
    await pickFocus(tester, 'cunning_military_lore');
    await chooseClassPowers(tester);

    expect(button(tester, 'Level up').onPressed, isNotNull);
  });

  testWidgets('hides Level up once more at the last level', (tester) async {
    await openScreen(tester, warrior(level: 19));

    expect(find.text('Level up once more'), findsNothing);
  });

  testWidgets('shows the progress of every attribute toward its next rating', (
    tester,
  ) async {
    final character = warrior();
    final attributes = character.attributes.map((attribute) {
      return switch (attribute.name) {
        'STRENGTH' => attribute.copyWith(baseValue: 6),
        'CONSTITUTION' => attribute.copyWith(baseValue: 10, advanceProgress: 2),
        _ => attribute,
      };
    }).toList();

    await openScreen(tester, character.copyWith(attributes: attributes));

    expect(
      find.text('Dexterity 2 (0/1 points to increase to 3)'),
      findsOneWidget,
    );
    expect(
      find.text('Strength 6 (0/2 points to increase to 7)'),
      findsOneWidget,
    );
    expect(
      find.text('Constitution 10 (2/3 points to increase to 11)'),
      findsOneWidget,
    );
  });

  testWidgets('spending the point moves it from the box to the attribute', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    expect(advancePoints(tester), '1');

    await tester.tap(find.byKey(const ValueKey('level-up-spend-STRENGTH')));
    await tester.pump();

    expect(advancePoints(tester), '0');
    expect(
      find.text('Strength 2 (1/1 points to increase to 3)'),
      findsOneWidget,
    );
    expect(find.text('Strength grows to 3.'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const ValueKey('level-up-spend-DEXTERITY')),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('level-up-unspend-STRENGTH')));
    await tester.pump();

    expect(advancePoints(tester), '1');
    expect(
      find.text('Strength 2 (0/1 points to increase to 3)'),
      findsOneWidget,
    );
  });

  testWidgets('a point short of the cost keeps the rating', (tester) async {
    final character = warrior();
    final attributes = character.attributes.map((attribute) {
      return attribute.name == 'STRENGTH'
          ? attribute.copyWith(baseValue: 6)
          : attribute;
    }).toList();

    await openScreen(tester, character.copyWith(attributes: attributes));
    await chooseAndRoll(tester, 'STRENGTH');

    expect(find.text('The point goes to Strength.'), findsOneWidget);

    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    final strength = popResult!.attributes.firstWhere(
      (attribute) => attribute.name == 'STRENGTH',
    );
    expect(strength.value, 6);
    expect(strength.advanceProgress, 1);
  });

  testWidgets('points left over stay on the attribute, also when the point is '
      'returned first', (tester) async {
    final character = warrior();
    await openScreen(
      tester,
      character.copyWith(
        attributes: [
          for (final attribute in character.attributes)
            attribute.name == 'STRENGTH'
                ? attribute.copyWith(baseValue: 4, advanceProgress: 1)
                : attribute,
        ],
      ),
    );
    final before = find.text('Strength 4 (1/1 points to increase to 5)');
    expect(before, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('level-up-spend-STRENGTH')));
    await tester.pump();
    expect(
      find.text('Strength 4 (2/1 points to increase to 5)'),
      findsOneWidget,
    );
    expect(find.text('Strength grows to 5.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('level-up-unspend-STRENGTH')));
    await tester.pump();
    expect(before, findsOneWidget);

    await chooseAndRoll(tester, 'STRENGTH');
    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();
    final strength = popResult!.attributes.firstWhere(
      (attribute) => attribute.name == 'STRENGTH',
    );
    expect((strength.value, strength.advanceProgress), (5, 1));
  });

  testWidgets('Back to the previous level flashes the dropped advance red', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    await chooseAndRoll(tester, 'STRENGTH');
    await tester.tap(find.text('Level up once more'));
    await tester.pump();
    await chooseAndRoll(tester, 'CUNNING');
    await tester.pumpAndSettle();

    await tester.tap(find.text('BACK'));
    await tester.pump();

    final cunningValue = tester.widget<AnimatedDefaultTextStyle>(
      find
          .descendant(
            of: find.byKey(const ValueKey('CUNNING')),
            matching: find.byType(AnimatedDefaultTextStyle),
          )
          .first,
    );

    expect(cunningValue.style.color, Colors.redAccent);

    await tester.pumpAndSettle();
  });

  testWidgets('shows the full Health before and after the roll', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    expect(find.text('Full Health: 36 + ? = ?'), findsOneWidget);

    await chooseAndRoll(tester, 'STRENGTH');

    expect(find.text('Full Health: 36 + 7 = 43'), findsOneWidget);
  });

  testWidgets('shows the full Health after level 10 without a roll', (
    tester,
  ) async {
    await openScreen(tester, warrior(level: 10));

    expect(find.text('Full Health: 36 + 2 = 38'), findsOneWidget);
  });

  testWidgets('shows the full Mana for a class with Mana', (tester) async {
    final character = warrior().copyWith(
      info: const CharacterInfo(name: 'Merrill', characterClassId: 'mage'),
      mana: CharacterMana.starting(baseMana: 10, magic: 2, roll: 3),
      combat: CharacterCombat(
        maxHealth: 36,
        currentHealth: 36,
        maxMana: 15,
        currentMana: 15,
      ),
    );

    await openScreen(tester, character);

    expect(find.text('Full Mana: 15 + ? = ?'), findsOneWidget);

    await tester.ensureVisible(find.byType(DiceRollButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DiceRollButton).last);
    await tester.pump();
    await tester.pump();

    // Magic 2 + roll 5.
    expect(find.text('Full Mana: 15 + 7 = 22'), findsOneWidget);
  });

  testWidgets('offers the focuses of the attributes of the level', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    expect(
      find.text('Even level: take a focus of a primary attribute.'),
      findsWidgets,
    );
    expect(find.text('Upgrade an existing focus'), findsNothing);
    expect(
      find.byKey(const ValueKey('level-up-focus-constitution_drinking')),
      findsOne,
    );

    await pickFocus(tester, 'constitution_drinking');

    expect(find.text('New focus: Constitution (Drinking) +2.'), findsOne);
    expect(
      find.byKey(const ValueKey('level-up-focus-constitution_drinking')),
      findsOne,
    );
    expect(
      find.byKey(const ValueKey('level-up-focus-cunning_military_lore')),
      findsNothing,
    );
  });

  testWidgets('the focus is saved with the level and returned on Back', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    await chooseAndRoll(tester, 'STRENGTH');

    expect(find.text('New focus: Strength (Climbing) +2.'), findsOne);

    await tester.tap(find.text('Level up once more'));
    await tester.pump();
    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();

    expect(find.text('New focus: Strength (Climbing) +2.'), findsOne);

    // A tap on the chosen focus returns it.
    await pickFocus(tester, 'strength_climbing');

    expect(
      find.text('Even level: take a focus of a primary attribute.'),
      findsWidgets,
    );
    expect(button(tester, 'Level up').onPressed, isNull);

    await pickFocus(tester, 'strength_climbing');
    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    final strength = popResult!.attributes.firstWhere(
      (attribute) => attribute.name == 'STRENGTH',
    );
    expect(strength.focuses.single.focusId, 'strength_climbing');
    expect(strength.focuses.single.source.id, 'level_2');
  });

  testWidgets('from level 11 offers to improve a focus to +3', (tester) async {
    final character = warrior(level: 10);

    await openScreen(
      tester,
      character.copyWith(
        attributes: character.attributes.map((attribute) {
          return attribute.name == 'CUNNING'
              ? attribute.copyWith(
                  focuses: [
                    CharacterFocusAssignment.manual('cunning_military_lore'),
                  ],
                )
              : attribute;
        }).toList(),
      ),
    );

    // The New Focus tab comes first; the rule names both choices.
    const rule =
        'Odd level: take or improve an existing focus of a secondary '
        'attribute.';

    expect(find.text(rule), findsWidgets);
    expect(
      find.byKey(const ValueKey('level-up-focus-cunning_heraldry')),
      findsOne,
    );
    expect(
      find.byKey(const ValueKey('level-up-focus-cunning_military_lore')),
      findsNothing,
    );

    await openFocusTab(tester, 'Improve Focus');

    expect(find.text(rule), findsWidgets);
    expect(
      find.byKey(const ValueKey('level-up-focus-cunning_heraldry')),
      findsNothing,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('level-up-spend-CUNNING')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('level-up-spend-CUNNING')));
    await tester.pump();
    await pickFocus(tester, 'cunning_military_lore');
    await chooseClassPowers(tester);

    expect(find.text('Cunning (Military Lore) improves to +3.'), findsOne);

    // A new focus on the other tab replaces the improvement.
    await openFocusTab(tester, 'New Focus');
    await pickFocus(tester, 'cunning_heraldry');

    expect(find.text('New focus: Cunning (Heraldry) +2.'), findsOne);

    await openFocusTab(tester, 'Improve Focus');
    await pickFocus(tester, 'cunning_military_lore');

    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    final cunning = popResult!.attributes.firstWhere(
      (attribute) => attribute.name == 'CUNNING',
    );
    expect(cunning.focuses.single.bonus, 3);
  });

  testWidgets('the level focus leaves out the class focus taken', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    expect(find.text('Class powers'), findsOne);
    expect(find.text('New Focus'), findsOne);

    final classChip = find.byKey(
      const ValueKey('level-up-option-strength_climbing'),
    );

    expect(
      find.byKey(const ValueKey('level-up-option-cunning_military_lore')),
      findsOne,
    );
    expect(
      find.byKey(const ValueKey('level-up-option-dexterity_riding')),
      findsOne,
    );

    await tester.ensureVisible(classChip);
    await tester.pumpAndSettle();
    await tester.tap(classChip);
    await tester.pump();

    expect(find.text('Chosen: Strength (Climbing).'), findsOne);
    expect(tester.widget<FilterChip>(classChip).selected, isTrue);
    expect(
      find.byKey(const ValueKey('level-up-focus-strength_climbing')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('level-up-focus-strength_jumping')),
      findsOne,
    );

    // Returned, the class focus goes back to the level table.
    await tester.tap(classChip);
    await tester.pump();
    await pickFocus(tester, 'strength_climbing');

    expect(tester.widget<FilterChip>(classChip).onSelected, isNull);
  });

  testWidgets('the talent popup offers the talents as chips', (tester) async {
    await openScreen(
      tester,
      warrior(level: 2).copyWith(
        talents: const [
          CharacterTalent(
            talentId: 'armor_training',
            level: TalentLevel.novice,
            source: CharacterTalentSource(
              type: CharacterTalentSourceType.classPower,
              id: 'warrior',
            ),
          ),
        ],
      ),
    );

    final choose = find.byKey(
      const ValueKey('level-up-choose-warrior_level_3_talent'),
    );
    await tester.ensureVisible(choose);
    await tester.tap(choose);
    await tester.pumpAndSettle();

    final chips = tester.widget<TalentChips>(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TalentChips),
      ),
    );

    expect(chips.gainableLevels['armor_training'], TalentLevel.expert);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('level-up-option-armor_training')),
        matching: find.widgetWithText(ActionChip, 'Armor Training: Expert'),
      ),
      findsOne,
    );
  });

  testWidgets('a new talent goes to the character', (tester) async {
    await openScreen(tester, warrior(level: 2));

    await tester.tap(find.byKey(const ValueKey('level-up-spend-CUNNING')));
    await tester.pump();
    await pickFocus(tester, 'cunning_heraldry');
    await rollHealth(tester);

    expect(button(tester, 'Level up').onPressed, isNull);

    await tester.ensureVisible(
      find.byKey(const ValueKey('level-up-choose-warrior_level_3_talent')),
    );
    await tester.tap(
      find.byKey(const ValueKey('level-up-choose-warrior_level_3_talent')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('level-up-option-armor_training')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chosen: Armor Training: Novice.'), findsOne);

    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    expect(popResult!.talents.single.talentId, 'armor_training');
  });

  testWidgets('Linguistics gives the language chosen for it', (tester) async {
    await openScreen(
      tester,
      CharacterLanguageService.addLanguage(
        warrior(level: 2),
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.background,
          id: 'test',
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('level-up-spend-CUNNING')));
    await tester.pump();
    await pickFocus(tester, 'cunning_heraldry');
    await rollHealth(tester);

    Finder language(String id) => find.byKey(ValueKey('talent-language-$id'));
    final choose = find.byKey(
      const ValueKey('level-up-choose-warrior_level_3_talent'),
    );

    Future<void> chooseLinguistics() async {
      await tester.ensureVisible(choose);
      await tester.pumpAndSettle();
      await tester.tap(choose);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('level-up-option-linguistics')),
      );
      await tester.pumpAndSettle();
    }

    Future<void> chooseLanguage(String id) async {
      await tester.ensureVisible(language(id));
      await tester.pumpAndSettle();
      await tester.tap(language(id));
      await tester.pumpAndSettle();
    }

    await chooseLinguistics();

    expect(button(tester, 'Level up').onPressed, isNull);
    expect(find.text('Still to do: choose a language.'), findsOne);
    expect(tester.widget<FilterChip>(language('elven')).onSelected, isNull);

    await chooseLanguage('qunlat');
    expect(button(tester, 'Level up').onPressed, isNotNull);

    // Returning the talent returns its language.
    final giveBack = find.byKey(
      const ValueKey('level-up-return-warrior_level_3_talent'),
    );
    await tester.ensureVisible(giveBack);
    await tester.pumpAndSettle();
    await tester.tap(giveBack);
    await tester.pumpAndSettle();
    await chooseLinguistics();
    expect(button(tester, 'Level up').onPressed, isNull);

    await chooseLanguage('ander');
    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    expect(popResult!.languages.map((language) => language.languageId), [
      'elven',
      'ander',
    ]);
  });

  testWidgets('Intrigue keeps the focus chosen to reroll tests with', (
    tester,
  ) async {
    await openScreen(tester, warrior(level: 2));

    await tester.tap(find.byKey(const ValueKey('level-up-spend-CUNNING')));
    await tester.pump();
    await pickFocus(tester, 'cunning_heraldry');
    await rollHealth(tester);

    Future<void> tapKey(String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    const deception = 'talent-focus-communication_deception';
    const etiquette = 'talent-focus-communication_etiquette';

    await tapKey('level-up-choose-warrior_level_3_talent');
    await tapKey('level-up-option-intrigue');
    expect(button(tester, 'Level up').onPressed, isNull);
    expect(find.text('Still to do: Intrigue: choose a focus.'), findsOne);

    await tapKey(deception);
    expect(button(tester, 'Level up').onPressed, isNotNull);

    // Returning the talent returns its focus.
    await tapKey('level-up-return-warrior_level_3_talent');
    await tapKey('level-up-choose-warrior_level_3_talent');
    await tapKey('level-up-option-intrigue');
    expect(button(tester, 'Level up').onPressed, isNull);

    await tapKey(etiquette);
    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    expect(popResult!.talentFocusIds, {
      'intrigue': ['communication_etiquette'],
    });
  });

  testWidgets('a rogue gets the stunt bonus of level 2', (tester) async {
    await openScreen(tester, warrior(classId: 'rogue'));

    expect(find.text('Stunt Bonus: Pierce Armor'), findsOne);
    expect(
      find.textContaining('Pierce Armor stunt for 1 stunt point'),
      findsOne,
    );
  });

  testWidgets('a mage gets a new spell at level 2', (tester) async {
    await openScreen(tester, warrior(classId: 'mage'));

    expect(find.text('New Spell'), findsOne);
    expect(find.text('You learn a new spell.'), findsOne);
  });

  group('new spell', () {
    final chooseButton = find.byKey(
      const ValueKey('level-up-choose-mage_level_2_spell'),
    );
    final dialogChoose = find.byKey(const ValueKey('level-up-spell-choose'));

    Character mage() {
      return warrior().copyWith(
        info: const CharacterInfo(name: 'Merrill', characterClassId: 'mage'),
        spellIds: const ['heal', 'shock', 'arcane_bolt'],
        mana: CharacterMana.starting(baseMana: 10, magic: 2, roll: 3),
        combat: CharacterCombat(
          maxHealth: 36,
          currentHealth: 36,
          maxMana: 15,
          currentMana: 15,
        ),
      );
    }

    Future<void> openSpellDialog(WidgetTester tester) async {
      await openScreen(tester, mage());
      await tester.ensureVisible(chooseButton);
      await tester.pumpAndSettle();
      await tester.tap(chooseButton);
      await tester.pumpAndSettle();
    }

    Future<void> viewSpell(WidgetTester tester, String spellId) async {
      final option = find.byKey(ValueKey('spell_option_$spellId'));

      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pump();
    }

    testWidgets('offers spells whose prerequisite is in the grimoire', (
      tester,
    ) async {
      await openSpellDialog(tester);

      expect(find.byKey(const ValueKey('spell_option_rejuvenate')), findsOne);
      expect(find.byKey(const ValueKey('spell_option_lightning')), findsOne);
    });

    testWidgets(
      'unfolds only the next level under the spells in the grimoire',
      (tester) async {
        await openSpellDialog(tester);

        expect(
          find.byKey(const ValueKey('spell_option_mass_rejuvenation')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('spell_option_horror')), findsNothing);
      },
    );

    testWidgets('shows the spells in the grimoire greyed out', (tester) async {
      await openSpellDialog(tester);

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('spell_option_heal')),
          matching: find.text('Already in the grimoire'),
        ),
        findsOne,
      );

      await viewSpell(tester, 'heal');

      expect(tester.widget<ButtonStyleButton>(dialogChoose).onPressed, isNull);
    });

    testWidgets('the chosen spell goes to the grimoire', (tester) async {
      await openSpellDialog(tester);
      await viewSpell(tester, 'lightning');
      await tester.tap(dialogChoose);
      await tester.pumpAndSettle();

      expect(find.text('Chosen: Lightning.'), findsOne);

      // The mage's even level takes a primary attribute: Cunning.
      await chooseAndRoll(tester, 'CUNNING');
      await tester.ensureVisible(find.byType(DiceRollButton).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DiceRollButton).last);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Level up'));
      await tester.pumpAndSettle();

      expect(popResult!.spellIds, [
        'heal',
        'shock',
        'arcane_bolt',
        'lightning',
      ]);
    });

    testWidgets('Level up waits for the spell', (tester) async {
      await openScreen(tester, mage());

      expect(find.byKey(const ValueKey('level-up-still-to-do')), findsOne);
      expect(button(tester, 'Level up').onPressed, isNull);
    });
  });

  testWidgets('the talent popup shows the unavailable talents switched off', (
    tester,
  ) async {
    await openScreen(tester, warrior(level: 2));

    final choose = find.byKey(
      const ValueKey('level-up-choose-warrior_level_3_talent'),
    );
    await tester.ensureVisible(choose);
    await tester.tap(choose);
    await tester.pumpAndSettle();

    ActionChip chip(String talentId) => tester.widget<ActionChip>(
      find.descendant(
        of: find.byKey(ValueKey('level-up-option-$talentId')),
        matching: find.byType(ActionChip),
      ),
    );

    expect(find.text('Unavailable'), findsOne);
    expect(chip('armor_training').onPressed, isNotNull);
    // Needs Perception 3.
    expect(chip('observation').onPressed, isNull);
    expect(find.text('Observation: Novice'), findsOne);
  });

  testWidgets('a rogue new talent offers the rogue talents', (tester) async {
    await openScreen(tester, warrior(level: 2, classId: 'rogue'));

    await tester.tap(find.byKey(const ValueKey('level-up-spend-CUNNING')));
    await tester.pump();
    await pickFocus(tester, 'cunning_heraldry');
    await rollHealth(tester);

    await tester.ensureVisible(
      find.byKey(const ValueKey('level-up-choose-rogue_level_3_talent')),
    );
    await tester.tap(
      find.byKey(const ValueKey('level-up-choose-rogue_level_3_talent')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('level-up-option-armor_training')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('level-up-option-scouting')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    expect(popResult!.talents.single.talentId, 'scouting');
  });

  testWidgets('a specialization is shown as a placeholder', (tester) async {
    await openScreen(tester, warrior(level: 5));

    expect(find.text('New Specialization'), findsOne);
    expect(
      find.text(
        'Specializations are not supported yet, '
        'so this power gives nothing for now.',
      ),
      findsOne,
    );

    await chooseAndRoll(tester, 'STRENGTH');

    expect(button(tester, 'Level up').onPressed, isNotNull);
  });

  testWidgets('Back opens the Improve Focus tab of an improvement', (
    tester,
  ) async {
    final character = warrior(level: 10);

    await openScreen(
      tester,
      character.copyWith(
        attributes: character.attributes.map((attribute) {
          return attribute.name == 'CUNNING'
              ? attribute.copyWith(
                  focuses: [
                    CharacterFocusAssignment.manual('cunning_military_lore'),
                  ],
                )
              : attribute;
        }).toList(),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('level-up-spend-CUNNING')));
    await tester.pump();
    await openFocusTab(tester, 'Improve Focus');
    await pickFocus(tester, 'cunning_military_lore');
    await chooseClassPowers(tester);
    await tester.tap(find.text('Level up once more'));
    await tester.pumpAndSettle();

    // Level 12 starts on the New Focus tab.
    expect(
      find.text('Even level: take a focus of a primary attribute.'),
      findsWidgets,
    );

    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();

    expect(find.text('Cunning (Military Lore) improves to +3.'), findsOne);
    expect(
      find.byKey(const ValueKey('level-up-focus-cunning_military_lore')),
      findsOne,
    );
  });

  testWidgets('a new weapon group is chosen with chips', (tester) async {
    await openScreen(
      tester,
      warrior(
        level: 3,
      ).copyWith(weaponProficiencies: proficienciesOf([WeaponGroup.brawling])),
    );

    final brawling = find.byKey(const ValueKey('level-up-option-brawling'));
    final axes = find.byKey(const ValueKey('level-up-option-axes'));

    expect(tester.widget<FilterChip>(brawling).onSelected, isNull);
    expect(tester.widget<FilterChip>(brawling).selected, isTrue);
    expect(
      find.ancestor(
        of: brawling,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Tooltip &&
              widget.message == 'You already know this weapon group.',
        ),
      ),
      findsOne,
    );

    await tester.ensureVisible(axes);
    await tester.pumpAndSettle();
    await tester.tap(axes);
    await tester.pump();

    expect(find.text('Chosen: Axes.'), findsOne);
    expect(tester.widget<FilterChip>(axes).selected, isTrue);

    await chooseAndRoll(tester, 'STRENGTH');
    await tester.tap(find.text('Level up'));
    await tester.pumpAndSettle();

    expect(popResult!.weaponGroups, [WeaponGroup.brawling, WeaponGroup.axes]);
  });

  // The color of a focus name on the attributes panel.
  Color? focusColor(WidgetTester tester, String attribute, String focus) {
    return tester
        .widget<AnimatedDefaultTextStyle>(
          find
              .ancestor(
                of: find.descendant(
                  of: find.byKey(ValueKey(attribute)),
                  matching: find.text(focus),
                ),
                matching: find.byType(AnimatedDefaultTextStyle),
              )
              .first,
        )
        .style
        .color;
  }

  testWidgets('an improved focus flashes green, its return red', (
    tester,
  ) async {
    final character = warrior(level: 10);

    await openScreen(
      tester,
      character.copyWith(
        attributes: character.attributes.map((attribute) {
          return attribute.name == 'CUNNING'
              ? attribute.copyWith(
                  focuses: [
                    CharacterFocusAssignment.manual('cunning_military_lore'),
                  ],
                )
              : attribute;
        }).toList(),
      ),
    );

    await openFocusTab(tester, 'Improve Focus');
    await pickFocus(tester, 'cunning_military_lore');

    expect(focusColor(tester, 'CUNNING', 'Military Lore'), Colors.greenAccent);

    await tester.pumpAndSettle(const Duration(seconds: 2));

    // A tap on the chosen focus takes the improvement back.
    await pickFocus(tester, 'cunning_military_lore');

    expect(focusColor(tester, 'CUNNING', 'Military Lore'), Colors.redAccent);

    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  // The message of the tooltip around the widget found.
  String? tooltipOf(WidgetTester tester, Finder finder) {
    final tooltips = find.ancestor(of: finder, matching: find.byType(Tooltip));

    if (tooltips.evaluate().isEmpty) return null;

    return tester.widget<Tooltip>(tooltips.first).message;
  }

  testWidgets('tells what is still to do before Level up', (tester) async {
    await openScreen(tester, warrior());

    const stillToDo =
        'Still to do: spend the advance point, choose a focus, '
        'choose New Focus, roll Health.';

    expect(find.text(stillToDo), findsOne);
    expect(tooltipOf(tester, find.text('Level up')), stillToDo);
    expect(tooltipOf(tester, find.text('Level up once more')), stillToDo);

    await chooseAndRoll(tester, 'STRENGTH');

    expect(find.byKey(const ValueKey('level-up-still-to-do')), findsNothing);
    expect(tooltipOf(tester, find.text('Level up')), isNull);
  });

  testWidgets('a disabled Spend tells why', (tester) async {
    await openScreen(tester, warrior());

    await tester.tap(find.byKey(const ValueKey('level-up-spend-STRENGTH')));
    await tester.pump();

    expect(
      tooltipOf(tester, find.byKey(const ValueKey('level-up-spend-DEXTERITY'))),
      'The point already goes to Strength. Return it to spend it elsewhere',
    );
    expect(
      tooltipOf(
        tester,
        find.byKey(const ValueKey('level-up-unspend-STRENGTH')),
      ),
      isNull,
    );
  });

  testWidgets('a Spend at the top rating tells why', (tester) async {
    final character = warrior();

    await openScreen(
      tester,
      character.copyWith(
        attributes: character.attributes.map((attribute) {
          return attribute.name == 'STRENGTH'
              ? attribute.copyWith(baseValue: 12)
              : attribute;
        }).toList(),
      ),
    );

    expect(
      tooltipOf(tester, find.byKey(const ValueKey('level-up-spend-STRENGTH'))),
      'Strength cannot be raised further',
    );
  });

  testWidgets('a class focus taken as the level focus tells why', (
    tester,
  ) async {
    await openScreen(tester, warrior());

    await pickFocus(tester, 'strength_climbing');

    final chip = find.byKey(
      const ValueKey('level-up-option-strength_climbing'),
    );

    expect(tester.widget<FilterChip>(chip).selected, isTrue);
    expect(tester.widget<FilterChip>(chip).onSelected, isNull);
    expect(tooltipOf(tester, chip), 'Already taken as the focus of the level');
  });

  testWidgets('a class focus the character has tells why', (tester) async {
    final character = warrior();

    await openScreen(
      tester,
      character.copyWith(
        attributes: character.attributes.map((attribute) {
          return attribute.name == 'DEXTERITY'
              ? attribute.copyWith(
                  focuses: [
                    CharacterFocusAssignment.manual('dexterity_riding'),
                  ],
                )
              : attribute;
        }).toList(),
      ),
    );

    final chip = find.byKey(const ValueKey('level-up-option-dexterity_riding'));

    expect(tester.widget<FilterChip>(chip).selected, isTrue);
    expect(tooltipOf(tester, chip), 'You already have this focus');
  });
}
