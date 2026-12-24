//test/screens/attacks_on_other_devices_test.dart

import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/device_target_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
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
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/services/target_stats_service.dart';
import 'package:da_roller/services/target_test_json_codec.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/character/actions_section/awaited_actions.dart';
import 'package:da_roller/widgets/character/actions_section/turn_controls.dart';
import 'package:da_roller/widgets/character/character_controller.dart';

import '../helpers/npcs.dart';
import '../helpers/talents.dart';
import '../helpers/token_taps.dart';
import '../repositories/fake_battle_map_table.dart';
import '../repositories/fake_game_table_repository.dart';

// What happens between a Charge and the moment it is taken back.
enum _Change { none, undo, test, slow, closed, lost }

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
  Stream<void> get gaps => const Stream.empty();

  @override
  Future<void> send(TargetTestEvent event) async => _bus.bring(event);

  @override
  Future<void> close() async {}
}

const _gm = BattleMapActor.gameMaster();
const _genlock = RollTarget(name: 'Genlock', tokenId: 'genlock');

// The device of the game master, with a Genlock of 20 Health: Defence 12,
// armour 2. Or that of a player, with their hero.
class _GmDevice {
  // Null for a hero of another device.
  final Character? hero;

  _GmDevice({this.hero});

  final map = BattleMapController();
  final npcs = NpcRosterController();
  final history = RollHistoryController();
  final tests = TargetTestsController();
  late final table = GameTableController(
    rollHistory: history,
    repository: FakeGameTableRepository(),
  );
  late final targets = DeviceTargetController(
    battleMap: map,
    npcs: npcs,
    heroById: (id) => id == hero?.id ? hero : null,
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

  Future<void> sit(_Bus bus, {bool isGameMaster = true}) async {
    targets;
    await table.join(
      keys: const PubNubKeys(publishKey: 'p', subscribeKey: 's'),
      pin: '1234',
      name: 'GM',
      isGameMaster: isGameMaster,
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

void _addHero(BattleMapController map, Character hero) => map.perform(
  AddBattleMapToken(
    tokenId: 'hero',
    kind: BattleMapTokenKind.hero,
    sourceId: hero.id,
    name: hero.info.name,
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

  AttackRolled attack(String id, int total) =>
      AttackRolled(attackId: id, target: _genlock, total: total, isMelee: true);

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

    test('takes the damage dealt while it was away, once', () async {
      player.connect(bus.join());
      player.dealDamage(target: _genlock, damage: 9, damageId: 'd1');
      await delivered();
      gm.npcs.addAll([gm.npc]);
      await gm.sit(bus);
      await delivered();

      // The token comes after the damage.
      _addGenlock(gm.map);
      await delivered();
      expect(gm.health, 13);
      expect(bus.sent.whereType<DamageTaken>().single.damageId, 'd1');

      bus.bring(bus.sent.whereType<DamageDealt>().first);
      await delivered();
      expect(gm.health, 13);
    });

    test('does not answer an attack taken back or moved, and marks it in the '
        'history', () async {
      await gm.sit(bus);
      gm.npcs.addAll([gm.npc]);
      player.connect(bus.join());
      RollRecord record(String id, String attackId) => RollRecord(
        id: id,
        characterId: 'aria',
        characterName: 'Aria',
        origin: RollOrigin.remote,
        diceResults: const [1, 2, 3],
        totalModifier: 0,
        target: const RollTarget(name: 'Hurlock', tokenId: 'h'),
        askedAttackId: attackId,
      );
      gm.history
        ..add(record('r1', 'a1'))
        ..add(record('r2', 'a2'));
      player
        ..askAttack(attack('a1', 15))
        ..askAttack(attack('a2', 15))
        ..cancelRoll('r1', attackId: 'a1')
        ..askAttack(
          const AttackRolled(
            attackId: 'a3',
            target: _genlock,
            total: 15,
            isMelee: true,
            replacedIds: ['a2'],
          ),
        );
      await delivered();
      _addGenlock(gm.map);
      await delivered();

      expect(
        bus.sent.whereType<AttackAnswered>().map((event) => event.attackId),
        ['a3'],
      );
      final [first, second] = gm.history.records.toList();
      expect((first.isCancelled, first.isSuccess), (true, null));
      expect(second.target, _genlock);
      expect(second.isSuccess, isTrue);
    });

    test('a reroll replaces the damage the game master has missed', () async {
      gm.npcs.addAll([gm.npc]);
      _addGenlock(gm.map);
      await gm.sit(bus);
      player.dealDamage(target: _genlock, damage: 9, damageId: 'd1');
      await delivered();
      player.dealDamage(target: _genlock, damage: 5, replacesId: 'd1');
      await delivered();
      player.connect(bus.join());
      await delivered();

      expect(bus.sent.whereType<DamageDealt>().single.damage, 5);
      expect(gm.health, 17);
    });

    test('hears again of what was taken back or moved twice while it was '
        'away', () async {
      RollRecord record(String id, String attackId) => RollRecord(
        id: id,
        characterId: 'aria',
        characterName: 'Aria',
        origin: RollOrigin.remote,
        diceResults: const [1, 2, 3],
        totalModifier: 0,
        target: const RollTarget(name: 'Hurlock', tokenId: 'h'),
        askedAttackId: attackId,
      );
      gm.history
        ..add(record('r1', 'a1'))
        ..add(record('r2', 'a2'));
      player.connect(bus.join());
      player
        ..askAttack(attack('a1', 15))
        ..askAttack(attack('a2', 15))
        ..cancelRoll('r1', attackId: 'a1');
      for (final replaced in [
        ['a2'],
        ['a2', 'a3'],
      ]) {
        player.askAttack(
          AttackRolled(
            attackId: 'a${replaced.length + 2}',
            target: _genlock,
            total: 15,
            isMelee: true,
            replacedIds: replaced,
          ),
        );
      }
      await delivered();

      await gm.sit(bus);
      await delivered();
      final [first, second] = gm.history.records.toList();
      expect(first.isCancelled, isTrue);
      expect((second.askedAttackId, second.target), ('a4', _genlock));
    });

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
    // Aria as her screen left her.
    late Character latest;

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
            onCharacterChanged: (character) => latest = character,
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

    testWidgets('tells after a moment whom an attack waits for, and takes it '
        'back with its action', (tester) async {
      await face(tester, dice: () => [3, 3, 5]);
      await tap(tester, onMap('action-attack-melee_attack'));
      final asked = bus.sent.whereType<AttackRolled>().single;
      final line = onMap('awaited-${asked.attackId}');
      expect(line, findsNothing);

      await tester.pump(AwaitedActions.delay);
      expect(line, findsOneWidget);
      expect(find.text('Attack: waiting for the GM (Genlock)'), findsWidgets);
      await tap(tester, onMap('cancel-awaited-${asked.attackId}'));
      expect(line, findsNothing);
      final cancelled = bus.sent.whereType<RollCancelled>().single;
      expect(cancelled.attackId, asked.attackId);
      expect(cancelled.rollId, history.records.single.id);

      // Too late.
      bus.bring(AttackAnswered(asked.attackId, isHit: true));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Show stunts'), findsNothing);
      await tap(tester, onMap('action-damage-melee_attack'));
      expect(dealt(), isEmpty);
    });

    for (final (name, isTaken, change) in [
      ('walks back with its action', false, _Change.none),
      (
        'stays with its action spent when its cell is taken',
        true,
        _Change.none,
      ),
      ('gives its action when the walk was undone before', false, _Change.undo),
      ('walks back after a test', false, _Change.test),
      ('walks back before the table confirms the walk', false, _Change.slow),
      ('gives its action though the sheet was closed', false, _Change.closed),
      ('gives its action when the table seemed lost', false, _Change.lost),
    ]) {
      testWidgets('a Charge taken back $name', (tester) async {
        final rolls = TurnRolls();
        await face(tester, dice: () => [3, 3, 5], turnRolls: rolls);
        final table = FakeBattleMapTable().join('aria');
        map.connect(table);
        await tester.pumpAndSettle(const Duration(seconds: 5));
        CharacterCombat combat() =>
            tester.widget<TurnControls>(find.byType(TurnControls).first).combat;
        final hero = map.map.tokens.firstWhere(
          (token) => token.id != 'genlock',
        );
        final start = hero.cell;
        HexCell beside(int columns) =>
            HexCell(start.column + columns, start.row);
        HexCell heroCell() => map.map.tokenById(hero.id)!.cell;
        map.perform(
          MoveBattleMapToken(tokenId: 'genlock', to: beside(3)),
          by: _gm,
        );
        await tap(tester, onMap('roll-initiative'));
        await tap(tester, onMap('action-attack-charge'));
        final asked = bus.sent.whereType<AttackRolled>().single;
        expect(combat().majorActionsUsed, 1);
        await tap(tester, find.byKey(const ValueKey('map-actions-tab-major')));

        final token = find.byWidgetPredicate(
          (widget) =>
              widget is BattleMapTokenView && widget.token.id == hero.id,
        );
        final genlock = find.byWidgetPredicate(
          (widget) =>
              widget is BattleMapTokenView && widget.token.id == 'genlock',
        );
        final from = tester.getCenter(token);
        final step = (tester.getCenter(genlock) - from) / 3;
        final gesture = await tester.startGesture(
          from,
          kind: PointerDeviceKind.mouse,
        );
        if (change == _Change.slow) table.hold();
        await gesture.moveTo(from + step * 2);
        await tester.pump();
        await gesture.up();
        await tester.pumpAndSettle();
        expect(heroCell(), beside(2));
        expect(
          combat().metersLeft == combat().metersPaid,
          change == _Change.slow,
        );

        if (isTaken) {
          map
            ..perform(
              AddBattleMapToken(
                tokenId: 'other',
                kind: BattleMapTokenKind.npc,
                sourceId: 'genlock-npc',
                name: 'Hurlock',
              ),
              by: _gm,
            )
            ..perform(
              MoveBattleMapToken(tokenId: 'other', to: start),
              by: _gm,
            );
        }
        switch (change) {
          case _Change.undo:
            map.undo(by: _gm);
          case _Change.test:
            await tap(tester, onMap('compact-value-STRENGTH'));
            expect(history.records, hasLength(3));
          case _Change.closed:
            table.hold();
          case _Change.lost:
            table
              ..hold()
              ..losesAnswers = true;
          case _Change.none || _Change.slow:
            break;
        }
        await tester.pump(AwaitedActions.delay);
        await tap(tester, onMap('cancel-awaited-${asked.attackId}'));
        if (change == _Change.closed) {
          await tester.pumpWidget(const SizedBox());
          table.release();
          await tester.pumpAndSettle();
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                character: latest,
                onCharacterChanged: (character) => latest = character,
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
        } else {
          table.release();
          await tester.pumpAndSettle();
        }

        expect(heroCell(), isTaken ? beside(2) : start);
        expect(combat().majorActionsUsed, isTaken ? 1 : 0);
        if (!isTaken) expect(combat().metersPaid, 0);
      });
    }

    testWidgets('an All-Out Attack taken back leaves the effect of the next '
        'one', (tester) async {
      await face(tester, dice: () => [3, 3, 5]);
      Iterable<CombatEffectKind> effects() =>
          latest.combat.effects.map((effect) => effect.kind);
      await tap(tester, onMap('roll-initiative'));
      await tap(tester, onMap('action-attack-all_out_attack'));
      await tap(tester, onMap('new-turn'));
      expect(effects(), isEmpty);
      await tap(tester, onMap('action-attack-all_out_attack'));
      await tester.pump(AwaitedActions.delay);
      final [first, second] = [
        for (final asked in bus.sent.whereType<AttackRolled>()) asked.attackId,
      ];

      await tap(tester, onMap('cancel-awaited-$first'));
      expect(effects(), [CombatEffectKind.allOutAttack]);
      await tap(tester, onMap('cancel-awaited-$second'));
      expect(effects(), isEmpty);
    });

    testWidgets('moves the roll to another target when its own is down', (
      tester,
    ) async {
      await face(tester, dice: () => [3, 3, 5]);
      await tap(tester, onMap('action-attack-melee_attack'));
      final asked = bus.sent.whereType<AttackRolled>().single;
      // It hit, so nothing is given back any more.
      bus.bring(AttackAnswered(asked.attackId, isHit: true));
      await tester.pumpAndSettle();
      final cell = map.map.tokenById('genlock')!.cell;
      map
        ..perform(
          AddBattleMapToken(
            tokenId: 'other',
            kind: BattleMapTokenKind.npc,
            sourceId: 'genlock-npc',
            name: 'Hurlock',
            health: 20,
            maxHealth: 20,
          ),
          by: _gm,
        )
        ..perform(const RemoveBattleMapToken('genlock'), by: _gm)
        ..perform(
          MoveBattleMapToken(tokenId: 'other', to: cell),
          by: _gm,
        );
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Hurlock'));
      if (onMap('action-move-attack-melee_attack').evaluate().isEmpty) {
        await tap(tester, find.byKey(const ValueKey('map-actions-tab-major')));
      }
      await tap(tester, onMap('action-move-attack-melee_attack'));

      final moved = bus.sent.whereType<AttackRolled>().last;
      expect(moved.replacedIds, [asked.attackId]);
      expect((moved.target.name, moved.total), ('Hurlock', asked.total));
      expect(onMap('action-move-attack-melee_attack'), findsNothing);
      await tester.pump(AwaitedActions.delay);
      expect(onMap('awaited-${moved.attackId}'), findsOneWidget);
      expect(onMap('cancel-awaited-${moved.attackId}'), findsNothing);

      bus.bring(AttackAnswered(moved.attackId, isHit: true));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Show stunts'), findsOneWidget);
      await tap(tester, onMap('action-damage-melee_attack'));
      expect(dealt().single.target.tokenId, 'other');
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

  group('an attack on the hero of another device', () {
    final aria = Character(info: const CharacterInfo(name: 'Aria'));
    final target = RollTarget(
      name: 'Aria',
      tokenId: 'hero',
      characterId: aria.id,
    );
    final defence = TargetStatsService.ofHero(aria)
        .defenceAgainst(isMelee: true);
    late _GmDevice owner;

    setUp(() => owner = _GmDevice(hero: aria));
    tearDown(() => owner.dispose());

    AttackRolled onAria(String id, int total) =>
        AttackRolled(attackId: id, target: target, total: total, isMelee: true);

    test('is answered by the one with their sheet', () async {
      await owner.sit(bus, isGameMaster: false);
      gm.tests.connect(bus.join());
      gm.tests
        ..askAttack(onAria('a1', defence))
        ..askAttack(onAria('a2', defence - 1));
      await delivered();
      expect(gm.tests.answerTo('a1'), isNull);

      // The token may come after the attack.
      _addHero(owner.map, aria);
      await delivered();
      expect(gm.tests.answerTo('a1'), (isHit: true));
      expect(gm.tests.answerTo('a2'), (isHit: false));
    });

    test('waits for a player who is away, though the only game master does '
        'not know the hero', () async {
      _addHero(gm.map, aria);
      await gm.sit(bus);
      player.connect(bus.join());
      player.askAttack(onAria('a1', 20));
      await delivered();
      expect(player.answerTo('a1'), isNull);

      _addHero(owner.map, aria);
      await owner.sit(bus, isGameMaster: false);
      await delivered();
      expect(player.answerTo('a1'), (isHit: true));
    });

    test('is asked for by a hero too, but only at a table', () {
      final map = BattleMapController();
      final history = RollHistoryController();
      addTearDown(() {
        history.dispose();
        map.dispose();
      });
      _addHero(map, aria);
      TargetActionResolver of({Character? here}) => TargetActionResolver(
        battleMap: map,
        npcs: null,
        heroById: (_) => here,
        tests: player,
        rollHistory: history,
        actorId: () => 'bran',
      );

      expect(of().asksForHit(target), isFalse);
      player.connect(bus.join());
      expect(of().asksForHit(target), isTrue);
      expect(of(here: aria).asksForHit(target), isFalse);
    });

    group('by an NPC', () {
      late NpcRosterController roster;
      late BattleMapController map;
      late RollHistoryController history;
      late List<int> dice;
      final stunts = find.byTooltip('Show stunts');

      setUp(() {
        dice = [6, 5, 6];
        roster = NpcRosterController()..addAll([sampleNpc()]);
        map = BattleMapController();
        history = RollHistoryController();
        map.perform(
          AddBattleMapToken(
            tokenId: 'w1',
            kind: BattleMapTokenKind.npc,
            sourceId: roster.npcs.single.id,
            name: 'Warden',
            health: 60,
            maxHealth: 60,
          ),
          by: _gm,
        );
        _addHero(map, aria);
        final cell = map.map.tokenById('w1')!.cell;
        map.perform(
          MoveBattleMapToken(
            tokenId: 'hero',
            to: HexCell(cell.column + 1, cell.row),
          ),
          by: _gm,
        );
        gm.tests.connect(bus.join());
      });
      tearDown(() {
        history.dispose();
        map.dispose();
        roster.dispose();
      });

      Finder onMap(String key) => find.descendant(
        of: find.byType(BattleMapBoard),
        matching: find.byKey(ValueKey(key)),
      );
      Finder token(String id) => find.byWidgetPredicate(
        (widget) => widget is BattleMapTokenView && widget.token.id == id,
      );
      Future<void> tap(WidgetTester tester, Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> open(WidgetTester tester) async {
        tester.view.physicalSize = const Size(1600, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: DmScreen(
              roster: roster,
              rollHistory: history,
              battleMap: map,
              targetTests: gm.tests,
              heroById: (_) => null,
              diceRoller: (roll) async => dice.take(roll.diceCount).toList(),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      // The Warden attacks Aria, and waits.
      Future<String> attackAria(WidgetTester tester) async {
        await open(tester);
        await tap(tester, find.byTooltip('Battle map'));
        await tap(
          tester,
          find.byTooltip('Hide the list of NPCs and characters'),
        );
        await tester.activateAt(tester.getCenter(token('w1')));
        await tap(tester, onMap('roll-initiative'));
        await tester.targetAt(tester.getCenter(token('hero')));
        await tap(tester, onMap('map-actions-tab-major'));
        await tap(tester, onMap('action-attack-melee_attack'));
        final asked = bus.sent.whereType<AttackRolled>().single;
        expect(asked.target, target);
        expect(history.records.last.isSuccess, isNull);
        expect(stunts, findsNothing);
        return asked.attackId;
      }

      void answer(String id, {required bool isHit}) =>
          bus.bring(AttackAnswered(id, isHit: isHit));

      testWidgets('waits, then gives its stunt points and deals its damage', (
        tester,
      ) async {
        final id = await attackAria(tester);
        expect(
          find.byTooltip(RegExp(r'Waiting for the device .*\(Aria\)')),
          findsWidgets,
        );
        await tap(tester, onMap('action-damage-melee_attack'));
        expect(bus.sent.whereType<DamageDealt>(), isEmpty);

        answer(id, isHit: true);
        await tester.pumpAndSettle();
        expect(stunts, findsOneWidget);
        await tap(tester, onMap('action-damage-melee_attack'));
        final dealt = bus.sent.whereType<DamageDealt>().single;
        expect((dealt.id, dealt.target), (id, target));
      });

      testWidgets('gives and deals nothing on a miss', (tester) async {
        final id = await attackAria(tester);
        answer(id, isHit: false);
        await tester.pumpAndSettle();
        expect(stunts, findsNothing);
        await tap(tester, onMap('action-damage-melee_attack'));
        expect(bus.sent.whereType<DamageDealt>(), isEmpty);
      });

      testWidgets('keeps waiting beside the miss of a later attack', (
        tester,
      ) async {
        final cell = map.map.tokenById('w1')!.cell;
        map
          ..perform(
            AddBattleMapToken(
              tokenId: 'w2',
              kind: BattleMapTokenKind.npc,
              sourceId: roster.npcs.single.id,
              name: 'Warden',
              health: 60,
              maxHealth: 60,
            ),
            by: _gm,
          )
          ..perform(
            MoveBattleMapToken(
              tokenId: 'w2',
              to: HexCell(cell.column - 1, cell.row),
            ),
            by: _gm,
          );
        roster.update(roster.npcs.single.copyWith(defenseOverride: () => 40));
        final id = await attackAria(tester);

        dice = [1, 1, 1];
        await tap(tester, onMap('map-actions-tab-major'));
        await tester.targetAt(tester.getCenter(token('w2')));
        await tap(tester, onMap('map-actions-tab-major'));
        await tap(tester, onMap('action-attack-melee_attack'));
        expect(history.records.last.isSuccess, isFalse);
        expect(
          find.byTooltip(
            RegExp(
              r'The attack missed.*Waiting for the device .*\(Aria\)',
              dotAll: true,
            ),
          ),
          findsOneWidget,
        );

        answer(id, isHit: true);
        await tester.pumpAndSettle();
        dice = [6, 5, 6];
        await tap(tester, onMap('action-damage-melee_attack'));
        expect(bus.sent.whereType<DamageDealt>().single.target, target);
        expect(map.map.tokenById('w2')!.health, 60);
      });

      testWidgets('is answered while the screen of the game master is closed', (
        tester,
      ) async {
        final id = await attackAria(tester);
        await tester.pumpWidget(const SizedBox());
        answer(id, isHit: true);
        await tester.pumpAndSettle();
        await open(tester);
        expect(stunts, findsOneWidget);
        expect(roster.turnRollsOf('w1').attacks.isEmpty, isFalse);

        await tester.pumpWidget(const SizedBox());
        await open(tester);
        expect(stunts, findsNothing);
      });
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
