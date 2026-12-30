//test/screens/spell_deaths_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_deaths_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/screens/dm_screen.dart';

import '../helpers/npcs.dart';

// The deaths some spells answer to on the screen of the game master, who has three
// Wardens in a row. Aria is a hero of another device.
void main() {
  const gm = BattleMapActor.gameMaster();

  late BattleMapController map;
  late RollHistoryController history;
  late TargetTestsController tests;
  late NpcRosterController npcs;
  late DeviceHeroes heroes;
  late SpellEffectsController effects;
  late SpellDeathsController deaths;

  setUp(() {
    map = BattleMapController();
    history = RollHistoryController();
    tests = TargetTestsController();
    npcs = NpcRosterController();
    heroes = DeviceHeroes();
    effects = SpellEffectsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      tests: tests,
    );
    deaths = SpellDeathsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      tests: tests,
    );
  });
  tearDown(() {
    deaths.dispose();
    effects.dispose();
    npcs.dispose();
    map.dispose();
    history.dispose();
    tests.dispose();
  });

  Finder key(String name) => find.byKey(ValueKey(name));

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  void put(String spellId, {required String by, required String on}) =>
      map.perform(
        PutSpellEffects([
          SpellEffect(
            castId: 'cast-$spellId',
            spellId: spellId,
            casterId: by,
            targetId: on,
            magic: 4,
            spellpower: 14,
            willpower: 3,
            span: SpellEffectSpan.untilRemoved,
          ),
        ]),
        by: gm,
      );

  Future<void> open(WidgetTester tester, {Locale? locale}) async {
    tester.view.physicalSize = const Size(1600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    npcs.addAll([sampleNpc()]);
    for (final (index, id) in ['w1', 'w2', 'w3', 'h'].indexed) {
      final isHero = id == 'h';
      map
        ..perform(
          AddBattleMapToken(
            tokenId: id,
            kind: isHero ? BattleMapTokenKind.hero : BattleMapTokenKind.npc,
            sourceId: isHero ? 'aria' : npcs.npcs.single.id,
            name: isHero ? 'Aria' : 'Warden',
            health: isHero ? null : 30,
            maxHealth: isHero ? null : 30,
          ),
          by: gm,
        )
        ..perform(
          MoveBattleMapToken(tokenId: id, to: HexCell(12 + index, 8)),
          by: gm,
        );
    }
    await tester.pumpWidget(
      UserPreferencesScope(
        controller: UserPreferencesController(),
        child: MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: DmScreen(
            roster: npcs,
            rollHistory: history,
            battleMap: map,
            targetTests: tests,
            spellEffects: effects,
            spellDeaths: deaths,
            diceRoller: (roll) async => List.filled(roll.diceCount, 6),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  void kill(String id) => map.perform(
    SetBattleMapTokenHealth(tokenId: id, health: 0, maxHealth: 30),
    by: gm,
  );

  testWidgets('the panel tells what will happen and to whom, and after the '
      'confirmation asks for the roll of the blast', (tester) async {
    await open(tester);
    put('virulent_walking_bomb', by: 'w2', on: 'w1');
    put('spirit_mark', by: 'w2', on: 'w1');
    kill('w1');
    await settle(tester);

    expect(find.text('Warden dies'), findsOne);
    expect(find.text('Explodes for 2d6 damage: Warden 2, Warden 3'), findsOne);
    expect(
      find.text('A spirit rises and fights for Warden 2, rounds: 3'),
      findsOne,
    );

    await tap(tester, key('confirm-death'));
    expect(key('spell-deaths-panel'), findsNothing);
    expect(
      map.map.tokens.where((token) => token.isSpirit).single.name,
      'Warden (spirit)',
    );
    expect(find.text('Warden explodes. Hit: Warden 2, Warden 3'), findsOne);

    await tap(tester, find.text('Damage 2d6'));
    for (final id in ['w2', 'w3']) {
      expect(map.map.tokenById(id)!.health, lessThan(30));
    }
    // Both have to make the test of the blast.
    expect(find.text('Test against spellpower 12'), findsNWidgets(2));
  });

  testWidgets('a declined death is asked about no more', (tester) async {
    await open(tester);
    put('virulent_walking_bomb', by: 'w2', on: 'w1');
    kill('w1');
    await settle(tester);
    await tap(tester, key('decline-death'));

    expect(key('spell-deaths-panel'), findsNothing);
    expect(key('spell-turn-panel'), findsNothing);
  });

  testWidgets('two deaths are asked about in turn', (tester) async {
    await open(tester);
    put('virulent_walking_bomb', by: 'w3', on: 'w1');
    put('death_magic', by: 'w3', on: 'w3');
    kill('w1');
    kill('w2');
    await settle(tester);
    expect(find.text('Warden dies'), findsOne);
    expect(find.text('Warden 2 dies'), findsNothing);

    await tap(tester, key('decline-death'));
    expect(find.text('Warden 2 dies'), findsOne);
  });

  testWidgets('the mage picks where the swarm goes on', (tester) async {
    await open(tester);
    map.perform(
      const SetBattleMapTokenSide(tokenId: 'w3', side: BattleMapSide.players),
      by: gm,
    );
    put('stinging_swarm', by: 'w3', on: 'w1');
    kill('w1');
    await settle(tester);
    await tap(tester, key('confirm-death'));
    await tap(
      tester,
      find.descendant(
        of: key('spell-turn-panel'),
        matching: find.widgetWithText(OutlinedButton, 'Warden 2'),
      ),
    );

    expect(map.map.effects.single.targetId, 'w2');
    expect(key('spell-turn-panel'), findsNothing);
  });

  testWidgets('the game master marks a hero dead in the panel of the map', (
    tester,
  ) async {
    await open(tester, locale: const Locale('uk'));
    await tap(tester, find.byTooltip('Поле бою'));
    expect(key('mark-dead-h'), findsNothing);

    put('death_magic', by: 'w3', on: 'w3');
    await settle(tester);
    expect(key('mark-dead-w3'), findsNothing);
    await tap(tester, key('mark-dead-h'));
    expect(find.text('Aria: смерть'), findsOne);
    expect(
      find.text("Warden 3 отримує Здоров'я за Статуру померлого"),
      findsOne,
    );
  });

  testWidgets(
    'two hits on one spirit are told of apart, together with a death',
    (tester) async {
      await open(tester);
      put('virulent_walking_bomb', by: 'w2', on: 'w1');
      kill('w1');
      final counted = <int>[];
      for (final damage in [7, 9]) {
        npcs.onHitSpared!((
          key: 'hit $damage',
          replacedKey: null,
          target: const RollTarget(name: 'Warden (spirit)', tokenId: 'w3'),
          damage: damage,
          turnId: map.turnId,
          count: () => counted.add(damage),
        ));
      }
      await settle(tester);
      Finder inHit(int damage, String button) => find.descendant(
        of: key('spared-hit-hit $damage'),
        matching: key(button),
      );
      for (final damage in [7, 9]) {
        expect(inHit(damage, 'count-hit'), findsOne);
        expect(inHit(damage, 'dismiss-hit'), findsOne);
      }

      await tap(tester, inHit(9, 'count-hit'));
      expect(counted, [9]);
      expect(key('spared-hit-hit 7'), findsOne);
      expect(key('spared-hit-hit 9'), findsNothing);

      await tap(tester, key('confirm-death'));
      expect(map.map.deaths.any((death) => death.isAwaited), isFalse);
      await tap(tester, inHit(7, 'dismiss-hit'));
      expect(counted, [9]);
      expect(key('spell-deaths-panel'), findsNothing);
    },
  );

  testWidgets('a hit of an ordinary weapon on a spirit can be counted', (
    tester,
  ) async {
    await open(tester);
    var isCounted = false;
    npcs.onHitSpared!((
      key: 'hit',
      replacedKey: null,
      target: const RollTarget(name: 'Warden (spirit)', tokenId: 'w1'),
      damage: 7,
      turnId: map.turnId,
      count: () => isCounted = true,
    ));
    await settle(tester);
    expect(
      find.text(
        'An ordinary weapon does not hurt a spirit. Damage of the hit: 7',
      ),
      findsOne,
    );

    await tap(tester, key('count-hit'));
    expect(isCounted, true);
    expect(key('spell-deaths-panel'), findsNothing);
  });
}
