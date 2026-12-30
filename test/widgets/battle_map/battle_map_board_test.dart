//test/widgets/battle_map/battle_map_board_test.dart

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/main.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_target.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_gm_panel.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/battle_map_view.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';
import 'package:da_roller/widgets/common/rising_drawer.dart';

import '../../helpers/token_taps.dart';
import '../../repositories/fake_battle_map_table.dart';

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

  // What each panel calls with the zones of the action it highlights.
  final reporters = <ActionCost, ValueChanged<List<ReachZone>>>{};

  // The target each panel was last built with.
  final targets = <ActionCost, BattleMapTarget?>{};

  Widget heroScreen({
    Widget Function(ActionCost cost)? actionPanelOf,
    int turnNumber = 0,
    ValueChanged<int>? onWalked,
  }) => BattleMapBoard.hero(
    controller: map,
    onClose: () {},
    characterId: 'alistair',
    characterName: 'Alistair',
    actionPanelOf: actionPanelOf == null
        ? null
        : (cost, onReach, target, onPickArea) {
            reporters[cost] = onReach;
            targets[cost] = target;
            return actionPanelOf(cost);
          },
    turnNumber: turnNumber,
    onWalked: onWalked,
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

  testWidgets(
    'a move costs metres once the table has it, and none when another '
    'one was faster',
    (tester) async {
      addHero('alistair');
      addHero('morrigan');
      final table = FakeBattleMapTable();
      final exchange = table.join('a');
      map.connect(exchange);
      final other = BattleMapController();
      addTearDown(other.dispose);
      other.connect(table.join('b'));

      final walked = <int>[];
      await pump(tester, heroScreen(onWalked: walked.add));
      final from = cellOf('alistair');
      final near = HexCell(from.column + 4, from.row);
      final far = HexCell(from.column + 6, from.row);

      exchange.hold();
      await (await dragTo(tester, from, near)).up();
      await tester.pumpAndSettle();
      expect(cellOf('alistair'), near);
      expect(walked, isEmpty);

      exchange.release();
      await tester.pumpAndSettle();
      expect(walked, [8]);

      exchange.hold();
      other.perform(
        MoveBattleMapToken(tokenId: 'morrigan', to: far),
        by: _gm,
      );
      await tester.pump();
      await (await dragTo(tester, near, far)).up();
      await tester.pumpAndSettle();
      expect(cellOf('alistair'), far);

      exchange.release();
      await tester.pumpAndSettle();
      expect(cellOf('alistair'), near);
      expect(walked, [8]);

      // On from a hexagon that another one has got to first: the whole way
      // counts.
      exchange.hold();
      final taken = HexCell(from.column + 8, from.row);
      final last = HexCell(from.column + 9, from.row);
      other.perform(
        MoveBattleMapToken(tokenId: 'morrigan', to: taken),
        by: _gm,
      );
      await tester.pump();
      await (await dragTo(tester, near, taken)).up();
      await tester.pumpAndSettle();
      await (await dragTo(tester, taken, last)).up();
      await tester.pumpAndSettle();
      exchange.release();
      await tester.pumpAndSettle();
      expect(cellOf('alistair'), last);
      expect(walked, [8, 10]);
    },
  );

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

    await tester.activateAt(onScreen(tester, genlock.cell));

    expect(activeTokens(tester), [genlock.id]);
  });

  testWidgets('the game master puts a magical effect on a token by hand', (
    tester,
  ) async {
    roster.addAll([Npc().withName('Genlock')]);
    await pump(tester, gmScreen());
    await tester.tap(find.byTooltip('Add to the map: Genlock'));
    await tester.pumpAndSettle();
    final genlock = map.map.tokens.single;

    await tester.tap(find.byKey(ValueKey('add-magical-effect-${genlock.id}')));
    await tester.pumpAndSettle();
    final add = find.byKey(const ValueKey('magical-effect-add'));
    expect(tester.widget<TextButton>(add).onPressed, isNull);
    await tester.enterText(
      find.byKey(const ValueKey('magical-effect-name')),
      'Curse',
    );
    await tester.enterText(
      find.byKey(const ValueKey('magical-effect-resistance')),
      '17',
    );
    await tester.pump();
    await tester.tap(add);
    await tester.pumpAndSettle();

    final effect = map.map.effects.single;
    expect((effect.name, effect.spellpower), ('Curse', 17));
    expect(effect.targetId, genlock.id);
    await tester.tap(find.byKey(ValueKey('end-token-effect-${effect.id}')));
    await tester.pumpAndSettle();
    expect(map.map.effects, isEmpty);
  });

  testWidgets('the open NPC follows the active token of the game master', (
    tester,
  ) async {
    roster.addAll([Npc().withName('Genlock'), Npc().withName('Ogre')]);
    await pump(tester, gmScreen());
    for (final name in ['Genlock', 'Ogre']) {
      await tester.tap(find.byTooltip('Add to the map: $name'));
      await tester.pumpAndSettle();
    }
    final [genlock, ogre] = map.map.tokens;

    await tester.activateAt(onScreen(tester, ogre.cell));
    expect(roster.selected!.name, 'Ogre');

    await tester.activateAt(onScreen(tester, genlock.cell));
    expect(roster.selected!.name, 'Genlock');
    expect(activeTokens(tester), [genlock.id]);

    // Another NPC opened from the list acts for the active token no more.
    await tester.tap(find.text('Ogre').first);
    await tester.pumpAndSettle();
    expect(roster.selected!.name, 'Ogre');
    expect(activeTokens(tester), isEmpty);
  });

  testWidgets('a tap on a token in the list makes it active, another one '
      'changes nothing', (tester) async {
    addHero('alistair');
    roster.addAll([Npc().withName('Genlock'), Npc().withName('Ogre')]);
    await pump(tester, gmScreen());
    await tester.tap(find.byTooltip('Add to the map: Ogre'));
    await tester.pumpAndSettle();
    final ogre = map.map.tokens.last;
    final row = find.descendant(
      of: find.byType(BattleMapGmPanel),
      matching: find.byKey(ValueKey(ogre.id)),
    );

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(activeTokens(tester), [ogre.id]);
    expect(roster.selected!.name, 'Ogre');

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(activeTokens(tester), [ogre.id]);

    // The field beside the panel.
    await tester.tapAt(onScreen(tester, const HexCell(15, 3)));
    await tester.pumpAndSettle();
    expect(activeTokens(tester), isEmpty);
    // The dice still roll for the open NPC.
    expect(roster.selected!.name, 'Ogre');

    await tester.tap(find.widgetWithText(ListTile, 'alistair'));
    await tester.pumpAndSettle();
    expect(activeTokens(tester), ['alistair']);
  });

  group('the target of the game master', () {
    void addNpc(String id) => map.perform(
      AddBattleMapToken(
        tokenId: id,
        kind: BattleMapTokenKind.npc,
        sourceId: id,
        name: id,
      ),
      by: _gm,
    );

    // The ids of the tokens on the map with this mark.
    List<String> marked(WidgetTester tester, BattleMapTokenMark mark) => [
      for (final view in tester.widgetList<BattleMapTokenView>(
        find.descendant(
          of: find.byType(BattleMapView),
          matching: find.byType(BattleMapTokenView),
        ),
      ))
        if (view.mark == mark) view.token.id,
    ];

    void expectMarks(WidgetTester tester, {String? roller, String? target}) {
      expect(marked(tester, BattleMapTokenMark.roller), [?roller]);
      expect(marked(tester, BattleMapTokenMark.target), [?target]);
    }

    Future<void> target(WidgetTester tester, String id) =>
        tester.targetAt(onScreen(tester, cellOf(id)));

    Future<void> activate(WidgetTester tester, String id) =>
        tester.activateAt(onScreen(tester, cellOf(id)));

    Future<void> pumpMap(WidgetTester tester) async {
      addHero('alistair');
      addNpc('genlock');
      addNpc('ogre');
      await pump(tester, gmScreen());
    }

    testWidgets('is taken with a tap, a hero or an NPC', (tester) async {
      await pumpMap(tester);
      await activate(tester, 'genlock');
      expectMarks(tester, roller: 'genlock');

      await target(tester, 'alistair');
      expectMarks(tester, roller: 'genlock', target: 'alistair');
      expect(
        find.descendant(
          of: find.byType(BattleMapView),
          matching: find.byIcon(Icons.gps_fixed),
        ),
        findsOne,
      );

      await target(tester, 'ogre');
      expectMarks(tester, roller: 'genlock', target: 'ogre');
      await target(tester, 'ogre');
      expectMarks(tester, roller: 'genlock', target: 'ogre');
    });

    testWidgets('stays with another NPC made active', (tester) async {
      await pumpMap(tester);
      await activate(tester, 'genlock');
      await target(tester, 'alistair');

      await activate(tester, 'ogre');
      expectMarks(tester, roller: 'ogre', target: 'alistair');

      await tester.tap(find.widgetWithText(ListTile, 'genlock').last);
      await tester.pumpAndSettle();
      expectMarks(tester, roller: 'genlock', target: 'alistair');
    });

    testWidgets('waits for an NPC to act', (tester) async {
      await pumpMap(tester);
      await target(tester, 'genlock');
      expect(activeTokens(tester), isEmpty);
      expectMarks(tester, target: 'genlock');

      await (await dragTo(
        tester,
        cellOf('genlock'),
        const HexCell(12, 10),
      )).up();
      await tester.pumpAndSettle();
      expectMarks(tester, target: 'genlock');

      await activate(tester, 'ogre');
      expectMarks(tester, roller: 'ogre', target: 'genlock');
    });

    testWidgets('is taken at once, and a double tap gives the one before '
        'back', (tester) async {
      await pumpMap(tester);
      await activate(tester, 'genlock');
      await target(tester, 'alistair');

      await tester.tapAt(onScreen(tester, cellOf('ogre')));
      await tester.pump();
      expectMarks(tester, roller: 'genlock', target: 'ogre');

      await tester.tapAt(onScreen(tester, cellOf('ogre')));
      await tester.pump();
      expectMarks(tester, roller: 'ogre', target: 'alistair');
    });

    testWidgets('goes with a tap on the field right after it', (tester) async {
      await pumpMap(tester);
      await tester.tapAt(onScreen(tester, cellOf('ogre')));
      await tester.pump();
      await tester.tapAt(onScreen(tester, const HexCell(15, 3)));
      await tester.pump(const Duration(seconds: 1));
      expectMarks(tester);

      // Two slow taps are not a double one.
      await target(tester, 'ogre');
      await target(tester, 'ogre');
      expect(activeTokens(tester), isEmpty);
      expectMarks(tester, target: 'ogre');
    });

    testWidgets('waits while an NPC is opened in the list', (tester) async {
      roster.addAll([Npc().withName('Warden'), Npc().withName('Archer')]);
      await pumpMap(tester);
      await target(tester, 'alistair');

      await tester.tap(find.widgetWithText(ListTile, 'Archer'));
      await tester.pumpAndSettle();
      expect(roster.selected!.name, 'Archer');
      expectMarks(tester, target: 'alistair');
    });

    testWidgets('can be the active hero, who is active no more', (
      tester,
    ) async {
      await pumpMap(tester);
      await (await dragTo(
        tester,
        cellOf('alistair'),
        const HexCell(12, 10),
      )).up();
      await tester.pumpAndSettle();
      expect(activeTokens(tester), ['alistair']);

      await target(tester, 'alistair');
      expect(activeTokens(tester), isEmpty);
      expectMarks(tester, target: 'alistair');

      await activate(tester, 'alistair');
      expect(activeTokens(tester), ['alistair']);
      expectMarks(tester);
    });

    testWidgets('is never the one who acts', (tester) async {
      await pumpMap(tester);
      await activate(tester, 'genlock');
      await target(tester, 'genlock');
      expectMarks(tester, roller: 'genlock');

      // The target acts itself now, against no one.
      await target(tester, 'ogre');
      await activate(tester, 'ogre');
      expectMarks(tester, roller: 'ogre');
    });

    testWidgets('goes with a tap on the field', (tester) async {
      await pumpMap(tester);
      Future<void> tapField() async {
        await tester.tapAt(onScreen(tester, const HexCell(15, 3)));
        await tester.pumpAndSettle();
      }

      await activate(tester, 'genlock');
      await target(tester, 'alistair');
      await tapField();
      expectMarks(tester);

      // A target without anyone to act too.
      await target(tester, 'genlock');
      await tapField();
      expectMarks(tester);
      expect(activeTokens(tester), isEmpty);
    });

    testWidgets('a drag changes nothing', (tester) async {
      await pumpMap(tester);
      await activate(tester, 'genlock');
      await target(tester, 'alistair');

      for (final (id, to) in [
        ('alistair', const HexCell(12, 10)),
        ('ogre', const HexCell(14, 10)),
      ]) {
        await (await dragTo(tester, cellOf(id), to)).up();
        await tester.pumpAndSettle();
        expect(cellOf(id), to);
      }
      expectMarks(tester, roller: 'genlock', target: 'alistair');
    });

    testWidgets('needs an NPC to act: a hero gives way to it', (tester) async {
      await pumpMap(tester);
      await activate(tester, 'alistair');
      expect(activeTokens(tester), ['alistair']);
      expectMarks(tester);

      await activate(tester, 'ogre');
      expect(activeTokens(tester), ['ogre']);
      expectMarks(tester, roller: 'ogre');
    });

    testWidgets('goes when it leaves the map', (tester) async {
      await pumpMap(tester);
      await activate(tester, 'genlock');
      await target(tester, 'ogre');

      map.perform(const RemoveBattleMapToken('ogre'), by: _gm);
      await tester.pumpAndSettle();
      expectMarks(tester, roller: 'genlock');
    });

    testWidgets('has no marks for a hero, whose tap makes active at once', (
      tester,
    ) async {
      addHero('alistair');
      addNpc('genlock');
      addNpc('ogre');
      await pump(tester, heroScreen());

      for (final id in ['genlock', 'ogre']) {
        await tester.tapAt(onScreen(tester, cellOf(id)));
        await tester.pumpAndSettle();
        expect(activeTokens(tester), [id]);
      }
      expectMarks(tester);
    });
  });

  testWidgets('the list keeps the tokens of one character together', (
    tester,
  ) async {
    void addNpc(String id, String sourceId, {String name = 'Genlock'}) =>
        map.perform(
          AddBattleMapToken(
            tokenId: id,
            kind: BattleMapTokenKind.npc,
            sourceId: sourceId,
            name: name,
          ),
          by: _gm,
        );

    // The ids of the tokens in the list, from the top.
    List<String> listed() => [
      for (final row in tester.widgetList<ListTile>(
        find.descendant(
          of: find.byType(BattleMapGmPanel),
          matching: find.byType(ListTile),
        ),
      ))
        if (row.key case ValueKey<String>(:final value)) value,
    ];

    addNpc('a1', 'a');
    // Another NPC of the same name.
    addNpc('b1', 'b');
    addHero('alistair');
    addNpc('a2', 'a');
    addNpc('b2', 'b');
    await pump(tester, gmScreen());
    expect(listed(), ['a1', 'a2', 'b1', 'b2', 'alistair']);

    // Renamed since its first copies were added.
    addNpc('a3', 'a', name: 'Alpha');
    await tester.pumpAndSettle();
    expect(listed(), ['a1', 'a2', 'a3', 'b1', 'b2', 'alistair']);

    map.perform(const RemoveBattleMapToken('a1'), by: _gm);
    await tester.pumpAndSettle();
    // The heroes are in the zone below.
    expect(listed(), ['b1', 'b2', 'a2', 'a3', 'alistair']);
  });

  group('the sides of the tokens in the panel', () {
    void addNpc(String id) => map.perform(
      AddBattleMapToken(
        tokenId: id,
        kind: BattleMapTokenKind.npc,
        sourceId: id,
        name: id,
        health: 5,
        maxHealth: 5,
      ),
      by: _gm,
    );
    Finder zone(BattleMapSide side) =>
        find.byKey(ValueKey('token-side-${side.name}'));
    Finder row(String id) => find.descendant(
      of: find.byType(BattleMapGmPanel),
      matching: find.byKey(ValueKey(id)),
    );
    List<String> listed(WidgetTester tester, BattleMapSide side) => [
      for (final tile in tester.widgetList<ListTile>(
        find.descendant(of: zone(side), matching: find.byType(ListTile)),
      ))
        if (tile.key case ValueKey<String>(:final value)) value,
    ];
    BattleMapSide sideOf(String id) => map.map.tokenById(id)!.side;
    Finder mark(String id) => find.byKey(ValueKey('token-side-$id'));

    // As one does with a finger: holds the row, and drags it then.
    Future<void> drag(
      WidgetTester tester,
      String id,
      Offset to, {
      PointerDeviceKind kind = PointerDeviceKind.touch,
      Duration hold = const Duration(milliseconds: 600),
    }) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.descendant(of: row(id), matching: find.text(id))),
        kind: kind,
      );
      await tester.pump(hold);
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await gesture.moveTo(to);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
    }

    testWidgets('are two zones, and a token is dragged both ways', (
      tester,
    ) async {
      addHero('alistair');
      addNpc('genlock');
      addNpc('ogre');
      await pump(tester, gmScreen());
      expect(find.text('Enemies'), findsOneWidget);
      expect(find.text('Allies of the players'), findsOneWidget);
      expect(listed(tester, BattleMapSide.enemies), ['genlock', 'ogre']);
      expect(listed(tester, BattleMapSide.players), ['alistair']);
      expect(mark('ogre'), findsNothing);

      await drag(tester, 'ogre', tester.getCenter(zone(BattleMapSide.players)));
      expect(sideOf('ogre'), BattleMapSide.players);
      expect(listed(tester, BattleMapSide.players), ['alistair', 'ogre']);
      // On the map and in the panel.
      expect(mark('ogre'), findsNWidgets(2));

      // The empty bottom of the zone of the enemies takes a hero.
      await drag(
        tester,
        'alistair',
        tester.getBottomLeft(zone(BattleMapSide.enemies)) +
            const Offset(40, -20),
      );
      expect(sideOf('alistair'), BattleMapSide.enemies);
      await drag(tester, 'ogre', tester.getCenter(zone(BattleMapSide.enemies)));
      expect(sideOf('ogre'), BattleMapSide.enemies);
      expect(mark('ogre'), findsNothing);
      expect(listed(tester, BattleMapSide.enemies), [
        'alistair',
        'genlock',
        'ogre',
      ]);

      // Nobody is left there, but it still takes a token.
      expect(listed(tester, BattleMapSide.players), isEmpty);
      await drag(
        tester,
        'genlock',
        tester.getCenter(find.text('Drag a token here')),
      );
      expect(sideOf('genlock'), BattleMapSide.players);

      // Dropped off the panel or on its own side, it stays.
      await drag(tester, 'ogre', const Offset(700, 400));
      await drag(tester, 'ogre', tester.getCenter(row('alistair')));
      expect(sideOf('ogre'), BattleMapSide.enemies);
    });

    testWidgets(
      'a mouse drags without a hold, by a button too',
      (tester) async {
        addNpc('genlock');
        await pump(tester, gmScreen());
        await drag(
          tester,
          'genlock',
          tester.getCenter(zone(BattleMapSide.players)),
          kind: PointerDeviceKind.mouse,
          hold: Duration.zero,
        );
        expect(sideOf('genlock'), BattleMapSide.players);

        final gesture = await tester.startGesture(
          tester.getCenter(find.byTooltip('Remove from the map: genlock')),
          kind: PointerDeviceKind.mouse,
        );
        await gesture.moveBy(const Offset(0, -9));
        await tester.pump();
        await gesture.moveTo(tester.getCenter(zone(BattleMapSide.enemies)));
        await tester.pump();
        await gesture.up();
        await tester.pumpAndSettle();
        expect(sideOf('genlock'), BattleMapSide.enemies);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.android,
      }),
    );

    for (final pixels in [3.0, 7.0]) {
      testWidgets('a click that moves by ${pixels.toInt()} pixels stays a '
          'click', (tester) async {
        addNpc('genlock');
        map.perform(
          PutSpellEffects([
            const SpellEffect.magical(
              castId: 'curse',
              name: 'Curse',
              targetId: 'genlock',
              resistance: 15,
            ),
          ]),
          by: _gm,
        );
        await pump(tester, gmScreen());
        Future<void> click(Finder finder) async {
          final gesture = await tester.startGesture(
            tester.getCenter(finder),
            kind: PointerDeviceKind.mouse,
          );
          // Pixel by pixel, as a mouse goes.
          for (var moved = 0; moved < pixels; moved++) {
            await gesture.moveBy(const Offset(0, 1));
            await tester.pump();
          }
          await gesture.up();
          await tester.pumpAndSettle();
        }

        await click(
          find.descendant(of: row('genlock'), matching: find.text('genlock')),
        );
        expect(activeTokens(tester), ['genlock']);
        await click(find.byTooltip('End the effect: Curse'));
        expect(map.map.effectsOn('genlock'), isEmpty);
        await click(find.byTooltip('Remove from the map: genlock'));
        expect(map.map.tokenById('genlock'), isNull);
      }, variant: TargetPlatformVariant.desktop());
    }

    testWidgets(
      'a finger on a computer scrolls the allies, and drags one after '
      'a hold',
      (tester) async {
        for (var index = 0; index < 9; index++) {
          addHero('hero$index');
        }
        await pump(tester, gmScreen());
        expect(row('hero8').hitTestable(), findsNothing);
        // Up over the enemies.
        await tester.drag(row('hero1'), const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(row('hero8').hitTestable(), findsOneWidget);
        expect(
          {for (final token in map.map.tokens) token.side},
          {BattleMapSide.players},
        );

        await drag(
          tester,
          'hero8',
          tester.getCenter(zone(BattleMapSide.enemies)),
        );
        expect(sideOf('hero8'), BattleMapSide.enemies);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets('all that a row does is there on both sides', (tester) async {
      addHero('alistair');
      addNpc('genlock');
      for (final id in ['alistair', 'genlock']) {
        map.perform(
          PutSpellEffects([
            SpellEffect.magical(
              castId: 'curse',
              name: 'Curse',
              targetId: id,
              resistance: 15,
            ),
          ]),
          by: _gm,
        );
      }
      map.perform(
        const SetBattleMapTokenSide(
          tokenId: 'genlock',
          side: BattleMapSide.players,
        ),
        by: _gm,
      );
      await pump(tester, gmScreen());

      for (final id in ['alistair', 'genlock']) {
        await tester.ensureVisible(row(id));
        await tester.tap(find.descendant(of: row(id), matching: find.text(id)));
        await tester.pumpAndSettle();
        expect(activeTokens(tester), [id]);
        expect(find.byKey(ValueKey('add-magical-effect-$id')), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: row(id),
            matching: find.byTooltip('End the effect: Curse'),
          ),
        );
        await tester.pumpAndSettle();
        expect(map.map.effectsOn(id), isEmpty);
        await tester.tap(find.byTooltip('Remove from the map: $id'));
        await tester.pumpAndSettle();
        expect(map.map.tokenById(id), isNull);
      }
    });

    testWidgets('the allies take a quarter of the panel at most and scroll', (
      tester,
    ) async {
      addHero('hero0');
      addNpc('genlock');
      await pump(tester, gmScreen());
      final panel = tester.getRect(find.byType(BattleMapGmPanel));
      double height() => tester.getSize(zone(BattleMapSide.players)).height;
      final low = height();
      expect(low, lessThan(panel.height / 4));
      expect(tester.getRect(zone(BattleMapSide.players)).bottom, panel.bottom);

      addHero('hero1');
      await tester.pumpAndSettle();
      expect(height(), greaterThan(low));

      for (var index = 2; index < 9; index++) {
        addHero('hero$index');
      }
      await tester.pumpAndSettle();
      expect(height(), moreOrLessEquals(panel.height / 4));

      // A swipe scrolls them and drags nobody.
      expect(row('hero8').hitTestable(), findsNothing);
      await tester.drag(row('hero1'), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(row('hero8').hitTestable(), findsOneWidget);
      expect([
        for (final token in map.map.tokens) token.isOnOtherSide,
      ], everyElement(isFalse));
    });

    testWidgets('a player sees who is on the other side', (tester) async {
      addHero('alistair');
      addHero('zevran');
      addNpc('genlock');
      addNpc('ogre');
      for (final (id, side) in [
        ('zevran', BattleMapSide.enemies),
        ('ogre', BattleMapSide.players),
      ]) {
        map.perform(
          SetBattleMapTokenSide(tokenId: id, side: side),
          by: _gm,
        );
      }
      await pump(tester, heroScreen());
      expect(mark('zevran'), findsOneWidget);
      expect(mark('ogre'), findsOneWidget);
      expect(mark('alistair'), findsNothing);
      expect(mark('genlock'), findsNothing);
    });
  });

  testWidgets('the active token is red for an NPC and blue for a hero, for the '
      'game master only', (tester) async {
    addHero('alistair');
    map.perform(
      AddBattleMapToken(
        tokenId: 'genlock',
        kind: BattleMapTokenKind.npc,
        sourceId: 'genlock',
        name: 'Genlock',
      ),
      by: _gm,
    );

    Color ring() => tester
        .widgetList<BattleMapTokenView>(find.byType(BattleMapTokenView))
        .singleWhere((view) => view.isActive)
        .activeColor;

    await pump(tester, gmScreen());
    await tester.activateAt(onScreen(tester, cellOf('genlock')));
    expect(ring(), AppColors.mapActiveNpc);
    await tester.activateAt(onScreen(tester, cellOf('alistair')));
    expect(ring(), AppColors.mapActiveHero);

    await pump(tester, const SizedBox());
    await pump(tester, heroScreen());
    await tester.tapAt(onScreen(tester, cellOf('genlock')));
    await tester.pumpAndSettle();
    expect(ring(), AppColors.mapActive);
  });

  testWidgets('a hero sees who is defeated', (tester) async {
    addHero('alistair');
    map.perform(
      AddBattleMapToken(
        tokenId: 'genlock',
        kind: BattleMapTokenKind.npc,
        sourceId: 'genlock',
        name: 'Genlock',
        health: 5,
        maxHealth: 20,
      ),
      by: _gm,
    );
    await pump(tester, heroScreen());
    final cross = find.byKey(const ValueKey('token-defeated-genlock'));
    expect(cross, findsNothing);

    map.perform(
      const ChangeBattleMapTokenHealth(tokenId: 'genlock', change: -5),
      by: _gm,
    );
    await tester.pumpAndSettle();
    expect(cross, findsOneWidget);
    expect(find.byKey(const ValueKey('token-health-genlock')), findsNothing);
  });

  testWidgets('the game master adds copies of an NPC, removes one, clears '
      'the map after a question', (tester) async {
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

    Future<void> clear() async {
      await tester.tap(find.byTooltip('Clear the map'));
      await tester.pumpAndSettle();
      expect(find.text('Clear the map?'), findsOneWidget);
    }

    const question =
        'All tokens and spell effects will be gone. You cannot bring them back.';
    await clear();
    expect(find.text(question), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(map.map.tokens.single.label, 'Genlock 2');

    map.perform(
      RollInitiative(
        encounterId: 'fight',
        tokenId: map.map.tokens.single.id,
        roll: InitiativeRoll(dice: const [3, 3, 3], modifier: 0),
      ),
      by: _gm,
    );
    await tester.pumpAndSettle();
    await clear();
    expect(find.text('$question The fight will end too.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('battle-map-clear-confirm')));
    await tester.pumpAndSettle();
    expect(map.map.tokens, isEmpty);
  });

  testWidgets('the panel of the game master slides left behind the edge and '
      'back, and the field stays still', (tester) async {
    roster.addAll([Npc().withName('Genlock')]);
    addHero('alistair');
    await pump(tester, gmScreen());

    final hide = find.byTooltip('Hide the list of NPCs and characters');
    final row = find.text('Genlock');
    final field = onScreen(tester, const HexCell(0, 0));
    final rowLeft = tester.getTopLeft(row).dx;
    expect(field.dx, greaterThan(BattleMapGmPanel.width));
    expect(tester.getTopLeft(hide).dx, BattleMapGmPanel.width);

    await tester.tap(hide);
    await tester.pump();
    await tester.pump(RisingDrawer.defaultDuration ~/ 2);
    final show = find.byTooltip('Show the list of NPCs and characters');
    expect(
      tester.getTopLeft(show).dx,
      allOf(greaterThan(0), lessThan(BattleMapGmPanel.width)),
    );
    expect(tester.getTopLeft(row).dx, lessThan(rowLeft));

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(show).dx, 0);
    expect(row.hitTestable(), findsNothing);
    expect(onScreen(tester, const HexCell(0, 0)), field);

    await tester.tap(show);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(row).dx, rowLeft);
    expect(row.hitTestable(), findsOneWidget);
    expect(onScreen(tester, const HexCell(0, 0)), field);
  });

  testWidgets('the field takes a tap where the panel of the game master was', (
    tester,
  ) async {
    addHero('alistair');
    await pump(tester, gmScreen());
    await tester.activateAt(onScreen(tester, cellOf('alistair')));

    String? activeId() =>
        tester.widget<BattleMapView>(find.byType(BattleMapView)).activeTokenId;
    expect(activeId(), 'alistair');

    // The field is moved under the panel, which keeps the taps to itself.
    await tester.dragFrom(const Offset(700, 700), const Offset(-250, 0));
    await tester.pumpAndSettle();
    const place = Offset(200, 500);
    await tester.tapAt(place);
    await tester.pumpAndSettle();
    expect(activeId(), 'alistair');

    await tester.tap(find.byTooltip('Hide the list of NPCs and characters'));
    await tester.pumpAndSettle();
    await tester.tapAt(place);
    await tester.pumpAndSettle();
    expect(activeId(), isNull);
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

  group('action panels', () {
    Widget panelOf(ActionCost cost) =>
        SizedBox(height: 120, child: Text('panel ${cost.name}'));

    // How far the panel of [cost] stands out of its tab, 0 when it is down.
    double heightOf(WidgetTester tester, ActionCost cost) {
      final panel = find.byKey(ValueKey('map-actions-panel-${cost.name}'));
      if (panel.evaluate().isEmpty) return 0;

      final tab = find.byKey(ValueKey('map-actions-tab-${cost.name}'));
      return tester.getRect(tab).top - tester.getRect(panel).top;
    }

    double turnsOf(WidgetTester tester, ActionCost cost) => tester
        .widget<AnimatedRotation>(
          find.descendant(
            of: find.byKey(ValueKey('map-actions-tab-${cost.name}')),
            matching: find.byType(AnimatedRotation),
          ),
        )
        .turns;

    Future<void> tapTab(WidgetTester tester, ActionCost cost) =>
        tester.tap(find.byKey(ValueKey('map-actions-tab-${cost.name}')));

    testWidgets('a tab raises its panel step by step and lowers it back', (
      tester,
    ) async {
      await pump(tester, heroScreen(actionPanelOf: panelOf));

      expect(find.text('MAJOR ACTIONS'), findsOneWidget);
      expect(find.text('MINOR ACTIONS'), findsOneWidget);
      expect(find.text('FREE ACTIONS'), findsOneWidget);
      expect(heightOf(tester, ActionCost.minor), 0);
      expect(turnsOf(tester, ActionCost.minor), 0);
      expect(find.text('panel minor'), findsNothing);

      await tapTab(tester, ActionCost.minor);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final halfway = heightOf(tester, ActionCost.minor);
      expect(halfway, inExclusiveRange(0, 120));

      await tester.pumpAndSettle();
      expect(heightOf(tester, ActionCost.minor), 120);
      expect(turnsOf(tester, ActionCost.minor), 0.5);
      expect(find.text('panel minor'), findsOneWidget);
      expect(heightOf(tester, ActionCost.major), 0);
      expect(heightOf(tester, ActionCost.free), 0);

      await tapTab(tester, ActionCost.minor);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(heightOf(tester, ActionCost.minor), inExclusiveRange(0, 120));

      await tester.pumpAndSettle();
      expect(heightOf(tester, ActionCost.minor), 0);
      expect(turnsOf(tester, ActionCost.minor), 0);
      expect(find.text('panel minor'), findsNothing);
    });

    testWidgets('a raised panel is wider than its tab and stands on it with '
        'the same left edge', (tester) async {
      await pump(tester, heroScreen(actionPanelOf: panelOf));

      final widths = <double>{};
      for (final cost in ActionCost.values) {
        await tapTab(tester, cost);
        await tester.pumpAndSettle();

        final panel = tester.getRect(
          find.byKey(ValueKey('map-actions-panel-${cost.name}')),
        );
        final tab = tester.getRect(
          find.byKey(ValueKey('map-actions-tab-${cost.name}')),
        );
        expect(panel.height, 120);
        expect(panel.left, tab.left);
        expect(panel.width, greaterThan(tab.width));
        expect(panel.bottom, tab.top);
        widths.add(panel.width);
      }
      expect(widths, hasLength(1));
    });

    testWidgets('raising a panel lowers the one that was up', (tester) async {
      await pump(tester, heroScreen(actionPanelOf: panelOf));

      await tapTab(tester, ActionCost.major);
      await tester.pumpAndSettle();
      await tapTab(tester, ActionCost.free);
      await tester.pumpAndSettle();

      expect(heightOf(tester, ActionCost.major), 0);
      expect(turnsOf(tester, ActionCost.major), 0);
      expect(find.text('panel major'), findsNothing);
      expect(heightOf(tester, ActionCost.free), 120);
      expect(turnsOf(tester, ActionCost.free), 0.5);
    });

    testWidgets('a lowered panel lets the field take a tap', (tester) async {
      addHero('alistair');
      await pump(tester, heroScreen(actionPanelOf: panelOf));

      await tapTab(tester, ActionCost.major);
      await tester.pumpAndSettle();
      await tapTab(tester, ActionCost.major);
      await tester.pumpAndSettle();

      final tab = tester.getRect(
        find.byKey(const ValueKey('map-actions-tab-major')),
      );
      final path = tester.hitTestOnBinding(tab.topCenter - const Offset(0, 20));
      expect(
        path.path.map((entry) => entry.target),
        contains(
          tester.renderObject(
            find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.painter is BattleMapGridPainter,
            ),
          ),
        ),
      );
    });

    testWidgets('a list higher than the field scrolls in its panel', (
      tester,
    ) async {
      await pump(
        tester,
        heroScreen(
          actionPanelOf: (cost) =>
              SizedBox(height: 2000, child: Text('panel ${cost.name}')),
        ),
      );
      await tapTab(tester, ActionCost.major);
      await tester.pumpAndSettle();

      final panel = find.byKey(const ValueKey('map-actions-panel-major'));
      final tab = find.byKey(const ValueKey('map-actions-tab-major'));
      expect(tester.getRect(panel).top, greaterThan(0));
      expect(tester.getRect(panel).bottom, tester.getRect(tab).top);

      final scroll = tester.state<ScrollableState>(
        find.descendant(of: panel, matching: find.byType(Scrollable)),
      );
      expect(scroll.position.maxScrollExtent, greaterThan(0));
      await tester.drag(panel, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(scroll.position.pixels, greaterThan(0));
    });

    testWidgets('the game master has no action tabs', (tester) async {
      await pump(tester, gmScreen());

      expect(find.byKey(const ValueKey('map-actions-tab-major')), findsNothing);
    });
  });

  group('reach of an action', () {
    setUp(reporters.clear);

    Future<void> report(
      WidgetTester tester,
      ActionCost cost,
      List<ReachZone> zones,
    ) async {
      reporters[cost]!(zones);
      await tester.pump();
    }

    Widget panelOf(ActionCost cost) => const SizedBox(height: 80);

    const melee = [ReachZone(ReachKind.attack, 2)];
    const backstab = [
      ReachZone(ReachKind.forbidden, 2, fromTurnStart: true),
      ReachZone(ReachKind.move, 8),
      ReachZone(ReachKind.attack, 10),
    ];

    BattleMapReachPainter? painter(WidgetTester tester) {
      final found = find.byKey(const ValueKey('map-reach'));
      if (found.evaluate().isEmpty) return null;
      return tester.widget<CustomPaint>(found).painter as BattleMapReachPainter;
    }

    Future<void> raiseMajor(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
      await tester.pumpAndSettle();
    }

    testWidgets('lights the hexagons around the hero that the raised panel '
        'tells', (tester) async {
      addHero('alistair');
      await pump(tester, heroScreen(actionPanelOf: panelOf));

      await raiseMajor(tester);
      expect(painter(tester), isNull);

      await report(tester, ActionCost.major, melee);
      expect(painter(tester)!.hero, cellOf('alistair'));
      expect(painter(tester)!.zones, melee);

      await report(tester, ActionCost.major, const []);
      expect(painter(tester), isNull);

      await report(tester, ActionCost.major, backstab);
      expect(painter(tester)!.zones, backstab);

      await raiseMajor(tester);
      expect(painter(tester), isNull);
    });

    testWidgets('a new panel starts with none and a lowered one is not heard', (
      tester,
    ) async {
      addHero('alistair');
      await pump(tester, heroScreen(actionPanelOf: panelOf));
      await raiseMajor(tester);
      await report(tester, ActionCost.major, melee);

      await tester.tap(find.byKey(const ValueKey('map-actions-tab-minor')));
      await tester.pump();
      expect(painter(tester), isNull);

      await report(tester, ActionCost.major, backstab);
      expect(painter(tester), isNull);

      await tester.pumpAndSettle();
      await report(tester, ActionCost.minor, melee);
      expect(painter(tester)!.zones, melee);
    });

    testWidgets('gives the panels the other token made active as the target, '
        'and follows it', (tester) async {
      addHero('alistair');
      addHero('morrigan');
      await pump(tester, heroScreen(actionPanelOf: panelOf, turnNumber: 1));
      await raiseMajor(tester);
      expect(targets[ActionCost.major], isNull);

      final start = cellOf('alistair');
      await tester.tapAt(onScreen(tester, cellOf('morrigan')));
      await tester.pumpAndSettle();
      expect(
        targets[ActionCost.major],
        BattleMapTarget(
          tokenId: 'morrigan',
          name: 'morrigan',
          characterId: 'morrigan',
          cell: cellOf('morrigan'),
          hero: start,
          turnStart: start,
        ),
      );

      final to = HexCell(start.column + 4, start.row);
      map.perform(
        MoveBattleMapToken(tokenId: 'alistair', to: to),
        by: _gm,
      );
      await tester.pump();
      expect(targets[ActionCost.major]!.hero, to);
      expect(targets[ActionCost.major]!.turnStart, start);

      map.perform(const RemoveBattleMapToken('morrigan'), by: _gm);
      await tester.pump();
      expect(targets[ActionCost.major], isNull);
    });

    testWidgets('picks the secondary targets of a spell near the active '
        'token, and drops them when another token is made active', (
      tester,
    ) async {
      addHero('alistair');
      addHero('morrigan');
      addHero('leliana');
      addHero('zevran');
      final start = cellOf('alistair');
      final primary = HexCell(start.column + 4, start.row);
      for (final (id, cell) in [
        ('morrigan', primary),
        ('leliana', HexCell(primary.column + 2, primary.row)),
        ('zevran', HexCell(primary.column + 8, primary.row)),
      ]) {
        map.perform(
          MoveBattleMapToken(tokenId: id, to: cell),
          by: _gm,
        );
      }
      await pump(tester, heroScreen(actionPanelOf: panelOf, turnNumber: 1));
      await raiseMajor(tester);
      await tester.tapAt(onScreen(tester, cellOf('morrigan')));
      await tester.pumpAndSettle();

      final counts = <int>[];
      targets[ActionCost.major]!.picking!.start(
        'chain',
        meters: 10,
        max: 1,
        onCount: counts.add,
      );
      await tester.pumpAndSettle();
      expect(targets[ActionCost.major]!.picking!.pickerId, 'chain');

      // Too far from the active token, then the hero and the active token.
      for (final id in ['zevran', 'alistair', 'morrigan']) {
        await tester.tapAt(onScreen(tester, cellOf(id)));
        await tester.pumpAndSettle();
      }
      expect(targets[ActionCost.major]!.secondaries, isEmpty);
      expect(activeTokens(tester), ['morrigan']);

      await tester.tapAt(onScreen(tester, cellOf('leliana')));
      await tester.pumpAndSettle();
      expect(
        targets[ActionCost.major]!.secondaries.map((target) => target.tokenId),
        ['leliana'],
      );
      expect(
        find.byKey(const ValueKey('token-target-number-leliana')),
        findsOneWidget,
      );
      expect(counts, [0, 1]);

      targets[ActionCost.major]!.picking!.stop();
      await tester.pumpAndSettle();
      expect(targets[ActionCost.major]!.picking!.pickerId, isNull);
      expect(targets[ActionCost.major]!.secondaries, hasLength(1));

      // The spell pays for them no more, even once the picking is done.
      await tester.tapAt(onScreen(tester, cellOf('zevran')));
      await tester.pumpAndSettle();
      expect(activeTokens(tester), ['zevran']);
      expect(targets[ActionCost.major]!.secondaries, isEmpty);
      expect(counts, [0, 1, 0]);
    });

    testWidgets('drops a picked target that moves too far from the active '
        'token or leaves the map', (tester) async {
      addHero('alistair');
      addHero('morrigan');
      addHero('leliana');
      addHero('zevran');
      final start = cellOf('alistair');
      final primary = HexCell(start.column + 4, start.row);
      for (final (id, cell) in [
        ('morrigan', primary),
        ('leliana', HexCell(primary.column + 2, primary.row)),
        ('zevran', HexCell(primary.column + 3, primary.row)),
      ]) {
        map.perform(
          MoveBattleMapToken(tokenId: id, to: cell),
          by: _gm,
        );
      }
      await pump(tester, heroScreen(actionPanelOf: panelOf, turnNumber: 1));
      await raiseMajor(tester);
      await tester.tapAt(onScreen(tester, cellOf('morrigan')));
      await tester.pumpAndSettle();

      final counts = <int>[];
      targets[ActionCost.major]!.picking!.start(
        'chain',
        meters: 10,
        max: 5,
        onCount: counts.add,
      );
      await tester.pumpAndSettle();
      for (final id in ['leliana', 'zevran']) {
        await tester.tapAt(onScreen(tester, cellOf(id)));
        await tester.pumpAndSettle();
      }
      expect(counts.last, 2);

      map.perform(
        MoveBattleMapToken(
          tokenId: 'leliana',
          to: HexCell(primary.column + 8, primary.row),
        ),
        by: _gm,
      );
      await tester.pumpAndSettle();
      expect(counts.last, 1);
      expect(
        targets[ActionCost.major]!.secondaries.map((target) => target.tokenId),
        ['zevran'],
      );

      map.perform(const RemoveBattleMapToken('zevran'), by: _gm);
      await tester.pumpAndSettle();
      expect(counts.last, 0);
      expect(targets[ActionCost.major]!.secondaries, isEmpty);
    });

    testWidgets('gives no target for the own token or a hero off the map', (
      tester,
    ) async {
      addHero('alistair');
      addHero('morrigan');
      await pump(tester, heroScreen(actionPanelOf: panelOf));
      await raiseMajor(tester);

      await tester.tapAt(onScreen(tester, cellOf('alistair')));
      await tester.pumpAndSettle();
      expect(activeTokens(tester), ['alistair']);
      expect(targets[ActionCost.major], isNull);

      await tester.tapAt(onScreen(tester, cellOf('morrigan')));
      await tester.pumpAndSettle();
      map.perform(const RemoveBattleMapToken('alistair'), by: _gm);
      await tester.pump();
      expect(activeTokens(tester), ['morrigan']);
      expect(targets[ActionCost.major], isNull);
    });

    testWidgets('lights nothing for a hero off the map', (tester) async {
      await pump(tester, heroScreen(actionPanelOf: panelOf));

      await raiseMajor(tester);
      await report(tester, ActionCost.major, melee);
      expect(painter(tester), isNull);
    });

    testWidgets('keeps where the hero stood when the turn started until the '
        'next one', (tester) async {
      addHero('alistair');
      final start = cellOf('alistair');
      await pump(tester, heroScreen(actionPanelOf: panelOf, turnNumber: 1));
      await raiseMajor(tester);
      await report(tester, ActionCost.major, backstab);
      expect(painter(tester)!.turnStart, start);

      final to = HexCell(start.column + 3, start.row);
      map.perform(
        MoveBattleMapToken(tokenId: 'alistair', to: to),
        by: _gm,
      );
      await tester.pump();
      expect(painter(tester)!.hero, to);
      expect(painter(tester)!.turnStart, start);

      await pump(tester, heroScreen(actionPanelOf: panelOf, turnNumber: 2));
      expect(painter(tester)!.turnStart, to);
    });

    group('a hexagon', () {
      const hero = HexCell(10, 10);
      const start = HexCell(6, 10);

      test('is in the nearest zone that reaches it', () {
        const painter = BattleMapReachPainter(
          hero: hero,
          turnStart: hero,
          zones: [
            ReachZone(ReachKind.attack, 2),
            ReachZone(ReachKind.farAttack, 6),
          ],
        );

        expect(painter.kindOf(hero), isNull);
        expect(painter.kindOf(const HexCell(11, 10)), ReachKind.attack);
        expect(painter.kindOf(const HexCell(12, 10)), ReachKind.farAttack);
        expect(painter.kindOf(const HexCell(13, 10)), ReachKind.farAttack);
        expect(painter.kindOf(const HexCell(14, 10)), isNull);
      });

      test('is forbidden next to where the turn started, over the rest', () {
        const painter = BattleMapReachPainter(
          hero: hero,
          turnStart: start,
          zones: backstab,
        );

        expect(painter.kindOf(const HexCell(5, 10)), ReachKind.forbidden);
        expect(painter.kindOf(const HexCell(11, 10)), ReachKind.move);
        expect(painter.kindOf(const HexCell(15, 10)), ReachKind.attack);
        expect(painter.kindOf(const HexCell(16, 10)), isNull);
      });
    });
  });
}
