//test/helpers/spell_devices.dart

import 'dart:async';
import 'dart:convert';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/device_target_controller.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/hero_damage_service.dart';
import 'package:da_roller/services/target_test_json_codec.dart';
import 'package:da_roller/services/target_test_service.dart';

import '../repositories/fake_battle_map_table.dart';
import '../repositories/fake_game_table_repository.dart';

const gameMaster = BattleMapActor.gameMaster();

// Brings the events of the tests to all who are there, through JSON.
class SpellBus {
  static const _codec = TargetTestJsonCodec();

  final devices = <SpellBusExchange>[];

  void bring(TargetTestEvent event) {
    final json = jsonDecode(jsonEncode(_codec.encode(event)));
    for (final device in devices) {
      if (!device.isAway) device._events.add(_codec.decode(json)!);
    }
  }
}

class SpellBusExchange implements TargetTestExchange {
  final SpellBus _bus;
  final sent = <TargetTestEvent>[];
  final _events = StreamController<TargetTestEvent>.broadcast();
  final _gaps = StreamController<void>.broadcast();

  // Hears nothing.
  bool isAway = false;

  SpellBusExchange(this._bus) {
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

List<CharacterAttribute> spellAttributes({int magic = 4}) => [
  for (final attribute in Character(level: 1).attributes)
    CharacterAttribute(
      name: attribute.name,
      baseValue: attribute.name == 'MAGIC' ? magic : 1,
    ),
];

Character spellHero(String name) => Character(
  id: name.toLowerCase(),
  status: CharacterStatus.completed,
  level: 1,
  info: CharacterInfo(name: name, characterClassId: 'mage'),
  attributes: spellAttributes(),
  combat: CharacterCombat(
    maxHealth: 40,
    currentHealth: 40,
    maxMana: 60,
    currentMana: 60,
  ),
);

RollTarget targetOf(BattleMapToken token) => RollTarget(
  name: token.label,
  tokenId: token.id,
  characterId: token.kind == BattleMapTokenKind.hero ? token.sourceId : null,
);

// A device at the table with all that keeps its sheets: of a player with [hero],
// or of the game master with the Genlocks. The heroes have the ids of their tokens.
class SpellDevice {
  Character? hero;
  final rolls = TurnRolls();
  final map = BattleMapController();
  final npcs = NpcRosterController();
  final history = RollHistoryController();
  final heroes = DeviceHeroes();
  late final tests = TargetTestsController(
    isHere: (party) => party.characterId == null
        ? npcs.npcs.isNotEmpty
        : party.characterId == hero?.id,
  );
  late final table = GameTableController(
    rollHistory: history,
    repository: FakeGameTableRepository(),
  );
  late final SpellEffectsController effects;
  late final DeviceTargetController targets;
  late final EncounterTurnsController turns;
  late FakeBattleMapExchange mapExchange;
  late SpellBusExchange bus;
  final _hits = <String, HeroHit>{};
  int _casts = 0;

  SpellDevice({this.hero}) {
    if (hero == null) {
      npcs.addAll([
        Npc(
          id: 'genlock-npc',
          character: Character(
            level: 1,
            info: const CharacterInfo(name: 'Genlock'),
            attributes: spellAttributes(),
            combat: CharacterCombat(
              maxHealth: 40,
              currentHealth: 40,
              maxMana: 60,
              currentMana: 60,
            ),
          ),
        ),
      ]);
    }
    // As the list of the characters keeps them.
    Character prepared(Character one) => heroes.prepare?.call(one) ?? one;
    heroes
      ..source = ((id) => id == hero?.id ? hero = prepared(hero!) : null)
      ..everyone = (() => [?hero])
      ..onChanged = ((changed) {
        hero = prepared(changed);
        heroes.onKept?.call(hero!);
      })
      ..turnRolls = ((_) => rolls);
    effects = SpellEffectsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      tests: tests,
    );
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
    tests.damageDealt.listen((event) {
      final own = heroes.byId(event.target.characterId ?? '');
      if (own == null) return;

      final replaced = _hits[event.replacesId];
      turns.addToStarts(event, replaced: replaced);
      final taken = HeroDamageService.apply(own, event, replaced: replaced);
      _hits[event.id] = taken.hit;
      heroes.update(taken.hero);
      tests.confirmDamage(event.id);
    });
    tests.knockedDown.listen((event) {
      final own = heroes.byId(event.target.characterId ?? '');
      if (own == null) return;

      turns.addFallToStarts(event);
      own.combat.fall(losesPrepared: event.losesPrepared);
      heroes.update(own.copyWith());
      tests.confirmKnock(event.id);
    });
  }

  Future<void> sit(FakeBattleMapTable maps, SpellBus events, String id) async {
    await table.join(
      keys: const PubNubKeys(publishKey: 'p', subscribeKey: 's'),
      pin: '1234',
      name: id,
      isGameMaster: hero == null,
    );
    map.connect(mapExchange = maps.join(id));
    tests.connect(bus = SpellBusExchange(events));
  }

  BattleMapToken token(String id) => map.map.tokenById(id)!;

  // The sheet of a token of this device as its screen shows it.
  Character sheet(String tokenId) => tokenId == hero?.id
      ? heroes.byId(tokenId)!
      : npcs.copyOf(token(tokenId))!.character;

  void change(String tokenId, void Function(Character character) change) {
    if (tokenId == hero?.id) {
      final hero = heroes.byId(tokenId)!;
      change(hero);
      heroes.update(hero.copyWith());
    } else {
      final npc = npcs.copyOf(token(tokenId))!;
      change(npc.character);
      npcs.updateCopy(tokenId, npc);
    }
  }

  // Casts a spell as CharacterController does, once its dice have made it. Returns
  // the id of the cast.
  String cast(
    String casterId,
    String spellId, {
    String? on,
    List<String> alsoOn = const [],
    String? main,
    int step = 0,
    int dragonDie = 3,
  }) {
    final spell = findSpellById(spellId)!;
    final caster = sheet(casterId);
    final target = on == null ? null : targetOf(token(on));
    final secondaries = [for (final id in alsoOn) targetOf(token(id))];
    final result = DiceRollResult(
      id: '$casterId-${_casts++}',
      roll: DiceRoll(
        type: DiceRollType.spellcasting,
        diceCount: 3,
        targetNumber: 10,
        subject: SpellcastingRollSubject(spellId, step: step),
      ),
      diceResults: [6, 5, dragonDie],
    );
    final testIds = <String, String>{
      if (spell.test?.isAskedOnCast ?? false)
        for (final one in [?target, ...secondaries])
          one.tokenId: tests.request(
            initiator: TestParty(
              characterId: hero?.id,
              name: casterId,
              tokenId: casterId,
            ),
            target: TestParty(
              characterId: one.characterId,
              name: one.name,
              tokenId: one.tokenId,
            ),
            focusIds: spell.test!.focusIds,
            difficulty: const TestAgainst(14),
            source: SpellTestSource(spellId),
          ),
    };
    change(casterId, (character) {
      final active = ActiveSpellService.fromCastingRoll(result, caster);
      if (active != null) ActiveSpellService.start(active, character);
    });
    effects.cast(
      (
        id: result.id,
        spell: spell,
        step: step,
        target: target,
        secondaries: secondaries,
        mainTargetId: main,
        testIds: testIds,
      ),
      casterId: casterId,
      character: sheet(casterId),
    );
    return result.id;
  }

  // The target [tokenId] rolls their test against the last cast.
  void answer(String tokenId, {required bool passes}) {
    final request = tests
        .involving(tokenId)
        .lastWhere(
          (request) =>
              request.target.tokenId == tokenId &&
              tests.outcomeOf(request.id) is! TestWon,
        );
    final die = passes ? 6 : 1;
    tests.submitRoll(
      request.id,
      TestSide.target,
      TestRoll(
        record: RollRecord(
          characterId: tokenId,
          characterName: tokenId,
          origin: RollOrigin.local,
          diceResults: [die, die, die],
          totalModifier: 0,
        ),
        attributeValue: 0,
      ),
    );
  }

  List<ActiveSpell> records(String tokenId) => sheet(tokenId).combat.spells;

  void next() => map.perform(EndTurn(map.map.encounter!.turn), by: gameMaster);
  void rewind() => turns.rewindOf(by: gameMaster)!.ask(() {});

  void dispose() {
    turns.dispose();
    targets.dispose();
    effects.dispose();
    table.dispose();
    tests.dispose();
    history.dispose();
    npcs.dispose();
    map.dispose();
  }
}
