//test/screens/battle_map_switch_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_view.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';
import 'package:da_roller/widgets/dice/history/roll_history_panel.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_table.dart';

void main() {
  late BattleMapController map;
  late RollHistoryController history;

  setUp(() {
    map = BattleMapController();
    history = RollHistoryController();
  });
  tearDown(() {
    map.dispose();
    history.dispose();
  });

  void useDesktop(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpHero(WidgetTester tester) async {
    useDesktop(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: Character(info: const CharacterInfo(name: 'Aria')),
          onBackToCharacters: () {},
          rollHistory: history,
          battleMap: map,
          diceRoller: (roll) async => [3, 3, 5].take(roll.diceCount).toList(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openMap(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Battle map'));
    await tester.pumpAndSettle();
  }

  testWidgets('the dice panel under the map rolls for the hero', (
    tester,
  ) async {
    await pumpHero(tester);
    await openMap(tester);

    // The map ends where the panel starts.
    expect(
      tester.getRect(find.byType(BattleMapBoard)).bottom,
      tester.getRect(find.byType(DicePanel)).top,
    );

    await tester.tap(find.byTooltip('Roll all'));
    await tester.pumpAndSettle();
    expect(history.records.single.characterName, 'Aria');

    await tester.tap(find.byTooltip('Roll history'));
    await tester.pumpAndSettle();
    final record = find.descendant(
      of: find.byType(RollHistoryPanel),
      matching: find.textContaining('Aria', findRichText: true),
    );
    expect(record.hitTestable(), findsOneWidget);
  });

  testWidgets('the stunts of an attack rolled on the sheet open over the map', (
    tester,
  ) async {
    await pumpHero(tester);
    final attack = find.byTooltip('Roll attack').first;
    await tester.ensureVisible(attack);
    await tester.tap(attack);
    await tester.pumpAndSettle();
    await openMap(tester);

    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('stunt_skirmish')).hitTestable(),
      findsOneWidget,
    );
    // In the middle: the map has no attributes column to stay clear of.
    expect(
      tester.getCenter(find.byType(StuntsTable)).dx,
      moreOrLessEquals(640, epsilon: 1),
    );
  });

  testWidgets('the turn buttons are on the map too, on the right above the '
      'dice panel', (tester) async {
    Finder key(String value) => find.byKey(ValueKey(value));
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await pumpHero(tester);
    await openMap(tester);

    final button = tester.getRect(key('roll-initiative'));
    final panel = tester.getRect(find.byType(DicePanel));
    expect(button.right, moreOrLessEquals(panel.right - 12));
    expect(button.bottom, lessThanOrEqualTo(panel.top));
    expect(
      button.top,
      greaterThanOrEqualTo(tester.getRect(find.byType(BattleMapView)).bottom),
    );

    await tap(key('roll-initiative'));
    expect(history.records.single.subject, isA<InitiativeRollSubject>());
    expect(key('roll-initiative'), findsNothing);
    expect(key('action-counter'), findsOneWidget);
    expect(key('end-round'), findsNothing);

    // An action taken on the sheet shows on the map.
    await tap(find.byType(BackButton));
    await tap(key('action-perform-guard_up-guardUp-1'));
    await openMap(tester);
    await tap(key('end-round'));
    expect(key('end-round'), findsNothing);

    await tap(key('new-turn'));
    await tap(key('end-encounter'));
    expect(key('roll-initiative'), findsOneWidget);

    // And the encounter ended on the map is over on the sheet.
    await tap(find.byType(BackButton));
    expect(key('roll-initiative'), findsOneWidget);
    expect(key('new-turn'), findsNothing);
  });

  testWidgets('the sheet and the map stay as they were left', (tester) async {
    await pumpHero(tester);
    final sheet = tester
        .stateList<ScrollableState>(
          find.descendant(
            of: find.byType(CharacterSheet),
            matching: find.byType(Scrollable),
          ),
        )
        .firstWhere((state) => state.position.maxScrollExtent > 120);
    sheet.position.jumpTo(120);
    await openMap(tester);
    expect(find.byType(CharacterSheet), findsNothing);

    final field = tester.widget<InteractiveViewer>(
      find.descendant(
        of: find.byType(BattleMapView),
        matching: find.byType(InteractiveViewer),
      ),
    );
    final zoomed = Matrix4.diagonal3Values(2, 2, 2);
    field.transformationController!.value = zoomed;

    // The back of the system returns to the sheet, not to the characters.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CharacterSheet), findsOneWidget);
    expect(find.byType(BattleMapBoard), findsNothing);
    expect(sheet.mounted, isTrue);
    expect(sheet.position.pixels, 120);

    await openMap(tester);
    expect(field.transformationController!.value, zoomed);
  });

  testWidgets('the game master rolls on the map for the NPC they choose', (
    tester,
  ) async {
    useDesktop(tester);
    final roster = NpcRosterController()
      ..addAll([Npc().withName('Genlock'), Npc().withName('Ogre')]);
    addTearDown(roster.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: roster,
          rollHistory: history,
          battleMap: map,
          diceRoller: (roll) async => [1, 2, 4].take(roll.diceCount).toList(),
        ),
      ),
    );
    await openMap(tester);

    await tester.tap(find.text('Ogre'));
    await tester.pumpAndSettle();
    expect(roster.selected!.name, 'Ogre');
    // Choosing an NPC puts nothing on the map.
    expect(map.map.tokens, isEmpty);

    await tester.tap(find.byTooltip('Roll all'));
    await tester.pumpAndSettle();
    expect(history.records.single.characterName, 'GM (Ogre)');

    await tester.tap(find.byTooltip('Add to the map: Ogre'));
    await tester.pumpAndSettle();
    expect(map.map.tokens.single.kind, BattleMapTokenKind.npc);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(BattleMapBoard), findsNothing);
    expect(find.widgetWithText(InputChip, 'Ogre'), findsOneWidget);
  });
}
