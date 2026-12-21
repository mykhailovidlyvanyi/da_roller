//test/widgets/battle_map/battle_map_board_test.dart

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/main.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

const _gm = BattleMapActor.gameMaster();

void main() {
  late BattleMapController map;
  late NpcRosterController roster;

  setUp(() {
    map = BattleMapController();
    roster = NpcRosterController();
  });
  tearDown(() {
    map.dispose();
    roster.dispose();
  });

  void addHero(String id) => map.perform(
    AddBattleMapToken(
      tokenId: id,
      kind: BattleMapTokenKind.hero,
      sourceId: id,
      name: id,
    ),
    by: _gm,
  );

  HexCell cellOf(String tokenId) => map.map.tokenById(tokenId)!.cell;

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget heroScreen() => BattleMapBoard.hero(
    controller: map,
    onClose: () {},
    characterId: 'alistair',
    characterName: 'Alistair',
  );

  Widget gmScreen() => BattleMapBoard.gameMaster(
    controller: map,
    onClose: () {},
    roster: roster,
  );

  // Where the middle of [cell] is on the screen, whatever the zoom.
  Offset onScreen(WidgetTester tester, HexCell cell) {
    final field = tester.renderObject<RenderBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is BattleMapGridPainter,
      ),
    );
    return field.localToGlobal(HexLayout.centerOf(cell));
  }

  Future<TestGesture> dragTo(
    WidgetTester tester,
    HexCell from,
    HexCell to, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final start = onScreen(tester, from);
    final way = onScreen(tester, to) - start;
    final gesture = await tester.startGesture(start, kind: kind);
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(way / 10);
      await tester.pump();
    }
    return gesture;
  }

  testWidgets('a hero joins the map and leaves it', (tester) async {
    await pump(tester, heroScreen());

    await tester.tap(find.text('Join the map'));
    await tester.pumpAndSettle();
    expect(map.map.heroToken('alistair')!.name, 'Alistair');

    await tester.tap(find.text('Leave the map'));
    await tester.pumpAndSettle();
    expect(map.map.tokens, isEmpty);
    expect(find.text('Join the map'), findsOneWidget);
  });

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('dragging with ${kind.name} moves the token and shows the '
        'distance on the way', (tester) async {
      addHero('alistair');
      final from = cellOf('alistair');
      final to = HexCell(from.column + 4, from.row);
      await pump(tester, heroScreen());

      final gesture = await dragTo(tester, from, to, kind: kind);
      expect(find.text('8 yd'), findsOneWidget);
      expect(cellOf('alistair'), from);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('8 yd'), findsNothing);
      expect(cellOf('alistair'), to);
    });
  }

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a sudden pull with ${kind.name} takes the token, not the '
        'field', (tester) async {
      addHero('alistair');
      final from = cellOf('alistair');
      const to = HexCell(10, 12);
      await pump(tester, heroScreen());
      final start = onScreen(tester, from);

      final gesture = await tester.startGesture(start, kind: kind);
      await gesture.moveTo(onScreen(tester, to));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(cellOf('alistair'), to);
      expect(onScreen(tester, from), start);
    });
  }

  testWidgets('Ukrainian shows the same distance in metres', (tester) async {
    addHero('alistair');
    final from = cellOf('alistair');
    await pump(tester, heroScreen(), locale: const Locale('uk'));

    final gesture = await dragTo(
      tester,
      from,
      HexCell(from.column + 4, from.row),
    );
    expect(find.text('8 м'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('drags to the hexagon under the pointer after a zoom', (
    tester,
  ) async {
    addHero('alistair');
    final from = cellOf('alistair');
    final to = HexCell(from.column + 3, from.row + 1);
    await pump(tester, heroScreen());

    final before = onScreen(tester, to) - onScreen(tester, from);
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: onScreen(tester, from),
        scrollDelta: const Offset(0, -150),
      ),
    );
    await tester.pumpAndSettle();
    final after = onScreen(tester, to) - onScreen(tester, from);
    expect(after.distance, greaterThan(before.distance * 1.2));

    final gesture = await dragTo(tester, from, to);
    // The label keeps its size on the screen.
    final label = tester.getRect(find.textContaining(' yd'));
    expect(
      label.height,
      moreOrLessEquals(
        tester.getSize(find.textContaining(' yd')).height,
        epsilon: 0.1,
      ),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(cellOf('alistair'), to);
  });

  testWidgets('a token dropped on a taken hexagon goes back', (tester) async {
    addHero('alistair');
    addHero('morrigan');
    final from = cellOf('alistair');
    await pump(tester, heroScreen());

    await (await dragTo(tester, from, cellOf('morrigan'))).up();
    await tester.pumpAndSettle();

    expect(cellOf('alistair'), from);
    expect(
      tester.getCenter(find.byTooltip('alistair')),
      offsetMoreOrLessEquals(onScreen(tester, from), epsilon: 0.5),
    );
  });

  testWidgets('a hero cannot drag the token of another', (tester) async {
    addHero('morrigan');
    final from = cellOf('morrigan');
    await pump(tester, heroScreen());

    await (await dragTo(tester, from, const HexCell(10, 10))).up();
    await tester.pumpAndSettle();

    expect(cellOf('morrigan'), from);
  });

  // Ids of the tokens shown with the ring of the active one.
  List<String> activeTokens(WidgetTester tester) => [
    for (final view in tester.widgetList<BattleMapTokenView>(
      find.byType(BattleMapTokenView),
    ))
      if (view.isActive) view.token.id,
  ];

  testWidgets('a hero makes their own token or another one active with a '
      'tap and none with a tap on it again or on the field', (tester) async {
    addHero('alistair');
    addHero('morrigan');
    await pump(tester, heroScreen());
    expect(activeTokens(tester), isEmpty);

    await tester.tapAt(onScreen(tester, cellOf('morrigan')));
    await tester.pumpAndSettle();
    expect(activeTokens(tester), ['morrigan']);

    await tester.tapAt(onScreen(tester, cellOf('alistair')));
    await tester.pumpAndSettle();
    expect(activeTokens(tester), ['alistair']);

    await tester.tapAt(onScreen(tester, cellOf('alistair')));
    await tester.pumpAndSettle();
    expect(activeTokens(tester), isEmpty);

    await tester.tapAt(onScreen(tester, cellOf('morrigan')));
    await tester.pumpAndSettle();
    await tester.tapAt(onScreen(tester, const HexCell(15, 10)));
    await tester.pumpAndSettle();
    expect(activeTokens(tester), isEmpty);
    expect(cellOf('morrigan'), isNot(const HexCell(15, 10)));
  });

  testWidgets('a dragged token becomes the active one', (tester) async {
    addHero('alistair');
    addHero('morrigan');
    await pump(tester, heroScreen());
    await tester.tapAt(onScreen(tester, cellOf('morrigan')));
    await tester.pumpAndSettle();

    await (await dragTo(
      tester,
      cellOf('alistair'),
      const HexCell(10, 10),
    )).up();
    await tester.pumpAndSettle();

    expect(activeTokens(tester), ['alistair']);
  });

  testWidgets('the game master makes an NPC active', (tester) async {
    roster.addAll([Npc().withName('Genlock')]);
    await pump(tester, gmScreen());
    await tester.tap(find.byTooltip('Add to the map: Genlock'));
    await tester.pumpAndSettle();
    final genlock = map.map.tokens.single;

    await tester.tapAt(onScreen(tester, genlock.cell));
    await tester.pumpAndSettle();

    expect(activeTokens(tester), [genlock.id]);
  });

  testWidgets('the game master adds copies of an NPC, removes one, clears '
      'the map and undoes it', (tester) async {
    roster.addAll([Npc().withName('Genlock')]);
    await pump(tester, gmScreen());

    await tester.tap(find.byTooltip('Add to the map: Genlock'));
    await tester.pump();
    await tester.tap(find.byTooltip('Add to the map: Genlock'));
    await tester.pumpAndSettle();
    expect(map.map.tokens.map((t) => t.label), ['Genlock', 'Genlock 2']);

    await tester.tap(find.byTooltip('Remove from the map: Genlock'));
    await tester.pumpAndSettle();
    expect(map.map.tokens.single.label, 'Genlock 2');

    await tester.tap(find.byTooltip('Clear the map'));
    await tester.pumpAndSettle();
    expect(map.map.tokens, isEmpty);

    await tester.tap(find.byTooltip('Undo the last change'));
    await tester.pumpAndSettle();
    expect(map.map.tokens.single.label, 'Genlock 2');
  });

  testWidgets('the game master moves a hero', (tester) async {
    addHero('alistair');
    await pump(tester, gmScreen());

    await (await dragTo(
      tester,
      cellOf('alistair'),
      const HexCell(10, 10),
    )).up();
    await tester.pumpAndSettle();

    expect(cellOf('alistair'), const HexCell(10, 10));
  });

  testWidgets('a hero who joined from their sheet is on the map of the game '
      'master', (tester) async {
    // The liquid of the status card never comes to rest.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DiceRollerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Character 1').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Battle map'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join the map'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back to characters'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Battle map'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Remove from the map: Character 1'), findsOneWidget);
  });
}
