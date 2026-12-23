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

    Finder field(String label) => find.widgetWithText(TextField, label);

    Future<void> fillIn(
      WidgetTester tester, {
      String publishKey = 'pub-c-1a',
      String subscribeKey = 'sub-c-2b',
      String pin = '1234',
    }) async {
      await tester.enterText(field('Publish key'), publishKey);
      await tester.enterText(field('Subscribe key'), subscribeKey);
      await tester.enterText(field('PIN'), pin);
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
    }

    testWidgets('joins with the three fields and shows everyone at the table', (
      tester,
    ) async {
      await openDialog(tester);
      await fillIn(tester, pin: 'ab12');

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
      await fillIn(tester);

      expect(find.textContaining('Presence for all channels'), findsOneWidget);
    });

    testWidgets('refuses a secret key', (tester) async {
      await openDialog(tester);
      await fillIn(tester, publishKey: 'sec-c-3c');

      expect(repository.joinedKeys, isNull);
      expect(find.textContaining('secret key'), findsOneWidget);
    });

    testWidgets('refuses a secret key pasted after another key', (
      tester,
    ) async {
      await openDialog(tester);
      await fillIn(tester, subscribeKey: 'sub-c-2b\nsec-c-3c');

      expect(repository.joinedKeys, isNull);
      expect(find.textContaining('secret key'), findsOneWidget);
    });

    testWidgets('goes from field to field with the keyboard', (tester) async {
      await openDialog(tester);

      bool isFocused(String label) => tester
          .state<EditableTextState>(
            find.descendant(
              of: field(label),
              matching: find.byType(EditableText),
            ),
          )
          .widget
          .focusNode
          .hasFocus;

      await tester.showKeyboard(field('Publish key'));
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(isFocused('Subscribe key'), isTrue);

      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(isFocused('PIN'), isTrue);
    });

    testWidgets('tells which fields are wrong', (tester) async {
      await openDialog(tester);
      await fillIn(
        tester,
        publishKey: 'sub-c-2b',
        subscribeKey: 'pub-c-1a',
        pin: '123',
      );

      expect(repository.joinedKeys, isNull);
      expect(find.textContaining('Enter the publish key'), findsOneWidget);
      expect(find.textContaining('Enter the subscribe key'), findsOneWidget);
      expect(find.textContaining('The PIN is 4 to 12'), findsOneWidget);
    });

    testWidgets('hides each field until asked to show it', (tester) async {
      await openDialog(tester);

      bool isHidden(String label) =>
          tester.widget<TextField>(field(label)).obscureText;

      expect(isHidden('Publish key'), isTrue);
      expect(isHidden('Subscribe key'), isTrue);
      expect(isHidden('PIN'), isTrue);

      await tester.tap(find.byTooltip('Show').first);
      await tester.pumpAndSettle();

      expect(isHidden('Publish key'), isFalse);
      expect(isHidden('Subscribe key'), isTrue);

      await tester.tap(find.byTooltip('Hide'));
      await tester.pumpAndSettle();

      expect(isHidden('Publish key'), isTrue);
    });

    testWidgets('tells why the table could not be joined', (tester) async {
      repository.failure = 'Invalid subscribe key';

      await openDialog(tester);
      await fillIn(tester);

      expect(find.textContaining('Invalid subscribe key'), findsOneWidget);
      expect(find.text('Join'), findsOneWidget);
    });

    testWidgets('offers the keys of the last table again', (tester) async {
      await openDialog(tester);
      await fillIn(tester);

      await tester.tap(find.text('Leave the table'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Join a table'));
      await tester.pumpAndSettle();

      String textOf(String label) =>
          tester.widget<TextField>(field(label)).controller!.text;

      expect(textOf('Publish key'), 'pub-c-1a');
      expect(textOf('Subscribe key'), 'sub-c-2b');
    });
  });
}
