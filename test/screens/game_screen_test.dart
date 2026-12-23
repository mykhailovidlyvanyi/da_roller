//test/screens/game_screen_test.dart

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';

import '../helpers/talents.dart';
import '../repositories/fake_game_table_repository.dart';

void main() {
  testWidgets('a star in the stunts table is saved with the character', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var latest = Character(info: const CharacterInfo(name: 'Aria'));

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: latest,
          onCharacterChanged: (character) => latest = character,
          onBackToCharacters: () {},
          diceRoller: (roll) async => [3, 3, 5],
        ),
      ),
    );

    final attack = find.byTooltip('Roll attack').first;
    await tester.ensureVisible(attack);
    await tester.tap(attack);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('stunt_skirmish'));

    await tester.tap(
      find.descendant(of: row, matching: find.byTooltip('Add to favorites')),
    );
    await tester.pumpAndSettle();
    expect(latest.favoriteStuntIds, ['skirmish']);

    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    expect(latest.favoriteStuntIds, isEmpty);
  });

  testWidgets('Defensive Stance raises Defence once it is applied', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var latest = Character(
      level: 1,
      info: const CharacterInfo(characterClassId: 'mage'),
      combat: CharacterCombat(
        spells: const [ActiveSpell(spellId: 'spell_might')],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: latest,
          onCharacterChanged: (character) => latest = character,
          onBackToCharacters: () {},
          diceRoller: (roll) async => [3, 3, 4],
        ),
      ),
    );

    final attack = find.byTooltip('Roll attack').first;
    await tester.ensureVisible(attack);
    await tester.tap(attack);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();

    // Spell Might adds 2 to the dragon die.
    expect(find.text('Stunt points: 6'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('stunt-points-info')));
    await tester.pumpAndSettle();
    expect(find.text('Dragon Die: 4\nSpell Might: +2'), findsOneWidget);

    final apply = find.byKey(const ValueKey('start-effect-defensive_stance'));
    await tester.ensureVisible(apply);
    await tester.tap(apply);
    await tester.pumpAndSettle();

    expect(latest.combat.effects.single.kind, CombatEffectKind.defensiveStance);
    expect(
      find.byKey(const ValueKey('effect-defensiveStance')),
      findsOneWidget,
    );
    expect(tester.widget<TextButton>(apply).onPressed, isNull);

    latest.combat.startTurn();
    expect(latest.combat.effects, isEmpty);
  });

  testWidgets('Stay Aware adds to the next test and is used up by it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var latest = Character(
      info: const CharacterInfo(name: 'Aria'),
      combat: CharacterCombat(isInEncounter: true),
    );
    final modifiers = <int>[];

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: latest,
          onCharacterChanged: (character) => latest = character,
          onBackToCharacters: () {},
          diceRoller: (roll) async {
            modifiers.add(roll.totalModifier);
            return [3, 3, 4];
          },
        ),
      ),
    );

    Future<void> attack() async {
      final button = find.byTooltip('Roll attack').first;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await attack();
    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('start-effect-stay_aware')));
    await tester.pumpAndSettle();
    expect(latest.combat.effects.single.kind, CombatEffectKind.stayAware);
    expect(find.byKey(const ValueKey('effect-stayAware')), findsOneWidget);

    await tester.tap(find.byTooltip('Close stunts').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('new-turn')));
    await tester.pumpAndSettle();
    await attack();

    expect(modifiers.last, modifiers.first + 1);
    expect(latest.combat.effects, isEmpty);
  });

  testWidgets('class powers lower a cost and add a stunt without a star', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: Character(
            level: 15,
            info: const CharacterInfo(name: 'Aria', characterClassId: 'rogue'),
            inventory: CharacterInventory(
              meleeWeapons: [MeleeWeapon(id: 'dagger', name: 'Dagger')],
            ),
            equipment: const CharacterEquipment(
              equippedMeleeWeaponId: 'dagger',
            ),
          ),
          onCharacterChanged: (_) {},
          onBackToCharacters: () {},
          diceRoller: (roll) async => [3, 3, 5],
        ),
      ),
    );

    final attack = find.byTooltip('Roll attack').first;
    await tester.ensureVisible(attack);
    await tester.tap(attack);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();

    Finder inRow(String stuntId, Finder finder) => find.descendant(
      of: find.byKey(ValueKey('stunt_$stuntId')),
      matching: finder,
    );

    expect(
      inRow('pierce_armor', find.byTooltip('Rogue, level 2')),
      findsOneWidget,
    );
    expect(
      inRow('puncture', find.byTooltip('Rogue, level 15')),
      findsOneWidget,
    );
    expect(
      inRow('puncture', find.byTooltip('Add to favorites')),
      findsOneWidget,
    );
  });

  testWidgets('a second weapon in the off hand makes Lightning Attack cheaper '
      'and its attack keeps the stunt points', (tester) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var latest = Character(
      info: const CharacterInfo(name: 'Aria'),
      talents: talentUpTo('dual_weapon_style', TalentLevel.expert),
      combat: CharacterCombat(isInEncounter: true),
      inventory: CharacterInventory(
        meleeWeapons: [
          MeleeWeapon(id: 'sword', name: 'Sword'),
          MeleeWeapon(id: 'dagger', name: 'Dagger'),
        ],
      ),
      equipment: const CharacterEquipment(
        equippedMeleeWeaponId: 'sword',
        equippedOffHandWeaponId: 'dagger',
      ),
    );

    final rolls = <DiceRoll>[];

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: latest,
          onCharacterChanged: (character) => latest = character,
          onBackToCharacters: () {},
          diceRoller: (roll) async {
            rolls.add(roll);
            return [3, 3, 5];
          },
        ),
      ),
    );

    Future<void> attack(String actionId) async {
      final button = find.byKey(ValueKey('action-attack-$actionId'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await attack('melee_attack');
    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();

    final info = find.descendant(
      of: find.byKey(const ValueKey('stunt_lightning_attack')),
      matching: find.byTooltip('Dual Weapon Style (Expert)'),
    );
    expect(info, findsOneWidget);

    // The open panel covers the weapons.
    await tester.tap(find.byTooltip('Close stunts').first);
    await tester.pumpAndSettle();
    await attack('off_hand_stunt_attack');
    expect(latest.combat.majorActionsUsed, 1);
    expect(latest.combat.minorActionsUsed, 0);
    expect(
      rolls.map((roll) => (roll.subject as AttackRollSubject).weaponName),
      ['Sword', 'Dagger'],
    );

    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();
    expect(info, findsOneWidget);
    expect(find.text('Stunt points: 5'), findsOneWidget);
  });

  group('GameScreen magic mishap', () {
    final overlay = find.byKey(const ValueKey('magic-mishap-overlay'));
    final panel = find.byKey(const ValueKey('magic-mishap-panel'));
    final badge = find.byKey(const ValueKey('magic-mishap-badge'));

    // A mage who knows Grease (7 Mana, TN 15, a spell with a prerequisite).
    // Rolls land on [dice] in order.
    Future<Character Function()> castGrease(
      WidgetTester tester,
      List<List<int>> dice, {
      VoidCallback? onBack,
      List<CombatEffect> effects = const [],
      ValueChanged<DiceRoll>? onRoll,
      bool isMounted = false,
    }) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var latest = Character(
        info: const CharacterInfo(name: 'Lorrahn', characterClassId: 'mage'),
        spellIds: const ['grease'],
        combat: CharacterCombat(
          maxMana: 30,
          currentMana: 30,
          effects: effects,
          isMounted: isMounted,
        ),
      );
      final history = RollHistoryController();
      addTearDown(history.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: latest,
            onCharacterChanged: (character) => latest = character,
            onBackToCharacters: onBack ?? () {},
            rollHistory: history,
            diceRoller: (roll) async {
              onRoll?.call(roll);
              return dice.removeAt(0);
            },
          ),
        ),
      );

      final spells = find.byKey(const ValueKey('actions-spells'));
      await tester.ensureVisible(spells);
      await tester.tap(spells);
      await tester.pumpAndSettle();
      final cast = find.byKey(const ValueKey('action-cast-grease'));
      await tester.ensureVisible(cast);
      await tester.pumpAndSettle();
      await tester.tap(cast);
      await tester.pumpAndSettle();

      return () => latest;
    }

    testWidgets('a failed cast with 1 on the dragon die opens the mishap '
        'panel over a screen that cannot be tapped', (tester) async {
      var wentBack = false;
      await castGrease(tester, [
        [2, 3, 1],
      ], onBack: () => wentBack = true);

      expect(panel, findsOne);
      expect(overlay, findsOne);
      expect(badge, findsOne);
      expect(find.text('Failure'), findsNothing);

      await tester.tap(
        find.byTooltip('Back to characters'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(wentBack, isFalse);
    });

    bool isFocusIn(Finder finder) => find
        .ancestor(
          of: find.byElementPredicate(
            (element) => element == primaryFocus?.context,
          ),
          matching: finder,
        )
        .evaluate()
        .isNotEmpty;

    Future<void> tabTo(WidgetTester tester, Finder finder) async {
      for (var i = 0; i < 200 && !isFocusIn(finder); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(isFocusIn(finder), isTrue);
    }

    Future<void> enter(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }

    testWidgets('the focus comes back after the mishap unless it has moved '
        'on', (tester) async {
      await castGrease(tester, [
        for (var i = 0; i < 2; i++) ...[
          [2, 3, 1],
          [6, 6, 6],
        ],
      ]);
      final cast = find.byKey(const ValueKey('action-cast-grease'));
      final historyButton = find.ancestor(
        of: find.byIcon(Icons.history),
        matching: find.byType(IconButton),
      );
      Future<void> press(String key) async {
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
      }

      // Nothing had the focus before the first mishap.
      await press('magic-mishap-self-discipline');
      await press('magic-mishap-fall');
      expect(isFocusIn(find.byType(CharacterSheet)), isFalse);

      await tabTo(tester, find.byTooltip('Back to characters'));
      await tabTo(tester, cast);
      await enter(tester);
      expect(panel, findsOne);
      expect(isFocusIn(find.byType(IconButton)), isFalse);

      await press('magic-mishap-self-discipline');
      await tabTo(tester, historyButton);
      await press('magic-mishap-fall');
      expect(isFocusIn(historyButton), isTrue);
    });

    testWidgets('a mishap handled with the keyboard gives the focus back', (
      tester,
    ) async {
      await castGrease(tester, [
        [6, 6, 5],
        [2, 3, 1],
        [6, 6, 6],
      ]);
      final cast = find.byKey(const ValueKey('action-cast-grease'));
      await tabTo(tester, cast);
      await enter(tester);
      expect(panel, findsOne);

      for (final step in ['self-discipline', 'fall']) {
        await tabTo(tester, find.byKey(ValueKey('magic-mishap-$step')));
        await enter(tester);
      }
      expect(panel, findsNothing);
      expect(isFocusIn(cast), isTrue);
    });

    testWidgets('the keyboard casts nothing more under the mishap', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      final latest = await castGrease(tester, [
        [2, 3, 1],
      ], onRoll: rolls.add);
      final sheet = find.byType(CharacterSheet);

      for (var i = 0; i < 30; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = find.byElementPredicate(
          (element) => element == primaryFocus?.context,
        );
        expect(find.ancestor(of: focused, matching: sheet), findsNothing);
        expect(
          find.ancestor(
            of: focused,
            matching: find.byTooltip('Back to characters'),
          ),
          findsNothing,
        );
      }

      expect(rolls, hasLength(1));
      expect(latest().combat.availableMana, 23);
    });

    testWidgets('the x puts away only the block of the mishap', (tester) async {
      await castGrease(tester, [
        [2, 3, 1],
      ]);

      await tester.tap(find.byTooltip('Dismiss mishap badge'));
      await tester.pumpAndSettle();

      expect(badge, findsNothing);
      expect(find.text('Failure'), findsNothing);
      expect(panel, findsOne);
    });

    testWidgets('Guard Up lowers the tests of the mishap', (tester) async {
      final rolls = <DiceRoll>[];
      await castGrease(
        tester,
        [
          [2, 3, 1],
          [6, 6, 6],
        ],
        effects: const [CombatEffect(CombatEffectKind.guardUp, amount: 2)],
        onRoll: rolls.add,
      );
      await tester.tap(
        find.byKey(const ValueKey('magic-mishap-self-discipline')),
      );
      await tester.pumpAndSettle();

      expect(rolls.last.type, DiceRollType.attribute);
      expect(rolls.last.totalModifier, -2);
    });

    testWidgets('paying the cost again takes the Mana and closes the mishap '
        'panel', (tester) async {
      final latest = await castGrease(tester, [
        [2, 3, 1],
        [6, 6, 6],
      ]);

      await tester.tap(
        find.byKey(const ValueKey('magic-mishap-self-discipline')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('magic-mishap-avoid-fall')));
      await tester.pumpAndSettle();

      expect(panel, findsNothing);
      expect(overlay, findsNothing);
      expect(badge, findsNothing);
      // 30 - 7 for the cast - 7 to stay standing.
      expect(latest().combat.availableMana, 16);
    });

    testWidgets('a mage who falls lies prone and is off the mount', (
      tester,
    ) async {
      final latest = await castGrease(tester, [
        [2, 3, 1],
        [6, 6, 6],
      ], isMounted: true);

      await tester.tap(
        find.byKey(const ValueKey('magic-mishap-self-discipline')),
      );
      await tester.pumpAndSettle();
      expect(latest().combat.isProne, isFalse);
      await tester.tap(find.byKey(const ValueKey('magic-mishap-fall')));
      await tester.pumpAndSettle();

      expect(panel, findsNothing);
      expect(latest().combat.isProne, isTrue);
      expect(latest().combat.isMounted, isFalse);
      // Only the cast, 30 - 7.
      expect(latest().combat.availableMana, 23);
    });

    testWidgets('the roll history opens over the mishap and closes back to '
        'it', (tester) async {
      await castGrease(tester, [
        [2, 3, 1],
      ]);

      await tester.tap(find.byTooltip('Roll history'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Lorrahn - Cast (Grease)'), findsOne);

      await tester.tap(find.byTooltip('Hide the roll history'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Lorrahn - Cast (Grease)'), findsNothing);
      expect(panel, findsOne);
      expect(overlay, findsOne);
    });

    testWidgets('a cast without a mishap opens no panel', (tester) async {
      await castGrease(tester, [
        [2, 3, 2],
      ]);

      expect(panel, findsNothing);
      expect(overlay, findsNothing);
      expect(find.text('Failure'), findsOne);
    });
  });

  group('GameScreen roll history', () {
    testWidgets('records a roll while the history is closed', (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final character = Character(info: const CharacterInfo(name: 'Aria'));
      final history = RollHistoryController();
      addTearDown(history.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: character,
            onBackToCharacters: () {},
            rollHistory: history,
          ),
        ),
      );

      await tester.tap(find.byTooltip('Roll all'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final record = history.recordsFor(character.id).single;
      expect(record.characterName, 'Aria');
      expect(record.diceResults, hasLength(3));

      await tester.tap(find.byTooltip('Roll history'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'Aria - Roll 3d6 - ${record.diceResults.join(', ')}',
        ),
        findsOneWidget,
      );
    });
  });

  group('GameScreen layout', () {
    testWidgets('section insets match the edges of the sheet sections', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: Character(info: const CharacterInfo(name: 'Aria')),
            onBackToCharacters: () {},
          ),
        ),
      );

      final section = tester.getRect(
        find.byKey(const ValueKey('section_hero')),
      );
      final insets = CharacterSheet.sectionInsets(1600);

      expect(section.left, insets.left);
      expect(section.right, 1600 - insets.right);
    });
  });

  group('GameScreen reroll', () {
    late Character latest;
    late RollHistoryController history;
    final reroll = find.byTooltip(RegExp('^You can reroll. The second'));

    Future<void> pump(
      WidgetTester tester,
      Character character,
      List<List<int>> dice,
    ) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      latest = character;
      history = RollHistoryController();
      addTearDown(history.dispose);
      final left = [...dice];

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: character,
            onCharacterChanged: (character) => latest = character,
            onBackToCharacters: () {},
            rollHistory: history,
            diceRoller: (_) async => left.removeAt(0),
          ),
        ),
      );
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    List<RollRecord> records() => history.recordsFor(latest.id);

    testWidgets('rolls initiative to start the encounter and rerolls it with '
        'the bonus of Stay Aware', (tester) async {
      await pump(
        tester,
        Character(
          info: const CharacterInfo(name: 'Aria'),
          talents: talentUpTo('quick_reflexes', TalentLevel.master),
          combat: CharacterCombat(
            effects: const [CombatEffect(CombatEffectKind.stayAware)],
          ),
        ),
        [
          [1, 1, 2],
          [5, 5, 6],
        ],
      );

      Finder key(String key) => find.byKey(ValueKey(key));
      expect(key('new-turn'), findsNothing);
      expect(key('end-encounter'), findsNothing);

      await tap(tester, key('roll-initiative'));
      expect(latest.combat.isInEncounter, isTrue);
      expect(latest.combat.effects, isEmpty);
      expect(key('roll-initiative'), findsNothing);
      expect(key('new-turn'), findsOneWidget);

      await tap(tester, reroll);
      expect(reroll, findsNothing);
      expect(records().map((record) => record.diceResults), [
        [1, 1, 2],
        [5, 5, 6],
      ]);
      expect(records().map((record) => record.totalModifier), [1, 1]);
      expect(records().first.reroll, isNull);
      expect(records().last.reroll?.talentId, 'quick_reflexes');

      await tap(tester, find.byTooltip('Roll history'));
      expect(
        find.textContaining('Aria - Initiative (reroll: Quick Reflexes) - 5'),
        findsOneWidget,
      );
      await tap(tester, find.byTooltip('Hide the roll history'));

      await tap(tester, key('end-encounter'));
      expect(latest.combat.isInEncounter, isFalse);
      expect(key('roll-initiative'), findsOneWidget);
    });

    testWidgets('a reroll of rest replaces the Mana of the first roll', (
      tester,
    ) async {
      await pump(
        tester,
        Character(
          info: const CharacterInfo(characterClassId: 'mage'),
          talents: talentUpTo('spirit_magic', TalentLevel.master),
          combat: CharacterCombat(maxMana: 30, currentMana: 26),
        ),
        [
          [6],
          [2],
        ],
      );

      await tap(tester, find.byKey(const ValueKey('recovery_mana_hour')));
      // The maximum cuts the 6.
      expect(latest.combat.currentMana, 30);

      await tap(tester, reroll);
      expect(latest.combat.currentMana, 28);
    });

    testWidgets('the x and the next roll put the reroll away', (tester) async {
      await pump(
        tester,
        Character(talents: talentUpTo('quick_reflexes', TalentLevel.master)),
        [
          [1, 1, 2],
          [1, 1, 2],
          [1, 1, 2],
        ],
      );

      await tap(tester, find.byKey(const ValueKey('roll-initiative')));
      await tap(tester, find.byTooltip('Dismiss reroll'));
      expect(reroll, findsNothing);

      await tap(tester, find.byKey(const ValueKey('end-encounter')));
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));
      expect(reroll, findsOneWidget);
      await tap(tester, find.byTooltip('Roll all'));
      expect(reroll, findsNothing);
    });
  });

  testWidgets('reminds of a talent until the next roll', (tester) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: Character(
            talents: talentUpTo('contacts', TalentLevel.novice),
          ),
          onBackToCharacters: () {},
          diceRoller: (_) async => [3, 3, 5],
        ),
      ),
    );

    final reminder = find.byKey(const ValueKey('talent-reminder'));

    Future<void> roll() async {
      tester
          .widget<CharacterSheet>(find.byType(CharacterSheet))
          .onRoll(
            const DiceRoll(
              type: DiceRollType.attribute,
              diceCount: 3,
              subject: AttributeRollSubject('COMMUNICATION'),
            ),
          );
      await tester.pumpAndSettle();
    }

    await roll();
    expect(reminder, findsOneWidget);

    await tester.tap(reminder);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Contacts (Novice), only for Persuasion\n'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Roll all'));
    await tester.pumpAndSettle();
    expect(reminder, findsNothing);

    await roll();
    expect(reminder, findsOneWidget);
    await tester.tap(find.byTooltip('Dismiss reminder'));
    await tester.pumpAndSettle();
    expect(reminder, findsNothing);
  });

  group('GameScreen table', () {
    testWidgets('sends rolls of the character to the table', (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final character = Character(info: const CharacterInfo(name: 'Aria'));
      final history = RollHistoryController();
      final repository = FakeGameTableRepository();
      final table = GameTableController(
        rollHistory: history,
        repository: repository,
      );
      addTearDown(() {
        table.dispose();
        history.dispose();
      });

      await table.join(
        keys: const PubNubKeys(publishKey: 'pub-c-1', subscribeKey: 'sub-c-1'),
        pin: '1234',
        name: 'Somebody',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: character,
            onBackToCharacters: () {},
            rollHistory: history,
            gameTable: table,
          ),
        ),
      );

      // At the table the player goes by the name of the character.
      await tester.pump();
      expect(table.players.first.name, 'Aria');

      await tester.tap(find.byTooltip('Roll all'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final sent = repository.session!.published.single;
      expect(sent.characterName, 'Aria');
      expect(
        sent.diceResults,
        history.recordsFor(character.id).single.diceResults,
      );
    });
  });
}
