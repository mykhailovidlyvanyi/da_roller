//test/widgets/table/game_table_dialog_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/widgets/table/game_table_button.dart';

import '../../repositories/fake_game_table_repository.dart';

void main() {
  group('GameTableDialog', () {
    late RollHistoryController history;
    late FakeGameTableRepository repository;
    late GameTableController table;

    setUp(() {
      history = RollHistoryController();
      repository = FakeGameTableRepository(
        otherPlayers: const [
          TablePlayer(playerId: 'p2', name: 'Bram', isGameMaster: true),
        ],
      );
      table = GameTableController(
        rollHistory: history,
        repository: repository,
        playerId: 'p1',
      );
    });

    tearDown(() {
      table.dispose();
      history.dispose();
    });

    Future<void> openDialog(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GameTableButton(controller: table, characterName: 'Aria'),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Join a table'));
      await tester.pumpAndSettle();
    }

    Future<void> fillIn(WidgetTester tester, String keys, String pin) async {
      await tester.enterText(find.byType(TextField).at(0), keys);
      await tester.enterText(find.byType(TextField).at(1), pin);
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
    }

    testWidgets('joins with pasted keys and shows everyone at the table', (
      tester,
    ) async {
      await openDialog(tester);
      await fillIn(tester, 'Publish pub-c-1a\nSubscribe sub-c-2b', 'ab12');

      expect(repository.joinedKeys?.publishKey, 'pub-c-1a');
      expect(repository.joinedKeys?.subscribeKey, 'sub-c-2b');
      expect(repository.joinedPin, 'AB12');

      expect(find.text('You are at table AB12'), findsOneWidget);
      expect(find.text('Aria (you)'), findsOneWidget);
      expect(find.text('Bram'), findsOneWidget);
      expect(find.text('Game master'), findsOneWidget);
    });

    testWidgets('tells when PubNub does not show the players', (tester) async {
      repository.isListed = false;
      await openDialog(tester);
      await fillIn(tester, 'pub-c-1a sub-c-2b', '1234');

      expect(find.textContaining('Presence for all channels'), findsOneWidget);
    });

    testWidgets('refuses a secret key', (tester) async {
      await openDialog(tester);
      await fillIn(tester, 'pub-c-1a sub-c-2b sec-c-3c', '1234');

      expect(repository.joinedKeys, isNull);
      expect(find.textContaining('secret key'), findsOneWidget);
    });

    testWidgets('asks for both keys', (tester) async {
      await openDialog(tester);
      await fillIn(tester, 'pub-c-1a', '1234');

      expect(repository.joinedKeys, isNull);
      expect(find.textContaining('No keys found'), findsOneWidget);
    });

    testWidgets('tells why the table could not be joined', (tester) async {
      repository.failure = 'Invalid subscribe key';

      await openDialog(tester);
      await fillIn(tester, 'pub-c-1a sub-c-2b', '1234');

      expect(find.textContaining('Invalid subscribe key'), findsOneWidget);
      expect(find.text('Join'), findsOneWidget);
    });

    testWidgets('offers the keys of the last table again', (tester) async {
      await openDialog(tester);
      await fillIn(tester, 'pub-c-1a sub-c-2b', '1234');

      await tester.tap(find.text('Leave the table'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Join a table'));
      await tester.pumpAndSettle();

      expect(find.text('pub-c-1a sub-c-2b'), findsOneWidget);
    });
  });
}
