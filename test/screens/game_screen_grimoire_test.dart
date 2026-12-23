// test/screens/game_screen_grimoire_test.dart

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

// The grimoire on the screen of a player: the search, the casts made in it and
// the dice panel above it.
void main() {
  late Character latest;
  late List<DiceRoll> rolls;
  late List<int> dice;

  setUp(() {
    rolls = [];
    dice = [4, 5, 6];
  });

  final panel = find.byKey(const ValueKey('grimoire-panel'));
  Finder byKey(String key) => find.byKey(ValueKey(key));
  Finder option(String spellId) => byKey('spell_option_$spellId');

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(byKey(key));
    await tester.pumpAndSettle();
  }

  Future<void> openGrimoire(
    WidgetTester tester,
    List<String> spellIds, {
    int mana = 30,
    Locale? locale,
    Size size = const Size(1600, 1200),
    String openWith = 'actions-open-grimoire',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    latest = Character(
      info: const CharacterInfo(name: 'Lorrahn', characterClassId: 'mage'),
      spellIds: spellIds,
      combat: CharacterCombat(
        maxMana: 30,
        currentMana: mana,
        isInEncounter: true,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: GameScreen(
          character: latest,
          onCharacterChanged: (character) => latest = character,
          onBackToCharacters: () {},
          diceRoller: (roll) async {
            rolls.add(roll);
            return dice.take(roll.diceCount).toList();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, openWith);
  }

  testWidgets('shows the known spells unfolded as a tree', (tester) async {
    await openGrimoire(tester, ['rejuvenate', 'shock', 'heal']);

    double top(String spellId) => tester.getTopLeft(option(spellId)).dy;

    // Rejuvenate sits right under Heal, the spell it needs.
    expect(top('heal'), lessThan(top('rejuvenate')));
    expect(top('rejuvenate'), lessThan(top('shock')));
  });

  testWidgets('a cast spends the Mana and the major action and leaves the '
      'grimoire open under the dice panel', (tester) async {
    await openGrimoire(tester, ['lightning']);

    await tap(tester, 'grimoire-cast-lightning');

    expect(rolls.single.type, DiceRollType.spellcasting);
    expect(latest.combat.currentMana, 24);
    expect(latest.combat.majorActionsUsed, 1);
    expect(panel, findsOne);
    expect(
      tester.getBottomLeft(panel).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(DicePanel)).dy),
    );
    // The dice panel takes taps, so nothing dims or covers it.
    expect(find.byTooltip('Roll history').hitTestable(), findsOne);
  });

  testWidgets('a spell cast for longer than an action takes only the Mana', (
    tester,
  ) async {
    await openGrimoire(tester, ['rock_armor']);

    await tap(tester, 'grimoire-strengthen-rock_armor');
    await tap(tester, 'grimoire-cast-rock_armor');

    expect(latest.combat.currentMana, 26);
    expect(latest.combat.majorActionsUsed, 0);
    expect(latest.combat.spells.single.step, 1);
  });

  testWidgets('a cast button is grey but works when the action is used', (
    tester,
  ) async {
    await openGrimoire(tester, ['lightning']);

    Color? color() => tester
        .widget<OutlinedButton>(byKey('grimoire-cast-lightning'))
        .style!
        .foregroundColor!
        .resolve({});

    expect(color(), AppColors.mana);

    await tap(tester, 'grimoire-cast-lightning');
    expect(color(), AppColors.disabled);
    expect(byKey('grimoire-cast-note'), findsOne);

    await tap(tester, 'grimoire-cast-lightning');
    expect(latest.combat.currentMana, 18);
    expect(latest.combat.majorActionsUsed, 2);
  });

  testWidgets('healing is rolled at the power step for no Mana', (
    tester,
  ) async {
    await openGrimoire(tester, ['heal']);

    await tap(tester, 'grimoire-strengthen-heal');
    await tap(tester, 'grimoire-effect-roll-heal');

    expect(rolls.single.diceCount, 2);
    expect(latest.combat.currentMana, 30);
    expect(panel, findsOne);
  });

  testWidgets('shows the test of the target against the spellpower', (
    tester,
  ) async {
    await openGrimoire(tester, ['lightning', 'heal']);
    String resist() =>
        tester.widget<Text>(byKey('grimoire-resist')).textSpan!.toPlainText();

    await tap(tester, 'spell_option_lightning');
    expect(resist(), matches(RegExp(r'\) vs \d+$')));

    await tap(tester, 'spell_option_heal');
    expect(resist(), startsWith('No test. Spellpower'));
  });

  testWidgets('the power step is the same in every block', (tester) async {
    await openGrimoire(tester, ['heal']);

    await tap(tester, 'grimoire-strengthen-heal');
    await tap(tester, 'close-grimoire');

    expect(panel, findsNothing);

    await tap(tester, 'actions-spells');
    expect(find.textContaining('2 Mana · '), findsOne);
    await tap(tester, 'action-cast-heal');
    expect(latest.combat.currentMana, 28);
  });

  testWidgets('a spell the Mana does not pay for cannot be cast', (
    tester,
  ) async {
    await openGrimoire(tester, ['lightning'], mana: 5);

    final cast = tester.widget<OutlinedButton>(
      byKey('grimoire-cast-lightning'),
    );

    expect(cast.onPressed, isNull);
    expect(find.textContaining('Not enough Mana: the spell needs 6'), findsOne);
  });

  group('the search', () {
    testWidgets('finds a spell by its name or id', (tester) async {
      await openGrimoire(tester, ['rejuvenate', 'shock', 'heal', 'rock_armor']);

      await tester.enterText(byKey('spell-search'), 'JUVEN');
      await tester.pumpAndSettle();
      expect(option('rejuvenate'), findsOne);
      expect(option('heal'), findsNothing);

      await tester.enterText(byKey('spell-search'), 'rock_ar');
      await tester.pumpAndSettle();
      expect(option('rock_armor'), findsOne);
      expect(option('rejuvenate'), findsNothing);

      await tester.enterText(byKey('spell-search'), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsOne);

      await tap(tester, 'clear-spell-search');
      expect(option('heal'), findsOne);
    });

    testWidgets('takes the name in the language of the app, with any '
        'apostrophe, and the English id', (tester) async {
      await openGrimoire(tester, [
        'shock',
        'rock_armor',
      ], locale: const Locale('uk'));

      for (final query in ["кам'ян", 'камʼян', 'Кам’ян', 'rock armor']) {
        await tester.enterText(byKey('spell-search'), query);
        await tester.pumpAndSettle();

        expect(option('rock_armor'), findsOne, reason: query);
        expect(option('shock'), findsNothing, reason: query);
      }
    });
  });

  testWidgets('Escape, a tap beside it and the back gesture close it', (
    tester,
  ) async {
    await openGrimoire(tester, ['heal']);

    // Also after a tap in the search.
    await tester.tap(byKey('spell-search'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);

    await tap(tester, 'actions-open-grimoire');
    await tester.tapAt(const Offset(20, 300));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);

    await tap(tester, 'actions-open-grimoire');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(find.byType(GameScreen), findsOne);
  });

  testWidgets('a magic mishap opens over the grimoire', (tester) async {
    dice = [1, 2, 1];
    await openGrimoire(tester, ['grease']);

    await tap(tester, 'grimoire-cast-grease');

    expect(byKey('magic-mishap-self-discipline').hitTestable(), findsOne);
    expect(byKey('close-grimoire').hitTestable(), findsNothing);
  });

  testWidgets('Escape closes the grimoire after a magic mishap, not during '
      'it', (tester) async {
    dice = [1, 2, 1];
    await openGrimoire(tester, ['grease']);
    // Also after a tap in the search.
    for (final searches in [false, true]) {
      if (searches) {
        await tap(tester, 'actions-open-grimoire');
        await tester.tap(byKey('spell-search'));
        await tester.pumpAndSettle();
      }
      dice = [1, 2, 1];
      await tap(tester, 'grimoire-cast-grease');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(panel, findsOne);

      dice = [6, 6, 6];
      await tap(tester, 'magic-mishap-self-discipline');
      await tap(tester, 'magic-mishap-fall');
      expect(panel, findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
    }
  });

  testWidgets('a tap on a spell brings its buttons into view in a narrow '
      'window', (tester) async {
    await openGrimoire(tester, [
      'arcane_bolt',
      'daze',
      'grease',
      'heal',
      'lightning',
      'rock_armor',
      'shock',
    ]);
    tester.view.physicalSize = const Size(744, 1000);
    // The sheet behind is not made for such a width.
    final onError = FlutterError.onError;
    FlutterError.onError = (_) {};
    await tester.pumpAndSettle();
    FlutterError.onError = onError;

    await tester.tap(option('grease'));
    await tester.pumpAndSettle();

    expect(byKey('grimoire-cast-grease').hitTestable(), findsOne);
  });

  testWidgets('fits a small window', (tester) async {
    await openGrimoire(tester, [
      'heal',
      'rock_armor',
    ], size: const Size(1024, 700));

    expect(tester.takeException(), isNull);
    expect(byKey('grimoire-cast-heal').hitTestable(), findsOne);
  });
}
