//test/screens/attacks_on_other_devices_test.dart

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/npc_target_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/services/target_test_json_codec.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/character/character_controller.dart';

import '../helpers/talents.dart';
import '../repositories/fake_game_table_repository.dart';

// Brings every event to all the devices, through JSON.
class _Bus {
  static const _codec = TargetTestJsonCodec();

  final sent = <TargetTestEvent>[];
  final _events = StreamController<TargetTestEvent>.broadcast();

  TargetTestExchange join() => _BusExchange(this);

  void bring(TargetTestEvent event) {
    final json = jsonDecode(jsonEncode(_codec.encode(event)));
    final received = _codec.decode(json)!;
    sent.add(received);
    _events.add(received);
  }
}

class _BusExchange implements TargetTestExchange {
  final _Bus _bus;

  _BusExchange(this._bus);

  @override
  Stream<TargetTestEvent> get events => _bus._events.stream;

  @override
  Future<void> send(TargetTestEvent event) async => _bus.bring(event);

  @override
  Future<void> close() async {}
}

const _gm = BattleMapActor.gameMaster();
const _genlock = RollTarget(name: 'Genlock', tokenId: 'genlock');

// The device of the game master, with a Genlock of 20 Health: Defence 12,
// armour 2.
class _GmDevice {
  final map = BattleMapController();
  final npcs = NpcRosterController();
  final history = RollHistoryController();
  final tests = TargetTestsController();
  late final table = GameTableController(
    rollHistory: history,
    repository: FakeGameTableRepository(),
  );
  late final targets = NpcTargetController(
    battleMap: map,
    npcs: npcs,
    tests: tests,
    rollHistory: history,
    gameTable: table,
  );

  final npc = Npc(
    id: 'genlock-npc',
    character: Character(
      info: const CharacterInfo(name: 'Genlock'),
      combat: CharacterCombat(maxHealth: 20, currentHealth: 20),
    ),
    defenseOverride: 12,
    armorRatingOverride: 2,
  );

  Future<void> sit(_Bus bus) async {
    targets;
    await table.join(
      keys: const PubNubKeys(publishKey: 'p', subscribeKey: 's'),
      pin: '1234',
      name: 'GM',
      isGameMaster: true,
    );
    tests.connect(bus.join());
  }

  int? get health => map.map.tokenById('genlock')!.health;

  void dispose() {
    targets.dispose();
    table.dispose();
    tests.dispose();
    history.dispose();
    npcs.dispose();
    map.dispose();
  }
}

void _addGenlock(BattleMapController map) => map.perform(
  AddBattleMapToken(
    tokenId: 'genlock',
    kind: BattleMapTokenKind.npc,
    sourceId: 'genlock-npc',
    name: 'Genlock',
    health: 20,
    maxHealth: 20,
  ),
  by: _gm,
);

