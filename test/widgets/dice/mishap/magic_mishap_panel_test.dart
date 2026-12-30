// test/widgets/dice/mishap/magic_mishap_panel_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/magic_mishap.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';
import 'package:da_roller/widgets/dice/mishap/magic_mishap_panel.dart';

// Grease: 7 Mana, TN 15, 1d6 penetrating damage.
final _grease = MagicMishap(spell: findSpellById('grease')!);

class _Harness {
  // Dice each roll lands on, in order.
  final List<List<int>> dice;

  final rolls = <DiceRoll>[];
  final spentMana = <int>[];
  final lostHealth = <int>[];
  var falls = 0;
  var closed = 0;

  _Harness(this.dice);

  Future<DiceRollResult?> roll(DiceRoll roll) async {
    rolls.add(roll);

    return DiceRollResult(roll: roll, diceResults: dice.removeAt(0));
  }
}

Future<_Harness> _pump(
  WidgetTester tester, {
  required List<List<int>> dice,
  MagicMishap? mishap,
  CharacterCombat? combat,
}) async {
  final harness = _Harness(dice);

  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: MagicMishapPanel(
            mishap: mishap ?? _grease,
            attributes: [CharacterAttribute(name: 'WILLPOWER', baseValue: 2)],
            combat:
                combat ??
                CharacterCombat(maxHealth: 30, maxMana: 30, currentMana: 20),
            onRoll: harness.roll,
            isRolling: false,
            onSpendMana: harness.spentMana.add,
            onLoseHealth: harness.lostHealth.add,
            onFall: () => harness.falls++,
            onClose: () => harness.closed++,
          ),
        ),
      ),
    ),
  );

  return harness;
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

// Dice on the roll button with the key.
int _diceOf(WidgetTester tester, String key) =>
    tester.widget<DiceRollButton>(find.byKey(ValueKey(key))).diceCount;

MagicMishapRollKind _kind(DiceRoll roll) =>
    (roll.subject! as MagicMishapRollSubject).kind;

