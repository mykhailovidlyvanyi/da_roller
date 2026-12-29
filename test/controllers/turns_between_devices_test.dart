//test/controllers/turns_between_devices_test.dart

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/device_target_controller.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/cast_test.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';
import 'package:da_roller/services/healing_service.dart';
import 'package:da_roller/services/hero_damage_service.dart';
import 'package:da_roller/services/roll_record_json_codec.dart';
import 'package:da_roller/services/target_test_json_codec.dart';

import '../repositories/fake_battle_map_table.dart';
import '../repositories/fake_game_table_repository.dart';

const _gm = BattleMapActor.gameMaster();
const _genlock = RollTarget(name: 'Genlock', tokenId: 'genlock');

// Brings the events of the tests to all who are there, through JSON.
class _Bus {
  static const _codec = TargetTestJsonCodec();

  final devices = <_BusExchange>[];

  void bring(TargetTestEvent event) {
    final json = jsonDecode(jsonEncode(_codec.encode(event)));
    for (final device in devices) {
      if (!device.isAway) device._events.add(_codec.decode(json)!);
    }
  }
}

class _BusExchange implements TargetTestExchange {
  final _Bus _bus;
  final sent = <TargetTestEvent>[];
  final _events = StreamController<TargetTestEvent>.broadcast();
  final _gaps = StreamController<void>.broadcast();

  // Hears nothing.
  bool isAway = false;

  _BusExchange(this._bus) {
    _bus.devices.add(this);
  }

  void comeBack() {
    isAway = false;
    _gaps.add(null);
  }

  @override
  Stream<TargetTestEvent> get events => _events.stream;

  @override
  Stream<void> get gaps => _gaps.stream;

  @override
  Future<void> send(TargetTestEvent event) async {
    sent.add(event);
    _bus.bring(event);
  }

  @override
  Future<void> close() async {}
}

// A device at the table with all that keeps its sheets: of a player with
// [hero], or of the game master with the Genlock.
class _Device {
  Character? hero;
  final rolls = TurnRolls();
  final map = BattleMapController();
  final npcs = NpcRosterController();
  final history = RollHistoryController();
  late final tests = TargetTestsController(
    isHere: (party) => party.characterId == null
        ? npcs.npcs.isNotEmpty
        : party.characterId == hero?.id,
  );
  late final table = GameTableController(
    rollHistory: history,
    repository: FakeGameTableRepository(),
  );
  late final DeviceTargetController targets;
  late final EncounterTurnsController turns;
  late FakeBattleMapExchange mapExchange;
  late _BusExchange bus;
  final _hits = <String, HeroHit>{};
  final _healings = <String, Healing>{};
  final refused = <String>[];
  int failures = 0;

  // The spells of the hero, or of the Genlock.
  late final spells = TargetActionResolver(
    battleMap: map,
    npcs: npcs,
    heroById: (id) => id == hero?.id ? hero : null,
    tests: tests,
    rollHistory: history,
    actorId: () => hero?.id ?? 'genlock',
    isGameMaster: hero == null,
    onHealthRefused: (target, _) => refused.add(target.name),
  );

  _Device({this.hero}) {
    if (hero == null) {
      npcs.addAll([
        Npc(
          id: 'genlock-npc',
          character: Character(
            info: const CharacterInfo(name: 'Genlock'),
            combat: CharacterCombat(maxHealth: 20, currentHealth: 20),
          ),
          defenseOverride: 12,
          armorRatingOverride: 0,
        ),
      ]);
    }
    final heroes = DeviceHeroes()
      ..source = ((id) => id == hero?.id ? hero : null)
      ..everyone = (() => [?hero])
      ..onChanged = ((changed) => hero = changed)
      ..turnRolls = ((_) => rolls);
    targets = DeviceTargetController(
      battleMap: map,
      npcs: npcs,
      heroById: heroes.byId,
      tests: tests,
      rollHistory: history,
      gameTable: table,
    );
    turns = EncounterTurnsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      rollHistory: history,
      tests: tests,
    );
    // As the list of the characters does.
    tests.damageDealt.listen((event) {
      final own = hero;
      if (own == null || event.target.characterId != own.id) return;

      final replaced = _hits[event.replacesId];
      turns.addToStarts(event, replaced: replaced);
      final taken = HeroDamageService.apply(own, event, replaced: replaced);
      _hits[event.id] = taken.hit;
      hero = taken.hero;
      history.add(taken.note, turnId: () => event.turnId);
      tests
        ..giveDrained(event, taken.dealt)
        ..confirmDamage(event.id);
    });
    tests.healthGiven.listen((event) {
      final own = hero;
      if (own == null || event.target.characterId != own.id) return;

      final replaced = _healings[event.replacesId];
      turns.addHealthToStarts(event, replaced: replaced);
      final refusal = HealingService.refusalOf(own, event);
      final healed = HealingService.apply(own, event, replaced: replaced);
      if (healed != null) {
        _healings[event.id] = healed.healing;
        hero = healed.hero;
        history.add(healed.note, turnId: () => event.turnId);
      }
      tests.confirmHealth(event.id, refusal: refusal);
    });
    tests.healthRefused.listen(
      (refusal) => refused.add(refusal.given.target.name),
    );
  }

  Future<void> sit(FakeBattleMapTable maps, _Bus events, String id) async {
    await table.join(
      keys: const PubNubKeys(publishKey: 'p', subscribeKey: 's'),
      pin: '1234',
      name: id,
      isGameMaster: hero == null,
    );
    map.connect(mapExchange = maps.join(id));
    tests.connect(bus = _BusExchange(events));
    await pumpEventQueue();
  }

  int get health => hero!.combat.currentHealth;
  String? get currentId => map.map.currentToken?.id;
  int? get genlockHealth => map.map.tokenById('genlock')?.health;
  Iterable<HealthNote> get healings => history.entries
      .whereType<HealthNote>()
      .where((note) => note.healing != null);
  Iterable<DamageTaken> get taken => bus.sent.whereType<DamageTaken>();

  void next() => map.perform(EndTurn(map.map.encounter!.turn), by: _gm);
  void rewind() => turns.rewindOf(by: _gm)!.ask(() => failures++);

  void dispose() {
    turns.dispose();
    targets.dispose();
    table.dispose();
    tests.dispose();
    history.dispose();
    npcs.dispose();
    map.dispose();
  }
}