void main() {
  late _Bus bus;
  late _GmDevice gm;
  late TargetTestsController player;

  setUp(() {
    bus = _Bus();
    gm = _GmDevice();
    player = TargetTestsController();
  });
  tearDown(() {
    player.dispose();
    gm.dispose();
  });

  Future<void> delivered() => Future<void>.delayed(Duration.zero);

  AttackRolled attack(String id, int total) => AttackRolled(
    attackId: id,
    attackerId: 'aria',
    target: _genlock,
    total: total,
    isMelee: true,
  );

  group('the device of the game master', () {
    test('tells a hit from a miss, and never the Defence', () async {
      gm.npcs.addAll([gm.npc]);
      _addGenlock(gm.map);
      await gm.sit(bus);
      player.connect(bus.join());
      player
        ..askAttack(attack('a1', 12))
        ..askAttack(attack('a2', 11));
      expect(player.answerTo('a1'), isNull);
      await delivered();

      expect(player.answerTo('a1'), (isHit: true));
      expect(player.answerTo('a2'), (isHit: false));
    });

    test('takes the damage less the armour once, and a reroll of it', () async {
      gm.npcs.addAll([gm.npc]);
      _addGenlock(gm.map);
      await gm.sit(bus);
      player.connect(bus.join());
      player.askAttack(attack('a1', 15));
      await delivered();
      expect(player.answerTo('a1'), (isHit: true));
      player.dealDamage(target: _genlock, damage: 9, damageId: 'a1');
      await delivered();
      expect(gm.health, 13);
      bus.bring(bus.sent.whereType<DamageDealt>().single);
      await delivered();
      expect(gm.health, 13);
      final note = gm.history.entries.single as HealthNote;
      expect(
        (note.before, note.damage, note.armor, note.after),
        (20, 9, 2, 13),
      );

      player.dealDamage(target: _genlock, damage: 5, replacesId: 'a1');
      await delivered();
      expect(gm.health, 17);
    });

    test('answers when it comes to the table after the attack', () async {
      player.connect(bus.join());
      player.askAttack(attack('a1', 15));
      await delivered();
      expect(player.answerTo('a1'), isNull);

      gm.npcs.addAll([gm.npc]);
      _addGenlock(gm.map);
      await gm.sit(bus);
      await delivered();
      expect(player.answerTo('a1'), (isHit: true));
    });

    test(
      'answers once it has the token, and the same when asked again',
      () async {
        gm.npcs.addAll([gm.npc]);
        await gm.sit(bus);
        player.connect(bus.join());
        player.askAttack(attack('a1', 15));
        await delivered();
        expect(player.answerTo('a1'), isNull);

        _addGenlock(gm.map);
        await delivered();
        expect(player.answerTo('a1'), (isHit: true));

        gm.npcs.update(gm.npc.copyWith(defenseOverride: () => 18));
        bus.bring(attack('a1', 15));
        await delivered();
        final answers = bus.sent.whereType<AttackAnswered>();
        expect(answers.length, greaterThan(1));
        expect(answers.every((answer) => answer.isHit == true), isTrue);
      },
    );

    test('leaves an attack on an NPC it has lost to the GM', () async {
      _addGenlock(gm.map);
      await gm.sit(bus);
      player.connect(bus.join());
      player.askAttack(attack('a1', 15));
      await delivered();

      expect(player.answerTo('a1'), (isHit: null));
    });
  });

  group('the device of the player', () {
    late BattleMapController map;
    late RollHistoryController history;
    late NpcRosterController npcs;

    setUp(() {
      map = BattleMapController();
      history = RollHistoryController();
      npcs = NpcRosterController();
    });
    tearDown(() {
      npcs.dispose();
      history.dispose();
      map.dispose();
    });

    Finder onMap(String key) => find.descendant(
      of: find.byType(BattleMapBoard),
      matching: find.byKey(ValueKey(key)),
    );

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    // Aria with a greatsword next to the Genlock, who is the target. The table
    // brings her rolls to nobody yet.
    Future<void> face(
      WidgetTester tester, {
      required List<int> Function() dice,
      TurnRolls? turnRolls,
    }) async {
      tester.view.physicalSize = const Size(1600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The liquid of the status card never comes to rest.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final greatsword = EquipmentCatalog.meleeWeapons.firstWhere(
        (weapon) => weapon.catalogId == 'greatsword',
      );
      player.connect(bus.join());
      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: Character(
              info: const CharacterInfo(name: 'Aria'),
              talents: talentUpTo('two_handed_style', TalentLevel.master),
              inventory: CharacterInventory(meleeWeapons: [greatsword]),
              equipment: CharacterEquipment(
                equippedMeleeWeaponId: greatsword.id,
              ),
            ),
            onCharacterChanged: (_) {},
            onBackToCharacters: () {},
            rollHistory: history,
            battleMap: map,
            npcs: npcs,
            targetTests: player,
            turnRolls: turnRolls,
            diceRoller: (roll) async => dice().take(roll.diceCount).toList(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Battle map'));
      await tap(tester, find.text('Join the map'));
      final cell = map.map.tokens.single.cell;
      _addGenlock(map);
      map.perform(
        MoveBattleMapToken(
          tokenId: 'genlock',
          to: HexCell(cell.column + 1, cell.row),
        ),
        by: _gm,
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Genlock'));
      await tap(tester, find.byKey(const ValueKey('map-actions-tab-major')));
    }

    List<DamageDealt> dealt() => bus.sent.whereType<DamageDealt>().toList();

    testWidgets('waits for the answer, then deals the damage once', (
      tester,
    ) async {
      var dice = [3, 3, 5];
      await face(tester, dice: () => dice);
      await tap(tester, onMap('action-attack-melee_attack'));
      final asked = bus.sent.whereType<AttackRolled>().single;
      expect(asked.target, _genlock);
      expect(asked.total, history.records.last.total);
      expect(asked.isMelee, isTrue);
      expect(history.records.last.isSuccess, isNull);
      expect(find.text('Success'), findsNothing);
      expect(
        find.byTooltip(RegExp('Waiting for the GM to tell')),
        findsOneWidget,
      );

      // Damage rolled too early does not count.
      await tap(tester, onMap('action-damage-melee_attack'));
      expect(dealt(), isEmpty);

      history.answerAttack(asked.attackId, true);
      bus.bring(AttackAnswered(asked.attackId, isHit: true));
      await tester.pumpAndSettle();
      expect(history.records.first.isSuccess, isTrue);
      expect(find.byTooltip(RegExp('Waiting for the GM')), findsNothing);

      await tap(tester, onMap('action-damage-melee_attack'));
      expect(dealt().single.id, asked.attackId);
      expect(dealt().single.damage, history.records.last.total);
      // The token is for the device of the game master to change.
      expect(map.map.tokenById('genlock')!.health, 20);

      dice = [1, 1, 1];
      await tap(tester, find.byTooltip(RegExp('^You can reroll. The second')));
      expect(dealt().last.replacesId, asked.attackId);
      expect(dealt().last.damage, history.records.last.total);
    });

    testWidgets('gets the stunt points of a hit with its answer, none for a '
        'miss', (tester) async {
      await face(tester, dice: () => [3, 3, 5]);
      final outcome = find.byKey(const ValueKey('dice-outcome'));
      Finder inOutcome(String text) =>
          find.descendant(of: outcome, matching: find.text(text));
      final stunts = find.byTooltip('Show stunts');

      await tap(tester, onMap('action-attack-melee_attack'));
      bus.bring(
        AttackAnswered(
          bus.sent.whereType<AttackRolled>().last.attackId,
          isHit: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(inOutcome('Failure'), findsOneWidget);
      expect(stunts, findsNothing);

      await tap(tester, onMap('action-attack-melee_attack'));
      expect(inOutcome('-'), findsOneWidget);
      expect(stunts, findsNothing);
      bus.bring(
        AttackAnswered(
          bus.sent.whereType<AttackRolled>().last.attackId,
          isHit: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(inOutcome('Success'), findsOneWidget);
      expect(stunts, findsOneWidget);
    });

    testWidgets('gets the stunt points of an attack made before the hero was '
        'closed', (tester) async {
      final rolls = TurnRolls();
      final stunts = find.byTooltip('Show stunts');
      final hero = Character(info: const CharacterInfo(name: 'Aria'));

      Future<void> close() => tester.pumpWidget(const SizedBox());
      Future<void> open() async {
        await tester.pumpWidget(
          MaterialApp(
            home: GameScreen(
              character: hero,
              onBackToCharacters: () {},
              rollHistory: history,
              battleMap: map,
              npcs: npcs,
              targetTests: player,
              turnRolls: rolls,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      void answer() => bus.bring(
        AttackAnswered(
          bus.sent.whereType<AttackRolled>().last.attackId,
          isHit: true,
        ),
      );

      // Answered while the hero is closed.
      await face(tester, dice: () => [3, 3, 5], turnRolls: rolls);
      await tap(tester, onMap('action-attack-melee_attack'));
      await close();
      answer();
      await tester.pumpAndSettle();
      await open();
      expect(stunts, findsOneWidget);

      // They come once, as those of any other roll.
      await close();
      await open();
      expect(stunts, findsNothing);
    });

    testWidgets('gets the stunt points of an answer that comes after the hero '
        'was closed and opened', (tester) async {
      final rolls = TurnRolls();
      final stunts = find.byTooltip('Show stunts');
      await face(tester, dice: () => [3, 3, 5], turnRolls: rolls);
      await tap(tester, onMap('action-attack-melee_attack'));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: Character(info: const CharacterInfo(name: 'Aria')),
            onBackToCharacters: () {},
            rollHistory: history,
            battleMap: map,
            npcs: npcs,
            targetTests: player,
            turnRolls: rolls,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(stunts, findsNothing);

      bus.bring(
        AttackAnswered(
          bus.sent.whereType<AttackRolled>().last.attackId,
          isHit: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(stunts, findsOneWidget);
    });
  });

  testWidgets('a waiting attack stays when the hero is closed and opened', (
    tester,
  ) async {
    final map = BattleMapController();
    addTearDown(map.dispose);
    _addGenlock(map);
    await tester.pumpWidget(
      UserPreferencesScope(
        controller: UserPreferencesController(),
        child: MaterialApp(
          home: CharacterSelectionScreen(battleMap: map, targetTests: player),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<TurnRolls?> open() async {
      await tester.tap(find.text('Character 1'));
      await tester.pumpAndSettle();
      return tester.widget<GameScreen>(find.byType(GameScreen)).turnRolls;
    }

    final rolls = (await open())!;
    rolls.attacks.add(
      TurnAttack.asked(id: 'a1', key: 'sword', target: _genlock),
    );
    expect(
      tester
          .widget<CharacterController>(find.byType(CharacterController))
          .turnRolls,
      rolls,
    );
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    player.answerAttack('a1', true);
    await tester.pumpAndSettle();

    expect(await open(), rolls);
    expect(rolls.attacks.waitingOf('sword').single.id, 'a1');
  });

  test('a spell takes the Health of the NPCs of the game master', () async {
    gm.npcs.addAll([gm.npc]);
    _addGenlock(gm.map);
    await gm.sit(bus);
    player.connect(bus.join());
    final map = BattleMapController();
    final history = RollHistoryController();
    addTearDown(() {
      history.dispose();
      map.dispose();
    });
    _addGenlock(map);
    final targets = TargetActionResolver(
      battleMap: map,
      npcs: null,
      heroById: null,
      tests: player,
      rollHistory: history,
      actorId: () => 'aria',
    );

    // Penetrating damage takes no armour of a stat block into account.
    targets.hitTargets(const [
      (target: _genlock, damage: 6),
    ], isPenetrating: true);
    await delivered();
    expect(gm.health, 14);

    targets.hitTarget(
      DiceRollResult(
        roll: const DiceRoll(
          type: DiceRollType.damage,
          diceCount: 1,
          target: _genlock,
        ),
        diceResults: const [4],
      ),
      isPenetrating: true,
    );
    await delivered();
    expect(gm.health, 10);
    expect(map.map.tokenById('genlock')!.health, 20);
    expect(history.entries, isEmpty);
  });

  test('the history takes an answer that comes before its roll', () {
    final history = RollHistoryController();
    addTearDown(history.dispose);
    history
      ..answerAttack('a1', true)
      ..add(
        RollRecord(
          characterId: 'aria',
          characterName: 'Aria',
          origin: RollOrigin.remote,
          diceResults: const [1, 2, 3],
          totalModifier: 0,
          hidesTargetNumber: true,
          askedAttackId: 'a1',
        ),
      );

    expect(history.records.single.isSuccess, isTrue);
  });
}
