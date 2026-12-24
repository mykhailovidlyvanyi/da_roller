//test/screens/dm_screen_rolls_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/widgets/effects/confetti_overlay.dart';

import '../helpers/npcs.dart';
import '../repositories/fake_game_table_repository.dart';

void main() {
  late NpcRosterController roster;
  late RollHistoryController history;
  late FakeGameTableRepository repository;
  late GameTableController table;

  // What the next roll shows; the first dice of it when it has fewer.
  var dice = <int>[1, 2, 4];

  setUp(() {
    roster = NpcRosterController();
    history = RollHistoryController();
    repository = FakeGameTableRepository();
    table = GameTableController(rollHistory: history, repository: repository);
    dice = [1, 2, 4];
  });

  tearDown(() {
    table.dispose();
    history.dispose();
    roster.dispose();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: roster,
          rollHistory: history,
          gameTable: table,
          diceRoller: (DiceRoll roll) async => [
            for (var i = 0; i < roll.diceCount; i++) dice[i % dice.length],
          ],
        ),
      ),
    );
  }

  Future<void> joinTable() => table.join(
    keys: const PubNubKeys(publishKey: 'pub-c-1', subscribeKey: 'sub-c-1'),
    pin: '1234',
    name: DmScreen.gmName,
  );

  void addWarden() => roster.addAll([sampleNpc()]);

  group('DmScreen rolls', () {
    testWidgets('an attack with doubles opens the combat stunts', (
      tester,
    ) async {
      addWarden();
      dice = [3, 3, 5];
      await pumpScreen(tester);

      final attack = find.byTooltip('Roll attack').first;
      await tester.ensureVisible(attack);
      await tester.tap(attack);
      await tester.pumpAndSettle();

      final record = history.records.single;
      expect(record.characterName, 'GM (Warden)');
      expect(record.subject, isA<AttackRollSubject>());

      await tester.tap(find.byTooltip('Show stunts'));
      await tester.pumpAndSettle();

      expect(find.text('COMBAT STUNTS'), findsOneWidget);
    });

    testWidgets('a roll with stunt points is celebrated with confetti', (
      tester,
    ) async {
      addWarden();
      dice = [3, 3, 5];
      await pumpScreen(tester);

      await tester.tap(find.byTooltip('Roll attack').first);
      for (var i = 0; i < 100; i++) {
        if (find.byType(ConfettiOverlay).evaluate().isNotEmpty) break;
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(
        tester.widget<ConfettiOverlay>(find.byType(ConfettiOverlay)).text,
        lookupAppLocalizations(const Locale('en')).stuntCount(5),
      );

      // It goes away by itself.
      await tester.pumpAndSettle();
      expect(find.byType(ConfettiOverlay), findsNothing);
    });

    testWidgets('casting a custom spell offers the spell stunts', (
      tester,
    ) async {
      addWarden();
      dice = [2, 2, 4];
      await pumpScreen(tester);

      final cast = find.byKey(const ValueKey('spell-cast-custom_ember_lash'));
      await tester.ensureVisible(cast);
      await tester.tap(cast);
      await tester.pumpAndSettle();

      final record = history.records.single;
      expect(
        (record.subject! as SpellcastingRollSubject).spellName,
        'Ember Lash',
      );

      await tester.tap(find.byTooltip('Show stunts'));
      await tester.pumpAndSettle();

      expect(find.text('SPELL STUNTS'), findsOneWidget);
    });

    testWidgets(
      'an NPC casts from the grimoire, which takes no action out of an '
      'encounter',
      (tester) async {
        addWarden();
        dice = [2, 3, 4];
        await pumpScreen(tester);
        final mana = roster.npcs.single.character.combat.availableMana;

        final open = find.byKey(const ValueKey('open-grimoire'));
        await tester.ensureVisible(open);
        await tester.tap(open);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('spell_option_custom_ember_lash')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('grimoire-cast-custom_ember_lash')),
        );
        await tester.pumpAndSettle();

        final combat = roster.npcs.single.character.combat;
        expect(history.records, hasLength(1));
        expect(combat.availableMana, lessThan(mana));
        expect(combat.majorActionsUsed, 0);
        expect(find.byKey(const ValueKey('grimoire-panel')), findsOne);
      },
    );

    testWidgets('an NPC takes the actions of its turn, its own spells '
        'included', (tester) async {
      addWarden();
      dice = [2, 3, 4];
      await pumpScreen(tester);
      Finder inActions(Finder finder) => find.descendant(
        of: find.byKey(const ValueKey('section_actions')),
        matching: finder,
      );
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final l10n = lookupAppLocalizations(const Locale('en'));
      await tap(inActions(find.text(l10n.rollInitiative)));
      expect(roster.selected!.character.combat.isInEncounter, isTrue);

      await tap(inActions(find.byKey(const ValueKey('actions-spells'))));
      await tap(
        inActions(find.byKey(const ValueKey('action-cast-custom_ember_lash'))),
      );
      expect(roster.selected!.character.combat.majorActionsUsed, 1);
      expect(
        inActions(find.byKey(const ValueKey('actions-used-major'))),
        findsOne,
      );

      // Its turn goes on when the game master comes back to it.
      roster.addAll([sampleNpc().withName('Bandit')]);
      await tester.pumpAndSettle();
      expect(
        inActions(find.byKey(const ValueKey('actions-used-major'))),
        findsNothing,
      );
      roster.select(0);
      await tester.pumpAndSettle();
      expect(
        inActions(find.byKey(const ValueKey('actions-used-major'))),
        findsOne,
      );
    });

    testWidgets('a custom stunt stays with the NPC that rolled', (
      tester,
    ) async {
      final burst = NpcStunt(name: 'Fade Burst', cost: 3);
      roster.addAll([
        sampleNpc()
            .copyWith(customStunts: [burst])
            .withFavoriteStunt(burst.id, isFavorite: true),
        sampleNpc().withName('Bandit'),
      ]);
      dice = [3, 3, 5];
      await pumpScreen(tester);

      Future<void> attack() async {
        final button = find.byTooltip('Roll attack').first;
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      final row = find.byKey(ValueKey('stunt_${burst.id}'));
      Finder inRow(Finder finder) => find.descendant(of: row, matching: finder);

      await attack();
      await tester.tap(find.byTooltip('Show stunts'));
      await tester.pumpAndSettle();

      expect(inRow(find.text('FADE BURST')), findsOneWidget);
      expect(inRow(find.text('Warden')), findsOneWidget);
      expect(inRow(find.byTooltip('Favorite stunt')), findsOneWidget);
      expect(find.byTooltip('Add to favorites'), findsNothing);

      await tester.tap(find.widgetWithText(InputChip, 'Bandit'));
      await tester.pumpAndSettle();
      await attack();
      await tester.tap(find.byTooltip('Show stunts'));
      await tester.pumpAndSettle();

      expect(find.text('COMBAT STUNTS'), findsOneWidget);
      expect(row, findsNothing);
    });

    testWidgets('the stunts button shows only with the NPC that rolled', (
      tester,
    ) async {
      roster.addAll([sampleNpc(), sampleNpc().withName('Bandit')]);
      dice = [3, 3, 5];
      await pumpScreen(tester);

      final button = find.byTooltip('Show stunts');

      Future<void> open(String name) async {
        await tester.tap(find.widgetWithText(InputChip, name));
        await tester.pumpAndSettle();
      }

      Future<void> roll(Finder finder) async {
        await tester.ensureVisible(finder.first);
        await tester.tap(finder.first);
        await tester.pumpAndSettle();
      }

      await roll(find.byTooltip('Roll attack'));
      expect(button, findsOneWidget);

      // A roll that generates no stunt points leaves them to Warden.
      await open('Bandit');
      expect(button, findsNothing);
      await roll(find.text('Morale'));
      expect(button, findsNothing);
      await open('Warden');
      expect(button, findsOneWidget);

      // The open panel goes with the button.
      await tester.tap(button);
      await tester.pumpAndSettle();
      await open('Bandit');
      expect(find.text('COMBAT STUNTS'), findsNothing);

      // An attack of another NPC drops them.
      dice = [1, 2, 4];
      await roll(find.byTooltip('Roll attack'));
      await open('Warden');
      expect(button, findsNothing);
      expect(find.text('COMBAT STUNTS'), findsNothing);

      // So does the x.
      dice = [3, 3, 5];
      await roll(find.byTooltip('Roll attack'));
      await tester.tap(find.byTooltip('Dismiss stunts'));
      await tester.pumpAndSettle();
      await open('Bandit');
      await open('Warden');
      expect(button, findsNothing);
    });

    testWidgets('a focus test adds the focus bonus', (tester) async {
      addWarden();
      dice = [1, 1, 1];
      await pumpScreen(tester);

      await tester.tap(find.text('Morale'));
      await tester.pumpAndSettle();

      expect(history.records.single.total, 3 + 7 + 2);
    });
  });

  group('DmScreen at the table', () {
    testWidgets('sends rolls of NPCs as GM, those added after joining too', (
      tester,
    ) async {
      addWarden();
      await joinTable();
      await pumpScreen(tester);

      await tester.tap(find.text('Morale'));
      await tester.pumpAndSettle();

      // A new NPC after the game master sat at the table.
      await tester.tap(find.byTooltip('Add NPC'));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('npc-name')), 'Bandit');
      await tester.tap(find.byKey(const ValueKey('npc-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Roll attack').first);
      await tester.pumpAndSettle();

      expect(table.players.first.name, 'GM');
      expect(repository.session!.published.map((r) => r.characterName), [
        'GM (Warden)',
        'GM (Bandit)',
      ]);
    });

    testWidgets('sends only the totals of an NPC that hides roll details', (
      tester,
    ) async {
      addWarden();
      await joinTable();
      await pumpScreen(tester);

      await tester.tap(find.byKey(const ValueKey('npc-hides-roll-details')));
      await tester.pump();
      expect(roster.selected!.hidesRollDetails, isTrue);
      expect(find.byTooltip('Players see only the totals'), findsOneWidget);

      await tester.tap(find.text('Morale'));
      await tester.pumpAndSettle();

      expect(history.records.single.characterName, 'GM (Warden)');
      expect(history.records.single.diceResults, [1, 2, 4]);

      final rollInitiative = find.text('Roll initiative');
      await tester.ensureVisible(rollInitiative);
      await tester.tap(rollInitiative);
      await tester.pumpAndSettle();

      final published = repository.session!.published;
      expect(published.last.subject, isA<InitiativeRollSubject>());
      for (final (index, sent) in published.indexed) {
        expect(sent.diceResults, isEmpty);
        expect(sent.totalModifier, 0);
        expect(sent.total, history.records[index].total);
      }
      expect(published, hasLength(2));

      await tester.tap(find.byTooltip('Roll history'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('details only GM sees', findRichText: true),
        findsNWidgets(2),
      );
    });

    testWidgets('the roll history shows NPC rolls and players\' rolls', (
      tester,
    ) async {
      addWarden();
      await joinTable();
      await pumpScreen(tester);

      await tester.tap(find.text('Morale'));
      await tester.pumpAndSettle();
      repository.session!.receiveRoll(
        RollRecord(
          characterId: 'aria',
          characterName: 'Aria',
          origin: RollOrigin.remote,
          diceResults: const [6, 6, 6],
          totalModifier: 0,
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Roll history'));
      await tester.pumpAndSettle();

      expect(find.textContaining('GM (Warden)', findRichText: true), findsOne);
      expect(find.textContaining('Aria', findRichText: true), findsOne);
    });
  });
}