Character _hero(String name) => Character(
  id: name.toLowerCase(),
  status: CharacterStatus.completed,
  info: CharacterInfo(name: name),
  attributes: [
    CharacterAttribute(name: 'CONSTITUTION', baseValue: 2),
    CharacterAttribute(name: 'DEXTERITY', baseValue: 0),
  ],
  combat: CharacterCombat(
    maxHealth: 30,
    currentHealth: 30,
    maxMana: 20,
    currentMana: 20,
  ),
);

// Dice that come to [total] against [target].
DiceRollResult _rolled(RollTarget target, int total) => DiceRollResult(
  roll: DiceRoll(
    type: DiceRollType.damage,
    diceCount: 1,
    modifier: total - 1,
    target: target,
  ),
  diceResults: const [1],
);

RollTarget _targetOf(_Device device) => RollTarget(
  name: device.hero!.info.name,
  tokenId: device.hero!.id,
  characterId: device.hero!.id,
);

void main() {
  late FakeBattleMapTable maps;
  late _Bus events;
  late _Device gm;
  late _Device aria;
  late _Device bran;

  // The turns go: Aria, Bran, the Genlock. It is that of Aria, and all have seen
  // it start.
  setUp(() async {
    maps = FakeBattleMapTable();
    events = _Bus();
    gm = _Device();
    aria = _Device(hero: _hero('Aria'));
    bran = _Device(hero: _hero('Bran'));
    await gm.sit(maps, events, 'gm');
    await aria.sit(maps, events, 'aria');
    await bran.sit(maps, events, 'bran');

    for (final (index, id) in ['aria', 'bran', 'genlock'].indexed) {
      final isNpc = id == 'genlock';
      gm.map
        ..perform(
          AddBattleMapToken(
            tokenId: id,
            kind: isNpc ? BattleMapTokenKind.npc : BattleMapTokenKind.hero,
            sourceId: isNpc ? 'genlock-npc' : id,
            name: isNpc ? 'Genlock' : id,
            health: isNpc ? 20 : null,
            maxHealth: isNpc ? 20 : null,
          ),
          by: _gm,
        )
        ..perform(
          RollInitiative(
            tokenId: id,
            roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
          ),
          by: _gm,
        );
    }
    gm.map.perform(const BeginEncounter(), by: _gm);
    await pumpEventQueue();
    expect(aria.currentId, 'aria');
    expect(bran.turns.rewindOf(by: _gm)!.block, isNull);
  });
  tearDown(() {
    for (final device in [gm, aria, bran]) {
      device.dispose();
    }
  });

  void hurt(_Device by, RollTarget target, int damage) =>
      by.tests.dealDamage(target: target, damage: damage, isPenetrating: true);

  // A roll of Aria that reaches the others as the table sends it.
  void showRoll(String id) {
    const codec = RollRecordJsonCodec();
    final record = RollRecord(
      id: id,
      characterId: 'aria',
      characterName: 'Aria',
      origin: RollOrigin.local,
      diceResults: const [1, 2, 3],
      totalModifier: 0,
      turnId: aria.history.turnId,
    );
    aria.history.add(record);
    for (final device in [gm, bran]) {
      device.history.add(
        codec.decode(jsonDecode(jsonEncode(codec.encode(record))))!,
      );
    }
  }

  group('dice that roll while another device takes the turn back', () {
    test('count for nothing', () async {
      final release = aria.turns.hold();
      gm.rewind();
      await pumpEventQueue();

      hurt(aria, _targetOf(bran), 9);
      hurt(aria, _genlock, 9);
      aria.hero!.combat.spendMana(5);
      showRoll('late');
      final testId = aria.tests.request(
        initiator: const TestParty(
          characterId: 'aria',
          name: 'Aria',
          tokenId: 'aria',
        ),
        target: const TestParty(
          characterId: 'bran',
          name: 'Bran',
          tokenId: 'bran',
        ),
        focusIds: const ['willpower_self_discipline'],
        difficulty: const TestAgainst(12),
        source: const SpellTestSource('sleep'),
      );
      await pumpEventQueue();
      release();
      await pumpEventQueue();

      expect((bran.health, gm.genlockHealth), (30, 20));
      expect(aria.hero!.combat.currentMana, 20);
      for (final device in [gm, aria, bran]) {
        expect(device.history.isRewound('late'), isTrue);
        expect(device.tests.requestById(testId), isNull);
      }
      // Those who have the sheets let the damage go.
      expect(bran.taken, hasLength(1));
      expect(gm.taken, hasLength(1));

      hurt(aria, _targetOf(bran), 4);
      await pumpEventQueue();
      expect(bran.health, 26);
    });

    test('do not hurt an NPC whose device has its dice rolling too', () async {
      final releases = [gm.turns.hold(), aria.turns.hold()];
      bran.rewind();
      await pumpEventQueue();
      hurt(aria, _genlock, 6);
      await pumpEventQueue();
      for (final release in releases) {
        release();
      }
      await pumpEventQueue();
      expect(gm.genlockHealth, 20);
    });

    test('do not hurt an NPC of the same device', () async {
      final release = gm.turns.hold();
      aria.rewind();
      await pumpEventQueue();
      expect(gm.map.map.encounter!.rewoundTurns, hasLength(1));

      TargetActionResolver(
        battleMap: gm.map,
        npcs: gm.npcs,
        heroById: (_) => null,
        tests: gm.tests,
        rollHistory: gm.history,
        actorId: () => 'genlock',
        isGameMaster: true,
      ).hitTarget(
        DiceRollResult(
          roll: const DiceRoll(
            type: DiceRollType.damage,
            diceCount: 3,
            target: _genlock,
          ),
          diceResults: const [4, 4, 4],
        ),
        isPenetrating: true,
      );
      hurt(aria, _genlock, 3);
      await pumpEventQueue();
      // Of the turn that has started anew: it waits for the dice of the game
      // master.
      expect(gm.genlockHealth, 20);
      release();
      await pumpEventQueue();
      expect(gm.genlockHealth, 17);
    });
  });

  group('damage that comes after its turn was ended', () {
    // Its dice still rolled.
    Future<void> hurtLate({int? reroll}) async {
      final release = aria.turns.hold();
      gm.next();
      await pumpEventQueue();
      for (final target in [_targetOf(bran), _genlock]) {
        final id = aria.tests.dealDamage(
          target: target,
          damage: 6,
          isPenetrating: true,
        );
        if (reroll != null) {
          aria.tests.dealDamage(
            target: target,
            damage: reroll,
            isPenetrating: true,
            replacesId: id,
          );
        }
      }
      await pumpEventQueue();
      release();
      await pumpEventQueue();
      expect(bran.currentId, 'bran');
    }

    test('stays when the next turn is taken back', () async {
      await hurtLate();
      expect((bran.health, gm.genlockHealth), (24, 14));

      for (var time = 1; time <= 2; time++) {
        bran.hero!.combat.spendMana(5);
        hurt(bran, _genlock, 5);
        await pumpEventQueue();
        expect(gm.genlockHealth, 9);
        bran.rewind();
        await pumpEventQueue();

        expect((bran.health, gm.genlockHealth), (24, 14));
        expect(bran.hero!.combat.currentMana, 20);
        expect(aria.genlockHealth, 14);
      }
      expect(bran.failures, 0);
      // Told once.
      expect(bran.taken, hasLength(1));
      // Their notes are of the turn that stands.
      final notes = bran.history.entries.whereType<HealthNote>();
      expect(notes.single.isRewound, isFalse);
    });

    test('stays with its reroll', () async {
      await hurtLate(reroll: 2);
      expect((bran.health, gm.genlockHealth), (28, 18));
      bran.rewind();
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (28, 18));
    });

    test('stays as its reroll left it, which alone was late', () async {
      final ids = [
        for (final target in [_targetOf(bran), _genlock])
          aria.tests.dealDamage(target: target, damage: 6, isPenetrating: true),
      ];
      await pumpEventQueue();
      final release = aria.turns.hold();
      gm.next();
      await pumpEventQueue();
      for (final (index, target) in [_targetOf(bran), _genlock].indexed) {
        aria.tests.dealDamage(
          target: target,
          damage: 2,
          isPenetrating: true,
          replacesId: ids[index],
        );
      }
      await pumpEventQueue();
      release();
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (28, 18));

      bran.rewind();
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (28, 18));
    });

    test('stays on an NPC whose device had its own dice rolling', () async {
      final releases = [gm.turns.hold(), aria.turns.hold()];
      bran.next();
      await pumpEventQueue();
      hurt(aria, _genlock, 6);
      await pumpEventQueue();
      for (final release in releases) {
        release();
      }
      await pumpEventQueue();
      expect(gm.genlockHealth, 14);

      bran.rewind();
      await pumpEventQueue();
      expect(gm.genlockHealth, 14);
    });

    test('goes with its own turn', () async {
      hurt(aria, _targetOf(bran), 6);
      await pumpEventQueue();
      gm.next();
      await pumpEventQueue();
      gm.rewind();
      await pumpEventQueue();
      expect(bran.health, 24);

      // That of the turn taken back is not dealt anew.
      hurt(bran, _genlock, 6);
      await pumpEventQueue();
      gm.rewind();
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (24, 20));
    });
  });

  // What the game master sends is on its way for a moment, so the turn of the map
  // passes before the Health of the NPC changes.
  group('damage to an NPC on a slow table', () {
    const delay = Duration(milliseconds: 40);

    setUp(() => gm.mapExchange.delay = delay);

    Future<void> settle() async {
      await Future<void>.delayed(delay * 3);
      await pumpEventQueue();
    }

    void expectGenlock(int health) {
      for (final device in [gm, aria, bran]) {
        expect(device.genlockHealth, health);
      }
    }

    // Aria ends or takes back her turn while her dice roll: that goes right after
    // the damage.
    Future<void> hurtAndAsk(void Function() ask, {int damage = 6}) async {
      final release = aria.turns.hold();
      ask();
      hurt(aria, _genlock, damage);
      release();
      await settle();
    }

    void end() => aria.turns
        .endOf(by: _gm)!
        .ask(confirm: () async => true, onFailed: () => aria.failures++);

    test('goes with its turn', () async {
      await hurtAndAsk(aria.rewind);
      expect(aria.map.map.encounter!.rewoundTurns, hasLength(1));
      expectGenlock(20);
      // Aria keeps what she does in the turn that has started anew.
      hurt(aria, _genlock, 4);
      await settle();
      expectGenlock(16);
    });

    test('stays when the next turn is taken back', () async {
      await hurtAndAsk(end);
      expect(bran.currentId, 'bran');
      expectGenlock(14);

      for (var time = 1; time <= 2; time++) {
        hurt(bran, _genlock, 5);
        await settle();
        expectGenlock(9);
        bran.rewind();
        await settle();
        expectGenlock(14);
      }
      // The game master can still take it back.
      gm.map.undo(by: _gm);
      await settle();
      expectGenlock(20);
    });

    test('counts once when the next turn is taken back meanwhile', () async {
      final release = aria.turns.hold();
      bran.next();
      await settle();
      hurt(aria, _genlock, 6);
      bran.rewind();
      release();
      await settle();
      expectGenlock(14);
    });

    test('takes the bonus Health in the start of the next turn too', () async {
      final token = gm.map.map.tokenById('genlock')!;
      final npc = gm.npcs.copyOf(token)!;
      npc.character.combat.bonusHealth = 5;
      gm.npcs.updateCopy('genlock', npc);
      int bonus() => gm.npcs
          .copyOf(gm.map.map.tokenById('genlock')!)!
          .character
          .combat
          .bonusHealth;
      // The turn of Bran starts with the bonus.
      final release = aria.turns.hold();
      bran.next();
      await settle();
      hurt(aria, _genlock, 8);
      release();
      await settle();
      expect((gm.genlockHealth, bonus()), (17, 0));

      bran.rewind();
      await settle();
      expect((gm.genlockHealth, bonus()), (17, 0));
    });

    test(
      'stays when the dice of the game master rolled through the end and the '
      'rewind of the next turn',
      () async {
        final releases = [gm.turns.hold(), aria.turns.hold()];
        bran.next();
        await settle();
        hurt(aria, _genlock, 6);
        await settle();
        bran.rewind();
        await settle();
        for (final release in releases) {
          release();
        }
        await settle();
        expectGenlock(14);
        expect(gm.history.entries.single.isRewound, isFalse);
      },
    );
  });

  group('one roll for several targets', () {
    // Aria is in the area herself.
    late List<RollTarget> all;
    setUp(() => all = [aria.spells.selfTarget!, _targetOf(bran), _genlock]);

    DiceRollResult roll(List<int> dice) => DiceRollResult(
      roll: DiceRoll(
        type: DiceRollType.damage,
        diceCount: dice.length,
        modifier: 1,
      ),
      diceResults: dice,
    );

    // The Genlock passed its test and takes the first die + 1.
    List<TargetHit> hits() => [
      for (final target in all)
        (target: target, share: (dice: target == _genlock ? 1 : 2, bonus: 0)),
    ];

    void hitAll(DiceRollResult result) =>
        aria.spells.hitTargets(result, hits(), isPenetrating: true);

    void expectHealth(int ofAria, int ofBran, int? ofGenlock) => expect(
      (aria.health, bran.health, gm.genlockHealth),
      (ofAria, ofBran, ofGenlock),
    );

    Future<void> sendAgain() async {
      for (final device in [gm, aria, bran]) {
        device.bus.sent.whereType<HealthEvent>().toList().forEach(events.bring);
      }
      await pumpEventQueue();
    }

    test('hurts each by their share, once', () async {
      hitAll(roll([4, 5]));
      await pumpEventQueue();
      expectHealth(20, 20, 15);
      expect(aria.genlockHealth, 15);

      await sendAgain();
      expectHealth(20, 20, 15);
    });

    test('takes the armour of each off its own share', () async {
      final npc = gm.npcs.copyOf(gm.map.map.tokenById('genlock')!)!;
      gm.npcs.updateCopy('genlock', npc.copyWith(armorRatingOverride: () => 3));
      aria.spells.hitTargets(roll([4, 5]), hits(), isPenetrating: false);
      await pumpEventQueue();
      expectHealth(20, 20, 18);
    });

    test(
      'changes for all of them with its reroll, and with one more',
      () async {
        final first = roll([4, 5]);
        final second = roll([1, 1]);
        hitAll(first);
        await pumpEventQueue();
        aria.spells.rerollHit(first, second);
        await pumpEventQueue();
        expectHealth(27, 27, 18);

        aria.spells.rerollHit(second, roll([6, 6]));
        await pumpEventQueue();
        expectHealth(17, 17, 13);
        await sendAgain();
        expectHealth(17, 17, 13);
      },
    );

    test('by the game master changes with its reroll', () async {
      final first = roll([4, 5]);
      gm.spells.hitTargets(first, hits(), isPenetrating: true);
      await pumpEventQueue();
      expectHealth(20, 20, 15);

      gm.spells.rerollHit(first, roll([1, 1]));
      await pumpEventQueue();
      expectHealth(27, 27, 18);
    });

    test('is taken back with its turn from all of them', () async {
      hurt(bran, _genlock, 2);
      await pumpEventQueue();
      gm.next();
      await pumpEventQueue();
      final first = roll([4, 5]);
      bran.spells.hitTargets(first, hits(), isPenetrating: true);
      bran.spells.rerollHit(first, roll([2, 2]));
      await pumpEventQueue();
      expectHealth(25, 25, 15);

      gm.rewind();
      await pumpEventQueue();
      expectHealth(30, 30, 18);
      await sendAgain();
      expectHealth(30, 30, 18);
    });

    test('hurts nobody when its turn is taken back while it rolls', () async {
      final release = aria.turns.hold();
      gm.rewind();
      await pumpEventQueue();
      hitAll(roll([4, 5]));
      aria.spells.healTargets(roll([4, 5]), all);
      release();
      await pumpEventQueue();
      expectHealth(30, 30, 20);
    });

    test('that comes after its turn stays when the next one is taken '
        'back', () async {
      final release = aria.turns.hold();
      gm.next();
      await pumpEventQueue();
      hitAll(roll([4, 5]));
      release();
      await pumpEventQueue();
      expectHealth(20, 20, 15);

      bran.rewind();
      await pumpEventQueue();
      expectHealth(20, 20, 15);
    });

    test('waits for a device that is away and hurts the others', () async {
      bran.bus.isAway = true;
      final first = roll([4, 5]);
      hitAll(first);
      aria.spells.rerollHit(first, roll([1, 1]));
      await pumpEventQueue();
      expectHealth(27, 30, 18);

      for (var time = 1; time <= 2; time++) {
        bran.bus.comeBack();
        await pumpEventQueue();
        expectHealth(27, 27, 18);
      }
    });

    test('leaves out an NPC whose token is gone', () async {
      gm.map.perform(const RemoveBattleMapToken('genlock'), by: _gm);
      await pumpEventQueue();
      hitAll(roll([4, 5]));
      await pumpEventQueue();
      expectHealth(20, 20, null);
      expect([
        for (final hit in aria.bus.sent.whereType<DamageDealt>()) hit.target,
      ], isNot(contains(_genlock)));
    });

    test('heals each in full, and changes with its reroll', () async {
      hitAll(roll([6, 6]));
      await pumpEventQueue();
      expectHealth(17, 17, 13);

      final first = roll([6, 5]);
      aria.spells.healTargets(first, all);
      await pumpEventQueue();
      expectHealth(29, 29, 20);
      await sendAgain();
      expectHealth(29, 29, 20);

      aria.spells.rerollHit(first, roll([1, 1]));
      await pumpEventQueue();
      expectHealth(20, 20, 16);
      await sendAgain();
      expectHealth(20, 20, 16);
    });

    test('that heals goes with its turn', () async {
      hitAll(roll([6, 6]));
      await pumpEventQueue();
      gm.next();
      await pumpEventQueue();
      bran.spells.healTargets(roll([6, 3]), all);
      await pumpEventQueue();
      expectHealth(27, 27, 20);

      gm.rewind();
      await pumpEventQueue();
      expectHealth(17, 17, 13);
    });
  });

  group('Health given', () {
    void setHealth(_Device device, int health) =>
        device.hero!.combat.currentHealth = health;
    void setGenlock(int health) => gm.map.perform(
      SetBattleMapTokenHealth(
        tokenId: 'genlock',
        health: health,
        maxHealth: 20,
      ),
      by: _gm,
    );

    // The damage and the Health of each device that were sent, all once more.
    Future<void> sendAgain() async {
      for (final device in [gm, aria, bran]) {
        device.bus.sent.whereType<HealthEvent>().toList().forEach(events.bring);
      }
      await pumpEventQueue();
    }

    // As a player who ends the turn does it.
    Future<void> nextTurn() async {
      gm.next();
      await pumpEventQueue();
    }

    test('reaches a hero of another device, an NPC and the mage', () async {
      setHealth(aria, 10);
      setHealth(bran, 10);
      setGenlock(5);
      await pumpEventQueue();

      aria.spells.healTarget(_rolled(_targetOf(bran), 6));
      aria.spells.healTarget(_rolled(_genlock, 7));
      aria.spells.healTarget(_rolled(aria.spells.selfTarget!, 4));
      await pumpEventQueue();
      expect((aria.health, bran.health, gm.genlockHealth), (14, 16, 12));
      expect(aria.genlockHealth, 12);

      final note = bran.healings.single;
      expect((note.before, note.healing, note.after), (10, 6, 16));
      expect(aria.healings.single.name, 'aria');

      await sendAgain();
      expect((aria.health, bran.health, gm.genlockHealth), (14, 16, 12));
    });

    test('of an NPC reaches a hero and, on its own device, an NPC', () async {
      setHealth(bran, 10);
      setGenlock(0);
      await pumpEventQueue();

      gm.spells.healTarget(_rolled(_targetOf(bran), 6));
      gm.spells.healTarget(_rolled(_genlock, 7));
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (16, 7));
      // Taken here, so the table hears of it only by the map.
      expect(
        gm.bus.sent.whereType<HealthGiven>().single.target.characterId,
        'bran',
      );
      expect(bran.genlockHealth, 7);
    });

    test('a reroll takes back what the first roll really gave', () async {
      setHealth(bran, 28);
      setGenlock(18);
      await pumpEventQueue();

      for (final target in [_targetOf(bran), _genlock]) {
        final first = _rolled(target, 5);
        aria.spells.healTarget(first);
        await pumpEventQueue();
        aria.spells.rerollHit(first, _rolled(target, 1));
        await pumpEventQueue();
      }
      expect((bran.health, gm.genlockHealth), (29, 19));
      await sendAgain();
      expect((bran.health, gm.genlockHealth), (29, 19));
    });

    test('a reroll by the game master counts from before the first', () async {
      setGenlock(18);
      final first = _rolled(_genlock, 5);
      gm.spells
        ..healTarget(first)
        ..rerollHit(first, _rolled(_genlock, 1));
      expect(gm.genlockHealth, 19);
      expect(
        [for (final note in gm.healings) (note.before, note.after)],
        [(18, 20), (18, 19)],
      );
    });

    test('goes with its turn', () async {
      hurt(aria, _targetOf(bran), 10);
      hurt(aria, _genlock, 10);
      await pumpEventQueue();
      await nextTurn();
      bran.spells.healTarget(_rolled(_targetOf(bran), 6));
      bran.spells.healTarget(_rolled(_genlock, 6));
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (26, 16));

      gm.rewind();
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (20, 10));
      // It is not given anew.
      await sendAgain();
      expect((bran.health, gm.genlockHealth), (20, 10));
      expect(bran.healings.single.isRewound, isTrue);
    });

    test('rolled while its turn is taken back is let go', () async {
      hurt(aria, _targetOf(bran), 10);
      await pumpEventQueue();
      await nextTurn();
      final release = bran.turns.hold();
      gm.rewind();
      await pumpEventQueue();
      bran.spells.healTarget(_rolled(_targetOf(bran), 6));
      release();
      await pumpEventQueue();
      expect(bran.health, 20);
    });

    test('that comes after its turn stays when the next one is taken '
        'back', () async {
      hurt(aria, _targetOf(bran), 10);
      hurt(aria, _genlock, 10);
      await pumpEventQueue();
      final release = aria.turns.hold();
      await nextTurn();
      for (final target in [_targetOf(bran), _genlock]) {
        final first = _rolled(target, 6);
        aria.spells
          ..healTarget(first)
          ..rerollHit(first, _rolled(target, 4));
      }
      await pumpEventQueue();
      release();
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (24, 14));

      for (var time = 1; time <= 2; time++) {
        hurt(bran, _genlock, 5);
        await pumpEventQueue();
        bran.rewind();
        await pumpEventQueue();
        expect((bran.health, gm.genlockHealth), (24, 14));
      }
    });

    test('waits for a device that is away, and counts once', () async {
      setHealth(bran, 10);
      bran.bus.isAway = true;
      aria.spells.healTarget(_rolled(_targetOf(bran), 6));
      await pumpEventQueue();
      expect(bran.health, 10);

      bran.bus.comeBack();
      await pumpEventQueue();
      expect(bran.health, 16);

      bran.bus.comeBack();
      await pumpEventQueue();
      expect(bran.health, 16);
    });

    group('by Drain Life', () {
      test('is all that got through the armour, though the target had less '
          'Health', () async {
        setHealth(aria, 10);
        setGenlock(3);
        await pumpEventQueue();
        aria.spells.hitTarget(
          _rolled(_genlock, 9),
          isPenetrating: true,
          isDrained: true,
        );
        await pumpEventQueue();
        expect((aria.health, gm.genlockHealth), (19, 0));

        await sendAgain();
        expect((aria.health, gm.genlockHealth), (19, 0));
      });

      test('stops at the maximum of the mage', () async {
        setHealth(aria, 28);
        aria.spells.hitTarget(
          _rolled(_targetOf(bran), 9),
          isPenetrating: true,
          isDrained: true,
        );
        await pumpEventQueue();
        expect((aria.health, bran.health), (30, 21));
      });

      test('reaches a hero whose token has left the map', () async {
        setHealth(aria, 10);
        gm.map.perform(const RemoveBattleMapToken('aria'), by: _gm);
        await pumpEventQueue();
        aria.spells.hitTarget(
          _rolled(_genlock, 6),
          isPenetrating: true,
          isDrained: true,
        );
        await pumpEventQueue();
        expect((aria.health, gm.genlockHealth), (16, 14));
      });

      test('is nothing when the armour stops all of it', () async {
        final npc = gm.npcs.copyOf(gm.map.map.tokenById('genlock')!)!;
        gm.npcs.updateCopy(
          'genlock',
          npc.copyWith(armorRatingOverride: () => 5),
        );
        setHealth(aria, 10);
        aria.spells.hitTarget(
          _rolled(_genlock, 4),
          isPenetrating: false,
          isDrained: true,
        );
        await pumpEventQueue();
        expect((aria.health, gm.genlockHealth), (10, 20));
        expect(gm.bus.sent.whereType<HealthGiven>(), isEmpty);
        expect(gm.taken, hasLength(1));
      });

      test('goes to an NPC that drains a hero, and to one that drains '
          'another', () async {
        gm.map.perform(
          AddBattleMapToken(
            tokenId: 'genlock-2',
            kind: BattleMapTokenKind.npc,
            sourceId: 'genlock-npc',
            name: 'Genlock',
            health: 20,
            maxHealth: 20,
          ),
          by: _gm,
        );
        setGenlock(2);
        await pumpEventQueue();
        gm.spells.hitTarget(
          _rolled(_targetOf(bran), 6),
          isPenetrating: true,
          isDrained: true,
        );
        await pumpEventQueue();
        expect((bran.health, gm.genlockHealth), (24, 8));

        final first = _rolled(
          const RollTarget(name: 'Genlock 2', tokenId: 'genlock-2'),
          5,
        );
        gm.spells.hitTarget(first, isPenetrating: true, isDrained: true);
        int other() => gm.map.map.tokenById('genlock-2')!.health!;
        expect((gm.genlockHealth, other()), (13, 15));

        gm.spells.rerollHit(first, _rolled(first.roll.target!, 2));
        expect((gm.genlockHealth, other()), (10, 18));
      });

      test('changes with the reroll of the damage', () async {
        setHealth(aria, 10);
        for (final target in [_targetOf(bran), _genlock]) {
          final first = _rolled(target, 8);
          aria.spells.hitTarget(first, isPenetrating: true, isDrained: true);
          await pumpEventQueue();
          aria.spells.rerollHit(first, _rolled(target, 3));
          await pumpEventQueue();
        }
        expect((aria.health, bran.health, gm.genlockHealth), (16, 27, 17));

        await sendAgain();
        expect((aria.health, bran.health, gm.genlockHealth), (16, 27, 17));
      });

      test('goes with its turn for both', () async {
        hurt(aria, _targetOf(bran), 10);
        await pumpEventQueue();
        await nextTurn();
        for (final target in [_targetOf(aria), _genlock]) {
          bran.spells.hitTarget(
            _rolled(target, 4),
            isPenetrating: true,
            isDrained: true,
          );
        }
        await pumpEventQueue();
        expect((aria.health, bran.health, gm.genlockHealth), (26, 28, 16));

        aria.rewind();
        await pumpEventQueue();
        expect((aria.health, bran.health, gm.genlockHealth), (30, 20, 20));
        await sendAgain();
        expect((aria.health, bran.health, gm.genlockHealth), (30, 20, 20));
      });

      test('stays for both when the damage was late and the next turn is '
          'taken back', () async {
        final release = aria.turns.hold();
        hurt(gm, _targetOf(aria), 10);
        await nextTurn();
        aria.spells.hitTarget(
          _rolled(_genlock, 6),
          isPenetrating: true,
          isDrained: true,
        );
        release();
        await pumpEventQueue();
        expect((aria.health, gm.genlockHealth), (26, 14));

        bran.rewind();
        await pumpEventQueue();
        expect((aria.health, gm.genlockHealth), (26, 14));
      });

      test('waits for the device of the target, and for that of the '
          'mage', () async {
        setHealth(aria, 10);
        gm.bus.isAway = true;
        aria.spells.hitTarget(
          _rolled(_genlock, 6),
          isPenetrating: true,
          isDrained: true,
        );
        await pumpEventQueue();
        expect((aria.health, gm.genlockHealth), (10, 20));

        aria.bus.isAway = true;
        gm.bus.comeBack();
        await pumpEventQueue();
        aria.bus.comeBack();
        await pumpEventQueue();
        expect((aria.health, gm.genlockHealth), (16, 14));

        for (final device in [gm, aria]) {
          device.bus.comeBack();
        }
        await pumpEventQueue();
        expect((aria.health, gm.genlockHealth), (16, 14));
      });
    });

    group('by Revival', () {
      void revive(_Device by, RollTarget target) =>
          by.spells.reviveTarget(target, 13, targetAttribute: 'CONSTITUTION');

      test('adds the Constitution of a dying target', () async {
        setHealth(bran, 0);
        setGenlock(0);
        await pumpEventQueue();
        revive(aria, _targetOf(bran));
        revive(aria, _genlock);
        await pumpEventQueue();

        // The Genlock has no Constitution of its own.
        expect((bran.health, gm.genlockHealth), (15, 13));
        expect(aria.refused, isEmpty);
        await sendAgain();
        expect((bran.health, gm.genlockHealth), (15, 13));
      });

      test('changes nothing for one who is not dying, and only the mage hears '
          'of it once', () async {
        setHealth(bran, 1);
        setGenlock(1);
        await pumpEventQueue();
        revive(aria, _targetOf(bran));
        revive(aria, _genlock);
        await pumpEventQueue();
        await sendAgain();

        expect((bran.health, gm.genlockHealth), (1, 1));
        expect(aria.refused, unorderedEquals(['Bran', 'Genlock']));
        expect(bran.refused, isEmpty);
        expect(gm.refused, isEmpty);
        expect(bran.healings, isEmpty);

        Iterable<HealthRefusedNote> notes(List<HistoryEntry> entries) =>
            entries.whereType<HealthRefusedNote>();
        expect([
          for (final note in notes(aria.history.entriesFor('aria'))) note.name,
        ], unorderedEquals(['Bran', 'Genlock']));
        expect(notes(aria.history.entriesFor('bran')), isEmpty);
        expect(notes(bran.history.entries), isEmpty);
        expect(notes(gm.history.entries), isEmpty);

        // It is of the turn of the cast.
        gm.rewind();
        await pumpEventQueue();
        expect(
          notes(aria.history.entries).every((note) => note.isRewound),
          isTrue,
        );
      });

      test('of the game master is refused on their own device', () async {
        revive(gm, _genlock);
        await pumpEventQueue();
        expect(gm.genlockHealth, 20);
        expect(gm.refused, ['Genlock']);
        expect(
          gm.history.entries.whereType<HealthRefusedNote>().single.name,
          'Genlock',
        );
      });
    });
  });

  test(
    'a token moved while the turn is taken back stands where it stood',
    () async {
      aria.mapExchange.delay = const Duration(milliseconds: 40);
      final start = gm.map.map;
      final to =
          [
            for (var column = 0; column < 12; column++)
              for (var row = 0; row < 12; row++) HexCell(column, row),
          ].firstWhere((cell) {
            final action = MoveBattleMapToken(tokenId: 'aria', to: cell);
            return start.apply(action, by: _gm) != null;
          });
      expect(
        aria.map.perform(
          MoveBattleMapToken(tokenId: 'aria', to: to),
          by: _gm,
        ),
        isTrue,
      );
      gm.rewind();
      await Future<void>.delayed(const Duration(milliseconds: 100));

      for (final device in [gm, aria, bran]) {
        expect(device.map.map.tokens, start.tokens);
      }
    },
  );

  test(
    'damage rolled before the fight stays when the first turn is taken back',
    () async {
      gm.map.perform(const EndEncounter(), by: _gm);
      await pumpEventQueue();
      for (final id in ['aria', 'bran']) {
        gm.map.perform(
          RollInitiative(
            tokenId: id,
            roll: InitiativeRoll(dice: const [3, 3, 3], modifier: 0),
          ),
          by: _gm,
        );
      }
      await pumpEventQueue();
      final release = aria.turns.hold();
      gm.map.perform(const BeginEncounter(), by: _gm);
      await pumpEventQueue();
      hurt(aria, _targetOf(bran), 6);
      hurt(aria, _genlock, 6);
      release();
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (24, 14));

      gm.rewind();
      await pumpEventQueue();
      expect((bran.health, gm.genlockHealth), (24, 14));
    },
  );

  test(
    'late damage counts once for one who has joined the table again',
    () async {
      final release = aria.turns.hold();
      gm.next();
      await pumpEventQueue();
      hurt(aria, _targetOf(bran), 6);
      release();
      await pumpEventQueue();
      expect(bran.health, 24);

      bran.map.connect(bran.mapExchange = maps.join('bran again'));
      await Future<void>.delayed(BattleMapController.answerDelay * 2);
      gm.rewind();
      await pumpEventQueue();
      expect(bran.health, 24);
    },
  );

  test('damage of a turn that a device is not in yet waits for it', () async {
    final release = bran.turns.hold();
    gm
      ..next()
      ..rewind();
    await pumpEventQueue();
    gm.rewind();
    await pumpEventQueue();
    hurt(gm, _targetOf(bran), 8);
    await pumpEventQueue();
    expect(bran.health, 30);

    release();
    await pumpEventQueue();
    expect(bran.health, 22);
    gm.rewind();
    await pumpEventQueue();
    expect(bran.health, 30);
  });

  group('a device that was away', () {
    void leave(_Device device) {
      device.mapExchange.losesEvents = true;
      device.bus.isAway = true;
    }

    Future<void> comeBack(_Device device) async {
      device.bus.comeBack();
      await pumpEventQueue();
      device.mapExchange.comeBack();
      await Future<void>.delayed(BattleMapController.answerDelay * 2);
      await pumpEventQueue();
    }

    test(
      'takes no damage of a turn taken back, and that of the rest',
      () async {
        leave(bran);
        hurt(aria, _targetOf(bran), 9);
        await pumpEventQueue();
        gm.rewind();
        await pumpEventQueue();
        hurt(aria, _targetOf(bran), 4);
        await pumpEventQueue();
        expect(bran.health, 30);

        await comeBack(bran);
        expect(bran.health, 26);
        expect(bran.map.map, gm.map.map);
        // Not sent again to the one who has come back.
        expect(
          aria.bus.sent.whereType<DamageDealt>().where(
            (one) => one.damage == 9,
          ),
          hasLength(1),
        );
      },
    );

    test('brings its sheets back to where it saw the turn start', () async {
      bran.hero!.combat.spendMana(5);
      hurt(aria, _targetOf(bran), 9);
      await pumpEventQueue();
      expect(bran.health, 21);
      leave(bran);
      gm.rewind();
      await pumpEventQueue();
      await comeBack(bran);

      expect(bran.health, 30);
      expect(bran.hero!.combat.currentMana, 20);
    });

    test('answers no attack of a turn taken back', () async {
      leave(gm);
      aria.rolls.attacks.add(
        TurnAttack.asked(id: 'a1', key: 'sword', target: _genlock),
      );
      aria.tests.askAttack(
        const AttackRolled(
          attackId: 'a1',
          target: _genlock,
          total: 15,
          isMelee: true,
        ),
      );
      await pumpEventQueue();
      aria.rewind();
      await pumpEventQueue();
      expect(aria.rolls.attacks.isEmpty, isTrue);

      await comeBack(gm);
      expect(gm.bus.sent.whereType<AttackAnswered>(), isEmpty);
      expect(gm.map.map, aria.map.map);
    });
  });

  test('one that came in the middle of the turn waits for nobody after a '
      'rewind', () async {
    // Its map starts from that of the table.
    aria.map.connect(maps.join('aria again'));
    await Future<void>.delayed(BattleMapController.answerDelay * 2);
    expect(aria.turns.rewindOf(by: _gm)!.block, isA<StartUnknownBlock>());
    gm.bus.isAway = true;
    aria.rolls.attacks.add(
      TurnAttack.asked(id: 'a1', key: 'sword', target: _genlock),
    );
    aria.tests.askAttack(
      const AttackRolled(
        attackId: 'a1',
        target: _genlock,
        total: 15,
        isMelee: true,
      ),
    );
    await pumpEventQueue();
    gm.rewind();
    await pumpEventQueue();

    expect(aria.map.map.encounter!.rewoundTurns, hasLength(1));
    expect(aria.rolls.attacks.awaited, isEmpty);
  });
}
