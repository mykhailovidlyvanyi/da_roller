//test/screens/initiative_strip_test.dart

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';

import '../helpers/npcs.dart';
import '../helpers/token_taps.dart';

const _gm = BattleMapActor.gameMaster();

void main() {
  late BattleMapController map;
  late NpcRosterController npcs;
  late RollHistoryController history;
  late DeviceHeroes heroes;
  late EncounterTurnsController turns;
  late Character hero;
  final rolls = TurnRolls();

  void build() {
    map = BattleMapController();
    npcs = NpcRosterController()..addAll([sampleNpc()]);
    history = RollHistoryController();
    hero = Character(info: const CharacterInfo(name: 'Aria'));
    heroes = DeviceHeroes()
      ..source = ((id) => id == hero.id ? hero : null)
      ..onChanged = ((changed) => hero = changed)
      ..turnRolls = ((_) => rolls);
    turns = EncounterTurnsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      rollHistory: history,
    );
    addTearDown(() {
      turns.dispose();
      history.dispose();
      npcs.dispose();
      map.dispose();
    });
  }

  Finder key(String value) => find.byKey(ValueKey(value));
  Finder inStrip(Finder finder) =>
      find.descendant(of: key('initiative-strip'), matching: finder);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  String addHero() {
    map.perform(
      AddBattleMapToken(
        kind: BattleMapTokenKind.hero,
        sourceId: hero.id,
        name: 'Aria',
      ),
      by: BattleMapActor.hero(hero.id),
    );
    return map.map.heroToken(hero.id)!.id;
  }

  String addNpc([String name = 'Warden', String? sourceId]) {
    map.perform(
      AddBattleMapToken(
        kind: BattleMapTokenKind.npc,
        sourceId: sourceId ?? npcs.npcs.first.id,
        name: name,
        health: 30,
        maxHealth: 30,
      ),
      by: _gm,
    );
    return map.map.tokens.last.id;
  }

  void roll(String tokenId, List<int> dice, {bool hidesDetails = false}) =>
      map.perform(
        RollInitiative(
          tokenId: tokenId,
          roll: InitiativeRoll(
            dice: dice,
            modifier: 3,
            hidesDetails: hidesDetails,
          ),
        ),
        by: _gm,
      );

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(1280, 1000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Battle map'));
    await tester.pumpAndSettle();
  }

  Future<void> pumpHero(WidgetTester tester, {Size? size}) => pump(
    tester,
    GameScreen(
      character: hero,
      onCharacterChanged: (changed) => hero = changed,
      onBackToCharacters: () {},
      rollHistory: history,
      battleMap: map,
      heroById: heroes.byId,
      turnRolls: rolls,
      turns: turns,
      diceRoller: (roll) async => [3, 3, 5].take(roll.diceCount).toList(),
    ),
    size: size ?? const Size(1280, 1000),
  );

  Future<void> pumpGameMaster(WidgetTester tester) => pump(
    tester,
    DmScreen(
      roster: npcs,
      rollHistory: history,
      battleMap: map,
      heroById: heroes.byId,
      turns: turns,
      diceRoller: (roll) async => [2, 3, 4].take(roll.diceCount).toList(),
    ),
  );

  List<String> order() => [
    for (final (combatant: _, :token) in map.map.turnOrder) token.id,
  ];

  testWidgets('a player rolls, waits for the game master and ends their turn', (
    tester,
  ) async {
    build();
    final own = addHero();
    final npc = addNpc();
    await pumpHero(tester);
    expect(inStrip(key('roll-initiative')), findsOneWidget);
    expect(inStrip(find.byType(BattleMapTokenView)), findsNothing);

    await tap(tester, inStrip(key('roll-initiative')));
    expect(key('initiative-token-$own'), findsOneWidget);
    expect(key('initiative-waiting-$npc'), findsOneWidget);
    expect(inStrip(find.text('no roll')), findsOneWidget);
    expect(
      inStrip(find.text('Waiting for the fight to begin')),
      findsOneWidget,
    );
    expect(key('action-counter').hitTestable(), findsOneWidget);
    // Only the game master leads the fight.
    for (final button in ['begin', 'next', 'back', 'end', 'edit-$own']) {
      expect(key('initiative-$button'), findsNothing);
    }

    roll(npc, [1, 1, 1]);
    map.perform(const BeginEncounter(), by: _gm);
    await tester.pumpAndSettle();
    expect(inStrip(find.text('Your turn')), findsOneWidget);
    expect(key('new-turn'), findsNothing);

    await tap(tester, inStrip(key('end-turn')));
    expect(map.map.currentToken!.id, npc);
    expect(key('end-turn'), findsNothing);
    expect(inStrip(find.text('Warden')), findsOneWidget);
    expect(key('action-counter').hitTestable(), findsNothing);
  });

  testWidgets('a hero alone on the map practises without the game master', (
    tester,
  ) async {
    build();
    addHero();
    await pumpHero(tester);
    await tap(tester, key('roll-initiative'));
    hero.combat.useAction(ActionCost.major);
    await tap(tester, inStrip(key('end-turn')));

    expect(hero.combat.majorActionsUsed, 0);
    expect(map.map.encounter!.hasBegun, isFalse);

    // With somebody else there they wait for the fight.
    addNpc();
    await tester.pumpAndSettle();
    expect(key('end-turn').hitTestable(), findsNothing);
    expect(
      inStrip(find.text('Waiting for the fight to begin')),
      findsOneWidget,
    );
  });

  testWidgets('the NPC whose turn comes is the active one', (tester) async {
    build();
    npcs.addAll([sampleNpc(), sampleNpc()]);
    final first = addNpc();
    final own = addHero();
    final second = addNpc('Genlock', npcs.npcs.last.id);
    roll(first, [6, 6, 6]);
    roll(own, [5, 5, 5]);
    roll(second, [1, 1, 1]);
    await pumpGameMaster(tester);
    BattleMapTokenMark? markOf(String id) => tester
        .widget<BattleMapTokenView>(
          find.descendant(
            of: key('initiative-token-$id'),
            matching: find.byType(BattleMapTokenView),
          ),
        )
        .mark;

    await tap(tester, key('initiative-begin'));
    expect(markOf(first), BattleMapTokenMark.roller);

    // The turn of a hero leaves the choice as it is.
    await tap(tester, key('initiative-next'));
    expect(markOf(first), BattleMapTokenMark.roller);

    // Passed while the sheets were open.
    await tap(tester, find.byType(BackButton));
    map.perform(EndTurn(map.map.encounter!.turn), by: _gm);
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Battle map'));
    expect(markOf(second), BattleMapTokenMark.roller);
    expect(npcs.selected!.id, npcs.npcs.last.id);

    // Another one chosen in the same turn stays.
    await tester.activateAt(tester.getCenter(key('initiative-token-$first')));
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.byTooltip('Battle map'));
    expect(markOf(first), BattleMapTokenMark.roller);
  });

  testWidgets('a right click on a token opens the menu of the game master', (
    tester,
  ) async {
    build();
    npcs.addAll([sampleNpc()]);
    final npc = addNpc();
    roll(npc, [1, 2, 3]);
    await pumpGameMaster(tester);

    await tester.tap(
      key('initiative-token-$npc'),
      buttons: kSecondaryMouseButton,
    );
    await tester.pumpAndSettle();
    expect(find.text('Set the total'), findsOneWidget);
  });

  testWidgets('a hero without a token counts their turns on the sheet only', (
    tester,
  ) async {
    build();
    await pumpHero(tester);
    expect(key('roll-initiative').hitTestable(), findsNothing);

    await tap(tester, find.byType(BackButton));
    await tap(tester, key('roll-initiative'));
    expect(key('new-turn'), findsOneWidget);

    await tap(tester, find.byTooltip('Battle map'));
    for (final button in ['new-turn', 'end-encounter', 'action-counter']) {
      expect(key(button).hitTestable(), findsNothing);
    }
  });

  testWidgets('a player sees only the total of a hidden roll', (tester) async {
    build();
    addHero();
    final open = addNpc();
    final hidden = addNpc();
    roll(open, [6, 6, 5]);
    roll(hidden, [2, 3, 4], hidesDetails: true);
    await pumpHero(tester);

    expect(find.byTooltip('Warden: 6, 6, 5, +3 = 20'), findsOneWidget);
    expect(find.byTooltip('Warden 2: 12'), findsOneWidget);
  });

  testWidgets(
    'the game master begins the fight, passes the turns and ends it',
    (tester) async {
      build();
      final own = addHero();
      roll(own, [5, 5, 5]);
      await pumpGameMaster(tester);
      expect(inStrip(find.text('Begin the fight when ready')), findsOneWidget);
      await tap(tester, key('initiative-begin'));
      expect(map.map.currentToken!.id, own);
      expect(inStrip(find.text('Next turn')), findsOneWidget);

      await tap(tester, key('initiative-next'));
      expect(inStrip(find.text('Round 2')), findsOneWidget);
      await tap(tester, key('initiative-back'));
      expect(inStrip(find.text('Round 1')), findsOneWidget);

      await tap(tester, key('initiative-end'));
      await tap(tester, key('initiative-end-confirm'));
      expect(map.map.encounter, isNull);
      expect(hero.combat.isInEncounter, isFalse);
    },
  );

  for (final (width, isTitled, isInBar) in [
    (1280.0, true, true),
    (800.0, false, true),
    (600.0, true, false),
  ]) {
    testWidgets('fits the top of a screen $width wide', (tester) async {
      build();
      roll(addHero(), [3, 3, 3]);
      for (var i = 0; i < 6; i++) {
        roll(addNpc(), [i % 6 + 1, 2, 2]);
      }
      map.perform(const BeginEncounter(), by: _gm);
      await pumpHero(tester, size: Size(width, 1000));

      expect(find.text('Battle map'), isTitled ? findsOneWidget : findsNothing);
      final back = tester.getRect(find.byType(BackButton));
      final strip = tester.getRect(key('initiative-strip'));
      expect(strip.top < back.bottom, isInBar);
      expect(strip.right, lessThanOrEqualTo(width));
      if (width != 800) {
        expect(strip.center.dx, moreOrLessEquals(width / 2, epsilon: 1));
      }
    });
  }

  testWidgets('shows five tokens at once and scrolls to the others', (
    tester,
  ) async {
    build();
    final ids = [for (var i = 0; i < 5; i++) addNpc()];
    for (final id in ids) {
      roll(id, [2, 2, 2]);
    }
    await pumpGameMaster(tester);
    final list = inStrip(find.byType(Scrollable));
    ScrollPosition position() =>
        tester.state<ScrollableState>(list.first).position;
    expect(position().maxScrollExtent, 0);

    final last = addNpc();
    await tester.pumpAndSettle();
    expect(key('initiative-token-$last').hitTestable(), findsNothing);

    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: tester.getCenter(list.first),
        scrollDelta: const Offset(0, 200),
      ),
    );
    await tester.pumpAndSettle();
    expect(key('initiative-token-$last').hitTestable(), findsOneWidget);

    await tester.drag(
      list.first,
      const Offset(300, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(position().pixels, 0);
  });

  testWidgets('a player who has not rolled does it in the top bar', (
    tester,
  ) async {
    build();
    final own = addHero();
    final npc = addNpc();
    await pumpHero(tester);
    expect(find.text('no roll'), findsNothing);

    roll(npc, [6, 6, 6]);
    await tester.pumpAndSettle();
    await tap(tester, key('roll-initiative'));

    expect(order(), [npc, own]);
    expect(key('roll-initiative'), findsNothing);
  });

  testWidgets('scrolls to the one whose turn has come', (tester) async {
    build();
    final ids = [for (var i = 0; i < 30; i++) addNpc()];
    for (final id in ids) {
      roll(id, [2, 2, 2]);
    }
    await pumpGameMaster(tester);
    map.perform(const BeginEncounter(), by: _gm);
    for (var i = 0; i < 25; i++) {
      map.perform(EndTurn(map.map.encounter!.turn), by: _gm);
    }
    await tester.pumpAndSettle();

    expect(key('initiative-token-${ids[25]}').hitTestable(), findsOneWidget);
  });

  testWidgets('a copy of an NPC rolls for its own place', (tester) async {
    build();
    final first = addNpc();
    final second = addNpc();
    roll(first, [1, 1, 1]);
    await pumpGameMaster(tester);

    // A tap in the order chooses the token as one on the field does.
    await tester.activateAt(tester.getCenter(key('initiative-token-$second')));
    await tap(tester, key('roll-initiative'));
    expect(order(), [second, first]);

    await tap(tester, key('initiative-begin'));
    // The turn of an NPC is that of the game master.
    await tap(tester, inStrip(find.text('End turn')));
    expect(map.map.currentToken!.id, first);
  });

  testWidgets('the game master settles a tie and sets a total', (tester) async {
    build();
    npcs.addAll([sampleNpc()]);
    final first = addNpc();
    final second = addNpc('Genlock', npcs.npcs.last.id);
    roll(first, [2, 2, 2]);
    roll(second, [2, 2, 2]);
    await pumpGameMaster(tester);
    expect(key('initiative-tie-$first'), findsOneWidget);

    await tap(tester, key('initiative-edit-$first'));
    await tap(tester, find.text('Keep this order'));
    expect(key('initiative-tie-$first'), findsNothing);
    expect(order(), [first, second]);

    await tap(tester, key('initiative-edit-$second'));
    await tap(tester, find.text('Set the total'));
    await tester.enterText(key('initiative-total'), '15');
    await tap(tester, key('initiative-total-save'));
    expect(order(), [second, first]);
    expect(find.byTooltip('Genlock: 15 (set by the GM)'), findsOneWidget);

    await tap(tester, key('initiative-edit-$first'));
    await tap(tester, find.text('Seize the initiative'));
    expect(order(), [first, second]);
  });

  testWidgets('the game master drags a token to another place', (tester) async {
    build();
    final ids = [for (var i = 0; i < 3; i++) addNpc()];
    for (final (index, id) in ids.indexed) {
      roll(id, [5 - index, 2, 2]);
    }
    await pumpGameMaster(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(key('initiative-token-${ids.first}')),
    );
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(16, 0));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(order(), [ids[1], ids[2], ids[0]]);
  });

  testWidgets('a hero seizes the initiative with the stunt', (tester) async {
    build();
    final own = addHero();
    final npc = addNpc();
    roll(own, [1, 1, 1]);
    roll(npc, [6, 6, 6]);
    // Doubles with 6 on the Dragon Die.
    await pump(
      tester,
      GameScreen(
        character: hero,
        onCharacterChanged: (changed) => hero = changed,
        onBackToCharacters: () {},
        rollHistory: history,
        battleMap: map,
        heroById: heroes.byId,
        turnRolls: rolls,
        turns: turns,
        diceRoller: (roll) async => [3, 3, 6].take(roll.diceCount).toList(),
      ),
    );
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.byTooltip('Roll attack').first);
    if (key('stunt_seize_the_initiative').evaluate().isEmpty) {
      await tap(tester, find.byTooltip('Show stunts'));
    }
    await tap(tester, key('start-effect-seize_the_initiative'));

    expect(order(), [own, npc]);
    expect(
      tester
          .widget<TextButton>(key('start-effect-seize_the_initiative'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('a token at 0 Health is grey in the order and is skipped', (
    tester,
  ) async {
    build();
    final ids = [for (var i = 0; i < 2; i++) addNpc()];
    roll(ids[0], [5, 5, 5]);
    roll(ids[1], [1, 1, 1]);
    map
      ..perform(
        ChangeBattleMapTokenHealth(tokenId: ids[0], change: -30),
        by: _gm,
      )
      ..perform(const BeginEncounter(), by: _gm);
    await pumpGameMaster(tester);

    expect(map.map.currentToken!.id, ids[1]);
    final view = tester.widget<BattleMapTokenView>(
      find.descendant(
        of: key('initiative-token-${ids[0]}'),
        matching: find.byType(BattleMapTokenView),
      ),
    );
    expect(view.token.isDefeated, isTrue);
  });
}
