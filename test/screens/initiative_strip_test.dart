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
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/battle_map_view.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

import '../helpers/npcs.dart';
import '../helpers/token_taps.dart';
import '../repositories/fake_battle_map_table.dart';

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
    hero = Character(
      status: CharacterStatus.completed,
      info: const CharacterInfo(name: 'Aria'),
    );
    heroes = DeviceHeroes()
      ..source = ((id) => id == hero.id ? hero : null)
      ..everyone = (() => [hero])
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

  bool isActive(WidgetTester tester, Finder button) =>
      switch (tester.widget(button)) {
        IconButton(:final onPressed) => onPressed != null,
        ButtonStyleButton(:final onPressed) => onPressed != null,
        final other => throw StateError('$other is no button'),
      };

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

    // The major action is left.
    await tap(tester, inStrip(key('end-turn')));
    await tap(tester, find.text('Cancel'));
    expect(map.map.currentToken!.id, own);
    await tap(tester, inStrip(key('end-turn')));
    await tap(tester, key('end-turn-confirm'));
    expect(map.map.currentToken!.id, npc);
    // They stay in their places, and tell why they do nothing.
    for (final button in ['end-turn', 'rewind-turn']) {
      expect(isActive(tester, inStrip(key(button))), isFalse);
    }
    expect(inStrip(find.byTooltip('Turn: Warden')), findsOneWidget);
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
    await tap(tester, key('end-turn-confirm'));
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
      await tap(tester, key('end-turn-confirm'));
      expect(inStrip(find.text('Round 2')), findsOneWidget);
      await tap(tester, key('initiative-back'));
      expect(inStrip(find.text('Round 1')), findsOneWidget);

      await tap(tester, key('initiative-end'));
      await tap(tester, key('initiative-end-confirm'));
      expect(map.map.encounter, isNull);
      expect(hero.combat.isInEncounter, isFalse);
    },
  );

  testWidgets('a rewind of the turn shows on the open sheet', (tester) async {
    build();
    final own = addHero();
    final npc = addNpc();
    roll(own, [5, 5, 5]);
    roll(npc, [1, 1, 1]);
    map.perform(const BeginEncounter(), by: _gm);
    await pumpHero(tester);
    final start = map.map.tokenById(own)!.cell;

    for (var time = 1; time <= 2; time++) {
      if (key('action-perform-defend').evaluate().isEmpty) {
        await tap(tester, key('map-actions-tab-major'));
      }
      await tap(tester, key('action-perform-defend'));
      expect(hero.combat.effects, isNotEmpty);
      map.perform(
        MoveBattleMapToken(tokenId: own, to: const HexCell(9, 9)),
        by: _gm,
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('0/1 major', findRichText: true),
        findsOneWidget,
      );

      await tap(tester, inStrip(key('rewind-turn')));
      await tap(tester, key('rewind-turn-confirm'));
      expect(hero.combat.majorActionsUsed, 0);
      expect(hero.combat.effects, isEmpty);
      expect(
        find.textContaining('0/1 major', findRichText: true),
        findsNothing,
      );
      expect(map.map.tokenById(own)!.cell, start);
    }

    // Nothing is lost with a turn whose major action is used.
    await tap(tester, key('action-perform-defend'));
    await tap(tester, inStrip(key('end-turn')));
    expect(map.map.currentToken!.id, npc);
    expect(isActive(tester, inStrip(key('rewind-turn'))), isFalse);
  });

  Finder spinner() => key('awaited-spinner');

  testWidgets(
    'a spinner in the button waits for the table',
    (tester) async {
      build();
      final own = addHero();
      roll(own, [5, 5, 5]);
      map.perform(const BeginEncounter(), by: _gm);
      final exchange = FakeBattleMapTable().join('aria');
      map.connect(exchange);
      await pumpHero(tester);
      map.perform(EndTurn(map.map.encounter!.turn), by: _gm);
      await tester.pumpAndSettle();

      // What the button paints, not the room for the finger.
      Rect paintedOf(Finder button) => tester.getRect(
        find.descendant(of: button, matching: find.byType(Material)).first,
      );
      Future<void> check(Finder Function(String name) find) async {
        for (final name in ['rewind-turn', 'end-turn']) {
          final button = find(name);
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          final before = (tester.getRect(button), paintedOf(button));
          final turn = map.map.encounter!.turn;
          exchange.hold();
          await tap(tester, button);
          await tester.tap(key('$name-confirm'));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));

          expect(spinner(), findsWidgets);
          expect((tester.getRect(button), paintedOf(button)), before);
          expect(map.map.encounter!.turn, turn);
          exchange.release();
          await tester.pumpAndSettle();
          expect(spinner(), findsNothing);
          expect(map.map.encounter!.turn, turn + 1);
        }
      }

      await check((name) => inStrip(key(name)));
      await tap(tester, find.byType(BackButton));
      await check((name) => key(name));

      exchange.isBroken = true;
      await tap(tester, key('rewind-turn'));
      await tap(tester, key('rewind-turn-confirm'));
      expect(
        find.text('The turn was not taken back. Try again'),
        findsOneWidget,
      );
      await tap(tester, key('end-turn'));
      await tap(tester, key('end-turn-confirm'));
      expect(find.text('The turn was not ended. Try again'), findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('the end of the fight waits for the table', (tester) async {
    build();
    roll(addHero(), [5, 5, 5]);
    map.perform(const BeginEncounter(), by: _gm);
    final exchange = FakeBattleMapTable().join('gm');
    map.connect(exchange);
    await pumpGameMaster(tester);
    final before = tester.getRect(key('initiative-end'));

    exchange.isBroken = true;
    await tap(tester, key('initiative-end'));
    await tap(tester, key('initiative-end-confirm'));
    expect(find.text('The fight was not ended. Try again'), findsOneWidget);
    expect(hero.combat.isInEncounter, isTrue);

    exchange
      ..isBroken = false
      ..hold();
    await tap(tester, key('initiative-end'));
    await tester.tap(key('initiative-end-confirm'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(spinner(), findsOneWidget);
    expect(tester.getRect(key('initiative-end')), before);
    expect(isActive(tester, key('initiative-next')), isFalse);
    expect(isActive(tester, inStrip(key('rewind-turn'))), isFalse);

    exchange.release();
    await tester.pumpAndSettle();
    expect(map.map.encounter, isNull);
    expect(hero.combat.isInEncounter, isFalse);
  });

  testWidgets('the fight does not end while the end of a turn waits', (
    tester,
  ) async {
    build();
    roll(addHero(), [5, 5, 5]);
    map.perform(const BeginEncounter(), by: _gm);
    final exchange = FakeBattleMapTable().join('gm');
    map.connect(exchange);
    await pumpGameMaster(tester);
    map.perform(EndTurn(map.map.encounter!.turn), by: _gm);
    await tester.pumpAndSettle();
    bool canEnd() => isActive(tester, key('initiative-end'));
    expect(canEnd(), isTrue);

    exchange.hold();
    turns
        .endOf(by: _gm)!
        .ask(confirm: () async => true, onFailed: () => fail('not ended'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(canEnd(), isFalse);
    expect(isActive(tester, inStrip(key('rewind-turn'))), isFalse);

    exchange.release();
    await tester.pumpAndSettle();
    expect(canEnd(), isTrue);
    expect(isActive(tester, inStrip(key('rewind-turn'))), isTrue);
  });

  testWidgets('no hero levels up while a fight goes on', (tester) async {
    build();
    hero = hero.copyWith(level: 1);
    // The hero is not in the order.
    roll(addNpc(), [5, 5, 5]);
    await pumpHero(tester);
    await tap(tester, find.byType(BackButton));
    bool canLevelUp() => isActive(tester, key('level-up-button'));
    expect(canLevelUp(), isTrue);

    map.perform(const BeginEncounter(), by: _gm);
    await tester.pumpAndSettle();
    expect(canLevelUp(), isFalse);
    expect(
      find.byTooltip('The level cannot be raised during a fight'),
      findsOneWidget,
    );

    map.perform(const EndEncounter(), by: _gm);
    await tester.pumpAndSettle();
    expect(canLevelUp(), isTrue);

    // The fight of a hero without a token.
    await tap(tester, key('roll-initiative'));
    expect(canLevelUp(), isFalse);
  });

  testWidgets('an open level up waits for the end of the fight', (
    tester,
  ) async {
    build();
    hero = hero.copyWith(level: 1);
    roll(addNpc(), [5, 5, 5]);
    await pumpHero(tester);
    await tap(tester, find.byType(BackButton));
    await tap(tester, key('level-up-button'));
    Finder waiting() =>
        find.byTooltip('The level cannot be raised during a fight');
    expect(waiting(), findsNothing);

    map.perform(const BeginEncounter(), by: _gm);
    await tester.pumpAndSettle();
    // Level up and Level up once more.
    expect(waiting(), findsNWidgets(2));

    map.perform(const EndEncounter(), by: _gm);
    await tester.pumpAndSettle();
    expect(waiting(), findsNothing);
  });

  testWidgets('a dialog open during a rewind changes only its own value', (
    tester,
  ) async {
    build();
    final own = addHero();
    final npc = addNpc();
    roll(npc, [6, 6, 6]);
    roll(own, [1, 1, 1]);
    map.perform(const BeginEncounter(), by: _gm);
    await pumpHero(tester);
    await tap(tester, find.byType(BackButton));
    hero.combat.takeDamage(10);

    final card = key('combat_defence');
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pump(kDoubleTapMinTime);
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.enterText(key('combat-value-custom'), '1');
    await tester.pump();
    turns.rewindOf(by: _gm)!.ask(() {});
    await tester.pumpAndSettle();
    await tap(tester, key('combat-value-save'));
    await tap(tester, key('combat-value-confirm'));

    expect(hero.combat.currentHealth, 30);
    expect(hero.combat.customValue(CombatStat.defence), 1);
  });

  testWidgets('a rewind shows in the open form of an NPC', (tester) async {
    build();
    npcs.setSaved(npcs.npcs.first.id, saved: false);
    roll(addNpc(), [6, 6, 6]);
    map.perform(const BeginEncounter(), by: _gm);
    await pumpGameMaster(tester);
    await tap(tester, find.byType(BackButton));
    String shown() => tester
        .widget<EditableText>(
          find.descendant(
            of: key('npc-defense'),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;
    final before = shown();

    await tester.ensureVisible(key('npc-defense'));
    await tester.enterText(key('npc-defense'), '19');
    await tester.pumpAndSettle();
    expect(npcs.npcs.first.defenseOverride, 19);
    expect(shown(), '19');
    turns.rewindOf(by: _gm)!.ask(() {});
    await tester.pumpAndSettle();
    expect(shown(), before);
  });

  testWidgets('the game master takes back the turn of an NPC that hit another '
      'one', (tester) async {
    build();
    final first = addNpc();
    final second = addNpc();
    roll(first, [5, 5, 5]);
    roll(second, [1, 1, 1]);
    map
      ..perform(
        MoveBattleMapToken(tokenId: first, to: const HexCell(12, 8)),
        by: _gm,
      )
      ..perform(
        MoveBattleMapToken(tokenId: second, to: const HexCell(13, 8)),
        by: _gm,
      )
      ..perform(const BeginEncounter(), by: _gm);
    await pump(
      tester,
      DmScreen(
        roster: npcs,
        rollHistory: history,
        battleMap: map,
        heroById: heroes.byId,
        turns: turns,
        diceRoller: (roll) async => [6, 6, 6].take(roll.diceCount).toList(),
      ),
      size: const Size(1600, 1600),
    );
    await tap(tester, find.byTooltip('Hide the list of NPCs and characters'));

    for (var time = 1; time <= 2; time++) {
      await tester.targetAt(
        tester.getCenter(
          find.descendant(
            of: find.byType(BattleMapView),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is BattleMapTokenView && widget.token.id == second,
            ),
          ),
        ),
      );
      if (key('action-attack-melee_attack').evaluate().isEmpty) {
        await tap(tester, key('map-actions-tab-major'));
      }
      await tap(tester, key('action-attack-melee_attack'));
      await tap(tester, key('action-damage-melee_attack'));
      expect(map.map.tokenById(second)!.health, lessThan(30));
      expect(npcs.turnRollsOf(first).attacks.isEmpty, isFalse);
      expect(history.entries.last.isRewound, isFalse);
      DicePanel panel() => tester.widget<DicePanel>(find.byType(DicePanel));
      expect(panel().controller.stuntPoints, isNotNull);

      await tap(tester, inStrip(key('rewind-turn')));
      await tap(tester, key('rewind-turn-confirm'));
      expect(map.map.tokenById(second)!.health, 30);
      expect(npcs.turnRollsOf(first).attacks.isEmpty, isTrue);
      expect(panel().controller.stuntPoints, isNull);
      expect(panel().controller.currentResult, isNull);
      expect(
        npcs
            .copyOf(map.map.tokenById(first)!)!
            .character
            .combat
            .majorActionsUsed,
        0,
      );
      expect(history.entries.every((entry) => entry.isRewound), isTrue);
    }
  });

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
    await tap(tester, key('end-turn-confirm'));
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
