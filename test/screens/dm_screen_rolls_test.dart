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

    testWidgets('keeps the rolls of a hidden NPC on this screen', (
      tester,
    ) async {
      addWarden();
      await joinTable();
      await pumpScreen(tester);

      await tester.tap(find.byKey(const ValueKey('npc-shares-rolls')));
      await tester.pump();
      expect(roster.selected!.sharesRolls, isFalse);
      expect(find.byTooltip('Rolls hidden from players'), findsOneWidget);

      await tester.tap(find.text('Morale'));
      await tester.pumpAndSettle();

      expect(history.records.single.characterName, 'GM (Warden)');
      expect(history.records.single.isGmOnly, isTrue);
      expect(repository.session!.published, isEmpty);

      await tester.tap(find.byTooltip('Roll history'));
      await tester.pumpAndSettle();

      expect(find.textContaining('only GM sees', findRichText: true), findsOne);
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