void main() {
  group('MagicMishapPanel', () {
    testWidgets('starts with the Self-Discipline test against the TN of the '
        'spell', (tester) async {
      // 6 + 5 + 2 + 2 Willpower = 15.
      final harness = await _pump(
        tester,
        dice: [
          [6, 5, 2],
        ],
      );

      expect(find.text('Willpower (Self-Discipline), TN 15'), findsOne);
      expect(_diceOf(tester, 'magic-mishap-self-discipline'), 3);

      await _tap(tester, 'magic-mishap-self-discipline');

      final test = harness.rolls.single;
      expect(_kind(test), MagicMishapRollKind.selfDiscipline);
      expect(test.targetNumber, 15);
      expect(test.modifier, 2);
      expect(find.text('Willpower test passed: 15 against TN 15.'), findsOne);
    });

    testWidgets('a passed test lets the mage fall', (tester) async {
      final harness = await _pump(
        tester,
        dice: [
          [6, 5, 2],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      await _tap(tester, 'magic-mishap-fall');

      expect(harness.falls, 1);
      expect(harness.closed, 1);
      expect(harness.spentMana, isEmpty);
    });

    testWidgets('a passed test lets the mage pay the cost again to stay '
        'standing', (tester) async {
      final harness = await _pump(
        tester,
        dice: [
          [6, 5, 2],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      expect(find.text('Pay 7 Mana to stay standing'), findsOne);

      await _tap(tester, 'magic-mishap-avoid-fall');

      expect(harness.spentMana, [7]);
      expect(harness.closed, 1);
    });

    testWidgets('the cost of a stronger cast is paid at its power step', (
      tester,
    ) async {
      // Mana Clash: 10 Mana and 2 more a step, TN 19.
      final harness = await _pump(
        tester,
        dice: [
          [6, 6, 6],
        ],
        mishap: MagicMishap(spell: findSpellById('mana_clash')!, step: 2),
      );
      await _tap(tester, 'magic-mishap-self-discipline');
      await _tap(tester, 'magic-mishap-avoid-fall');

      expect(harness.spentMana, [14]);
    });

    testWidgets('without the Mana the mage cannot avoid the fall', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        dice: [
          [6, 5, 2],
        ],
        combat: CharacterCombat(maxMana: 30, currentMana: 5),
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      final button = tester.widget<OutlinedButton>(
        find.descendant(
          of: find.byKey(const ValueKey('magic-mishap-avoid-fall')),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(button.onPressed, isNull);
      expect(find.text('Not enough Mana: 5 of 7'), findsOne);
      expect(find.byTooltip('Not enough Mana: 5 of 7'), findsOne);
      expect(harness.closed, 0);
    });

    testWidgets('Mana Drain takes twice the cost in Mana', (tester) async {
      // 1 + 2 + 1 + 2 = 6, dragon die 1.
      final harness = await _pump(
        tester,
        dice: [
          [1, 2, 1],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      expect(
        find.byKey(const ValueKey('magic-mishap-effect-manaDrain')),
        findsOne,
      );

      await _tap(tester, 'magic-mishap-lose-mana');

      expect(harness.spentMana, [14]);
      expect(harness.closed, 1);
    });

    testWidgets('Mana Drain takes no more Mana than the mage has', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        dice: [
          [1, 2, 1],
        ],
        combat: CharacterCombat(maxMana: 30, currentMana: 9),
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      expect(
        find.text('Twice the cost is 14, but the mage has only 9.'),
        findsOne,
      );

      await _tap(tester, 'magic-mishap-lose-mana');

      expect(harness.spentMana, [9]);
    });

    testWidgets('Mana Burn takes twice the cost in Health', (tester) async {
      final harness = await _pump(
        tester,
        dice: [
          [1, 2, 2],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      await _tap(tester, 'magic-mishap-lose-health');

      expect(harness.lostHealth, [14]);
      expect(harness.closed, 1);
    });

    testWidgets('Backlash rolls the rounds without spells once, and only '
        'then lets the mishap end', (tester) async {
      final harness = await _pump(
        tester,
        dice: [
          [1, 2, 3],
          [4],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      expect(find.byKey(const ValueKey('magic-mishap-done')), findsNothing);
      expect(find.text('Backlash rounds'), findsOne);
      expect(_diceOf(tester, 'magic-mishap-roll-rounds'), 1);

      final diceRight = tester
          .getRect(find.byKey(const ValueKey('magic-mishap-roll-rounds')))
          .right;

      await _tap(tester, 'magic-mishap-roll-rounds');

      // Done stands on the right, where the dice button was.
      expect(
        tester.getRect(find.byKey(const ValueKey('magic-mishap-done'))).right,
        diceRight,
      );

      expect(_kind(harness.rolls.last), MagicMishapRollKind.backlashRounds);
      expect(find.text('Rounds without spells: 4'), findsOne);
      expect(
        find.byKey(const ValueKey('magic-mishap-roll-rounds')),
        findsNothing,
      );

      await _tap(tester, 'magic-mishap-done');
      expect(harness.closed, 1);
    });

    testWidgets('Wrong Target rolls the damage of the spell once, and only '
        'then lets the mishap end', (tester) async {
      final harness = await _pump(
        tester,
        mishap: MagicMishap(spell: findSpellById('fist_of_the_maker')!),
        dice: [
          [1, 2, 4],
          [5],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      expect(find.byKey(const ValueKey('magic-mishap-done')), findsNothing);

      await _tap(tester, 'magic-mishap-roll-effect');

      final damage = harness.rolls.last;
      expect(_kind(damage), MagicMishapRollKind.wrongTargetDamage);
      expect(damage.diceCount, 1);
      expect(
        find.byKey(const ValueKey('magic-mishap-spell-description')),
        findsOne,
      );
      expect(find.text('Damage: 5'), findsOne);
      expect(
        find.byKey(const ValueKey('magic-mishap-roll-effect')),
        findsNothing,
      );
      expect(harness.closed, 0);

      await _tap(tester, 'magic-mishap-done');
      expect(harness.closed, 1);
    });

    testWidgets('Lost in the Fade rolls the minutes of the trance once, and '
        'only then lets the mishap end', (tester) async {
      final harness = await _pump(
        tester,
        dice: [
          [1, 2, 5],
          [3, 4],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      expect(find.byKey(const ValueKey('magic-mishap-done')), findsNothing);
      expect(find.text('Trance minutes'), findsOne);
      expect(_diceOf(tester, 'magic-mishap-roll-minutes'), 2);

      await _tap(tester, 'magic-mishap-roll-minutes');

      expect(_kind(harness.rolls.last), MagicMishapRollKind.tranceMinutes);
      expect(find.text('Minutes in the trance: 7'), findsOne);
      expect(
        find.byKey(const ValueKey('magic-mishap-roll-minutes')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('magic-mishap-torment-faith')),
        findsNothing,
      );

      await _tap(tester, 'magic-mishap-done');
      expect(harness.closed, 1);
    });

    testWidgets('Torment rolls the minutes first, then a Willpower test '
        'against TN 13 for every two minutes', (tester) async {
      final harness = await _pump(
        tester,
        dice: [
          [1, 2, 6],
          // 5 minutes: 2 tests.
          [2, 3],
          [6, 6, 6],
          [5, 5, 5],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');

      expect(
        find.byKey(const ValueKey('magic-mishap-torment-faith')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('magic-mishap-done')), findsNothing);

      await _tap(tester, 'magic-mishap-roll-minutes');

      expect(find.text('Minutes in the trance: 5'), findsOne);
      expect(
        find.byKey(const ValueKey('magic-mishap-roll-minutes')),
        findsNothing,
      );
      expect(find.text('Willpower tests: 0/2'), findsOne);

      await _tap(tester, 'magic-mishap-torment-faith');

      final faith = harness.rolls.last;
      expect(_kind(faith), MagicMishapRollKind.tormentFaith);
      expect(faith.targetNumber, 13);
      expect(find.text('Willpower tests: 1/2'), findsOne);
      expect(find.text('Last test: 20 against TN 13 - Success'), findsOne);
      expect(find.byKey(const ValueKey('magic-mishap-done')), findsNothing);

      await _tap(tester, 'magic-mishap-torment-self-discipline');

      expect(
        _kind(harness.rolls.last),
        MagicMishapRollKind.tormentSelfDiscipline,
      );
      expect(find.text('Willpower tests: 2/2'), findsOne);
      expect(
        find.byKey(const ValueKey('magic-mishap-torment-faith')),
        findsNothing,
      );
      expect(harness.closed, 0);

      await _tap(tester, 'magic-mishap-done');
      expect(harness.closed, 1);
    });

    testWidgets('a failed Torment test ends the tests: the mage is '
        'possessed', (tester) async {
      await _pump(
        tester,
        dice: [
          [1, 2, 6],
          // 12 minutes: 6 tests.
          [6, 6],
          // 3 + 3 + 3 + 2 = 11, short of 13.
          [3, 3, 3],
        ],
      );
      await _tap(tester, 'magic-mishap-self-discipline');
      await _tap(tester, 'magic-mishap-roll-minutes');
      await _tap(tester, 'magic-mishap-torment-faith');

      expect(find.text('Willpower tests: 1/6'), findsOne);
      expect(find.text('Last test: 11 against TN 13 - Failure'), findsOne);
      expect(find.byKey(const ValueKey('magic-mishap-possessed')), findsOne);
      expect(
        find.byKey(const ValueKey('magic-mishap-torment-faith')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('magic-mishap-done')), findsOne);
    });
  });
}
