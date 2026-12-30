//test/services/battle_map_json_codec_test.dart

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/services/battle_map_json_codec.dart';

const _codec = BattleMapJsonCodec();
const _gm = BattleMapActor.gameMaster();

Map<String, dynamic> _json(BattleMapEvent event) =>
    jsonDecode(jsonEncode(_codec.encode(event))) as Map<String, dynamic>;

BattleMapActionSent _sent(BattleMapAction action, {BattleMapActor by = _gm}) =>
    BattleMapActionSent(
      id: 'a1',
      action: action,
      by: by,
      turnId: 'f1:3',
      seen: (eventId: 'e1', revision: 7, checksum: 42, isGuess: true),
    );

BattleMap _map() => [
  AddBattleMapToken(
    tokenId: 't1',
    kind: BattleMapTokenKind.hero,
    sourceId: 'alistair',
    name: 'Алістер',
  ),
  for (final id in ['n1', 'n2'])
    AddBattleMapToken(
      tokenId: id,
      kind: BattleMapTokenKind.npc,
      sourceId: 'genlock',
      name: 'Genlock',
      health: 7,
      maxHealth: 20,
    ),
].fold(const BattleMap(), (map, action) => map.apply(action, by: _gm)!);

InitiativeRoll _roll(int dragon, {bool hidesDetails = false}) => InitiativeRoll(
  dice: [6, 1, dragon],
  modifier: 5,
  focusBonus: 2,
  dexterity: 3,
  hidesDetails: hidesDetails,
);

// The second round of a fight, with all the marks a combatant may have.
BattleMap _fight() => [
  RollInitiative(encounterId: 'f1', tokenId: 't1', roll: _roll(3)),
  RollInitiative(tokenId: 'n1', roll: _roll(3, hidesDetails: true)),
  RollInitiative(tokenId: 'n2', roll: _roll(5)),
  const SettleInitiativeTie('t1'),
  const SetInitiative(tokenId: 'n2', total: 4),
  const BeginEncounter(),
  const EndTurn(1),
  const EndTurn(2),
  const EndTurn(3),
  const SeizeInitiative('n1'),
  const EndTurn(4),
].fold(_map(), (map, action) => map.apply(action, by: _gm)!);

SpellEffect _effect({
  String castId = 'c1',
  String spellId = 'haste',
  String casterId = 't1',
  String targetId = 'n1',
  int? endRound,
  bool endsOnDamage = false,
}) => SpellEffect(
  castId: castId,
  spellId: spellId,
  step: 1,
  casterId: casterId,
  targetId: targetId,
  magic: 4,
  spellpower: 15,
  isResisted: true,
  span: SpellEffectSpan.rounds,
  rounds: 3,
  endRound: endRound,
  hasUpkeep: true,
  endsOnDamage: endsOnDamage,
);

SpellZone _zone({
  String castId = 'z1',
  String spellId = 'tempest',
  HexCell? center = const HexCell(10, 5),
}) => SpellZone(
  castId: castId,
  spellId: spellId,
  step: 1,
  casterId: 't1',
  casterSide: BattleMapSide.players,
  magic: 4,
  spellpower: 15,
  span: SpellEffectSpan.rounds,
  rounds: 2,
  hasUpkeep: true,
  center: center,
  radius: 6,
  failedIds: const ['n1', 'gone'],
  passedIds: const ['n2'],
  paidShields: const [
    (tokenId: 'n1', castId: 'shield'),
    (tokenId: 'gone', castId: 'other'),
  ],
);

// With zones in a place and around a hero, on fire, and what they wait for.
BattleMap _zones() {
  final map = _fight();
  final cell = map.tokenById('n1')!.cell;
  return [
    PutSpellZone(_zone(castId: 'z1', center: cell, spellId: 'grease')),
    PutSpellZone(_zone(castId: 'z2', center: null, spellId: 'miasma')),
    const IgniteSpellZone('z1'),
  ].fold(map, (map, action) => map.apply(action, by: _gm)!);
}

// One dead NPC whose blast has passed the spell on and whose spirit has risen, and
// another whose death is awaited.
BattleMap _deaths() {
  SpellEffect effect(String spellId, String targetId) => SpellEffect(
    castId: 'cast-$spellId',
    spellId: spellId,
    casterId: 't1',
    targetId: targetId,
    magic: 4,
    spellpower: 15,
    willpower: 3,
    span: SpellEffectSpan.untilRemoved,
  );

  final fight = _fight();
  return [
    MoveBattleMapToken(
      tokenId: 't1',
      to: fight
          .tokenById('n1')!
          .cell
          .neighbours
          .firstWhere(
            (cell) => BattleMap.contains(cell) && fight.tokenAt(cell) == null,
          ),
    ),
    PutSpellEffects([
      effect('virulent_walking_bomb', 'n1'),
      effect('spirit_mark', 'n1'),
      effect('life_ward', 'n2'),
      effect('death_magic', 't1'),
    ]),
    const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -99),
    const SettleSpellDeath(
      'n1',
      isConfirmed: true,
      spirit: (tokenId: 'spirit', name: 'Genlock (spirit)'),
    ),
    const UseDeathReaction('n1', castId: 'cast-virulent_walking_bomb'),
    const ChangeBattleMapTokenHealth(tokenId: 'n2', change: -99),
  ].fold(fight, (map, action) => map.apply(action, by: _gm)!);
}

void main() {
  group('BattleMapJsonCodec', () {
    final actions = <BattleMapAction>[
      AddBattleMapToken(
        tokenId: 't1',
        kind: BattleMapTokenKind.npc,
        sourceId: 'genlock',
        name: 'Genlock',
        health: 7,
        maxHealth: 20,
        cell: const HexCell(3, 4),
        number: 2,
      ),
      AddBattleMapToken(
        tokenId: 't2',
        kind: BattleMapTokenKind.hero,
        sourceId: 'alistair',
        name: 'Alistair',
        hasMana: true,
      ),
      const MoveBattleMapToken(tokenId: 't1', to: HexCell(5, 7)),
      const ChangeBattleMapTokenHealth(tokenId: 't1', change: -3),
      const ChangeBattleMapTokenHealth(
        tokenId: 't1',
        change: -3,
        spellId: 'walking_bomb',
      ),
      const FireSpellWard('c1', targetId: 'n1'),
      const FireSpellWard('c1', targetId: 'n1', isFired: false),
      const UseSpellWard('c1', targetId: 'n1'),
      const TellHeroDying('t1', spellId: 'walking_bomb'),
      const TellHeroDying('t1', spellId: null),
      const MarkHeroDead('t1'),
      const TellHeroRisen('t1'),
      const SettleSpellDeath('n1', isConfirmed: false),
      const SettleSpellDeath(
        'n1',
        isConfirmed: true,
        spirit: (tokenId: 's1', name: 'Генлок (дух)'),
      ),
      const UseDeathReaction('n1', castId: 'c1', nextTargetId: 'n2'),
      const UseDeathReaction('n1', castId: 'c1', isDropped: true),
      const SetBattleMapTokenHealth(tokenId: 't1', health: 5, maxHealth: 9),
      for (final side in BattleMapSide.values)
        SetBattleMapTokenSide(tokenId: 't1', side: side),
      const RemoveBattleMapToken('t1'),
      const RemoveNpcFromBattleMap('genlock'),
      PutSpellEffects([_effect(), _effect(targetId: 't1')]),
      const SetSpellEffectRounds(castId: 'c1', rounds: 2, hasUpkeep: false),
      const RemoveSpellEffects('c1'),
      PutSpellZone(_zone()),
      PutSpellZone(_zone(center: null)),
      const IgniteSpellZone('z1'),
      const ShieldFromSpellZone('z1', targetId: 'n1'),
      const SettleSpellZoneTest(eventId: 'e', hasPassed: true),
      const SettleSpellZoneTest(eventId: 'e', hasPassed: false, rounds: 2),
      const SettleSpellZoneTest(
        eventId: 'e',
        hasPassed: false,
        canReroll: true,
      ),
      UseSpellZoneRoll(['e', 'f']),
      const DismissSpellZoneEvent('e'),
      for (final move in SpellMove.values)
        MoveTokensBySpell(
          castId: 'c1',
          spellId: 'ensnare',
          casterId: 't1',
          center: const HexCell(3, 4),
          move: move,
          meters: 10,
          targetIds: const ['n1'],
        ),
      const RemoveSpellEffects('c1', targetId: 'n1'),
      const RemoveSpellEffects('c1', isOverByItself: true),
      DispelSpells(
        casterId: 't1',
        spells: const [
          (castId: 'c1', targetId: 'n1'),
          (castId: 'z1', targetId: null),
        ],
      ),
      PutSpellEffects(const [
        SpellEffect.magical(
          castId: 'curse',
          name: 'Прокляття',
          targetId: 'n1',
          resistance: 17,
        ),
      ]),
      const ResistSpellEffect(
        castId: 'c1',
        targetId: 'n1',
        turn: 2,
        hasPassed: true,
        staysResisted: true,
      ),
      const ResistSpellEffect(
        castId: 'c1',
        targetId: 'n1',
        turn: 2,
        hasPassed: false,
        canReroll: true,
      ),
      const ResistSpellEffect(
        castId: 'c1',
        targetId: 'n1',
        turn: null,
        hasPassed: false,
      ),
      const UseSpellEffectRoll(castId: 'c1', targetId: 'n1', turn: 2),
      const ClearBattleMap(),
      RollInitiative(tokenId: 't1', roll: _roll(3), isReroll: true),
      RollInitiative(tokenId: 't1', roll: _roll(3, hidesDetails: true)),
      const BeginEncounter(),
      const EndEncounter(),
      const EndTurn(4),
      const StepTurnBack(4),
      RewindTurn(5, start: _fight()),
      const SeizeInitiative('t1'),
      const SetInitiative(tokenId: 't1', total: 14),
      const PlaceInOrder(tokenId: 't1', beforeId: 't2'),
      const PlaceInOrder(tokenId: 't1'),
      const SettleInitiativeTie('t1'),
    ];

    for (final action in actions) {
      test('keeps ${action.runtimeType} through JSON', () {
        final json = _json(_sent(action));
        final decoded = _codec.decode(json) as BattleMapActionSent;

        expect(decoded.action.runtimeType, action.runtimeType);
        expect(_json(decoded), json);
      });
    }

    test('keeps the turn of an action', () {
      BattleMapActionSent throughJson(BattleMapActionSent event) =>
          _codec.decode(_json(event))! as BattleMapActionSent;

      expect(throughJson(_sent(const EndEncounter())).turnId, 'f1:3');
      const before = BattleMapActionSent(
        id: 'a2',
        action: BeginEncounter(),
        by: _gm,
      );
      expect(throughJson(before).turnId, isNull);
    });

    test('keeps the turns that were taken back', () {
      final start = _fight();
      final turn = start.encounter!.turn;
      final map = start.apply(RewindTurn(turn, start: start), by: _gm)!;
      final decoded = _codec.decode(
        _json(BattleMapStateSent(id: 's1', map: map, revision: 1)),
      ) as BattleMapStateSent;

      expect(decoded.map, map);
      expect(decoded.map.encounter!.rewoundTurns, [turn]);
    });

    test('reads the fields of a move', () {
      final decoded = _codec.decode(
        _json(
          _sent(
            const MoveBattleMapToken(tokenId: 't1', to: HexCell(5, 7)),
            by: const BattleMapActor.hero('alistair'),
          ),
        ),
      ) as BattleMapActionSent;

      final move = decoded.action as MoveBattleMapToken;
      expect((move.tokenId, move.to), ('t1', const HexCell(5, 7)));
      expect(decoded.id, 'a1');
      expect(decoded.seen, (
        eventId: 'e1',
        revision: 7,
        checksum: 42,
        isGuess: true,
      ));
      expect(decoded.by.characterId, 'alistair');
      expect(decoded.by.isGameMaster, isFalse);
    });

    test('keeps a request of the map and a comparison', () {
      const seen = (eventId: 'e1', revision: 7, checksum: 42, isGuess: true);
      final request = _codec.decode(
        _json(
          const BattleMapRequested(
            id: 'r1',
            deviceId: 'd1',
            seen: seen,
            pendingIds: ['a1', 'a2'],
          ),
        ),
      ) as BattleMapRequested;
      expect((request.id, request.deviceId, request.seen), ('r1', 'd1', seen));
      expect(request.pendingIds, ['a1', 'a2']);

      final compared = _codec.decode(
        _json(const BattleMapCompared(id: 'c1', seen: seen)),
      ) as BattleMapCompared;
      expect((compared.id, compared.seen), ('c1', seen));
    });

    test('keeps the whole map', () {
      final map = _map();
      final answer = _codec.decode(
        _json(
          BattleMapAnswered(
            id: 's1',
            requestId: 'r1',
            deviceId: 'd1',
            map: map,
            revision: 7,
            trust: BattleMapTrust.mayBeOld,
            silentIds: const {'d2'},
            outcomes: const {'a1': true, 'a2': false},
          ),
        ),
      ) as BattleMapAnswered;
      expect((answer.requestId, answer.deviceId), ('r1', 'd1'));
      expect((answer.revision, answer.trust), (7, BattleMapTrust.mayBeOld));
      expect(answer.outcomes, {'a1': true, 'a2': false});
      expect(answer.silentIds, {'d2'});
      expect(answer.map, map);

      final state = _codec.decode(
        _json(
          BattleMapStateSent(id: 's1', map: map, revision: 7, afterId: 'a0'),
        ),
      ) as BattleMapStateSent;
      expect((state.revision, state.afterId), (7, 'a0'));
      expect(state.map, map);
      expect(state.map.tokens.map((t) => t.label), [
        'Алістер',
        'Genlock',
        'Genlock 2',
      ]);
    });

    test('keeps the fight on the map', () {
      final map = _fight();
      expect(map.encounter!.round, 2);
      expect(map.encounter!.previousEndedIds, isNotEmpty);

      final json = _json(BattleMapStateSent(id: 's1', map: map, revision: 7));
      final state = _codec.decode(json) as BattleMapStateSent;

      expect(state.map, map);
      expect(state.map.checksum, map.checksum);
    });

    test('keeps the effects of the spells on the map', () {
      final map = [
        // The caster of this one leaves the map.
        PutSpellEffects([
          _effect(castId: 'gone', casterId: 'n2', spellId: 'heroic_aura'),
        ]),
        const RemoveBattleMapToken('n2'),
        PutSpellEffects([_effect(), _effect(targetId: 't1')]),
      ].fold(_fight(), (map, action) => map.apply(action, by: _gm)!);
      final state = _codec.decode(
        _json(BattleMapStateSent(id: 's1', map: map, revision: 7)),
      ) as BattleMapStateSent;

      expect(state.map.effects, hasLength(3));
      expect(state.map, map);
      expect(state.map.checksum, map.checksum);
    });

    test('keeps a magical effect put by hand and who has Mana', () {
      final map = [
        PutSpellEffects(const [
          SpellEffect.magical(
            castId: 'curse',
            name: 'Прокляття',
            targetId: 'n1',
            resistance: 17,
          ),
        ]),
        const RemoveBattleMapToken('n2'),
        AddBattleMapToken(
          tokenId: 'mage',
          kind: BattleMapTokenKind.npc,
          sourceId: 'mage',
          name: 'Mage',
          health: 9,
          maxHealth: 9,
          hasMana: true,
        ),
      ].fold(_fight(), (map, action) => map.apply(action, by: _gm)!);
      final read =
          (_codec.decode(
                    _json(BattleMapStateSent(id: 's1', map: map, revision: 7)),
                  )!
                  as BattleMapStateSent)
              .map;

      expect(read, map);
      expect(read.checksum, map.checksum);
      expect(read.effects.single.name, 'Прокляття');
      expect(read.effects.single.spellpower, 17);
      expect(read.tokenById('mage')!.hasMana, isTrue);
      expect(read.tokenById('n1')!.hasMana, isFalse);
    });

    test('keeps what happened to an effect from turn to turn', () {
      final fight = _fight();
      final id = fight.encounter!.currentId!;
      final turn = fight.turnsOf(id);
      final map = [
        PutSpellEffects([
          _effect(castId: 'sleep', targetId: id, endsOnDamage: true),
        ]),
        ResistSpellEffect(
          castId: 'sleep',
          targetId: id,
          turn: turn,
          hasPassed: false,
        ),
        UseSpellEffectRoll(castId: 'sleep', targetId: id, turn: turn),
      ].fold(fight, (map, action) => map.apply(action, by: _gm)!);
      final effect = map.effects.single;
      expect((effect.putAt, effect.triedAt), (turn, turn));
      expect((effect.rolledAt, effect.failures), (turn, 1));

      final json = _json(BattleMapStateSent(id: 's1', map: map, revision: 7));
      final state = _codec.decode(json) as BattleMapStateSent;
      expect(state.map, map);
      expect(state.map.effects.single.endsOnDamage, isTrue);
      expect(state.map.checksum, map.checksum);

      final values = (json['effects'] as List).single as List;
      values.last = 'one';
      expect(_codec.decode(json), isNull);
      values
        ..last = 1
        ..add(1);
      expect(_codec.decode(json), isNull);
    });

    test('refuses a map with a broken or doubled effect, or one on nobody', () {
      void expectRefused(void Function(List<dynamic> effects) change) {
        final map = _map().apply(PutSpellEffects([_effect()]), by: _gm)!;
        final json = _json(BattleMapStateSent(id: 's1', map: map, revision: 1));
        expect(_codec.decode(json), isNotNull);
        change(json['effects'] as List<dynamic>);

        expect(_codec.decode(json), isNull);
      }

      expectRefused((effects) => effects.add(effects.first));
      expectRefused((effects) => effects[0] = 'haste');
      expectRefused((effects) => (effects[0] as List)[1] = 7);
      expectRefused((effects) => (effects[0] as List)[2] = 'one');
      expectRefused((effects) => (effects[0] as List)[4] = 'nobody');
      expectRefused((effects) => (effects[0] as List)[7] = 'for ever');
      expectRefused((effects) => (effects[0] as List).removeLast());
    });

    test('keeps the sides of the tokens and who has made a test', () {
      final cloud = SpellZone(
        castId: 'cloud',
        spellId: 'entropic_cloud',
        casterId: 't1',
        casterSide: BattleMapSide.players,
        span: SpellEffectSpan.encounter,
        center: _fight().tokenById('n1')!.cell,
        radius: 20,
      );
      var map = [
        PutSpellZone(cloud),
        const SetBattleMapTokenSide(tokenId: 'n2', side: BattleMapSide.players),
      ].fold(_fight(), (map, action) => map.apply(action, by: _gm)!);
      map = map.apply(
        SettleSpellZoneTest(
          eventId: map.zoneEvents.firstWhere((one) => one.targetId == 'n1').id,
          hasPassed: true,
        ),
        by: _gm,
      )!;
      final read =
          (_codec.decode(
                    _json(BattleMapStateSent(id: 's1', map: map, revision: 7)),
                  )!
                  as BattleMapStateSent)
              .map;

      expect(read, map);
      expect(read.checksum, map.checksum);
      expect(read.tokenById('n2')!.side, BattleMapSide.players);
      expect(read.tokenById('n1')!.side, BattleMapSide.enemies);
      expect(read.zones.single.passedIds, ['n1']);
    });

    test('keeps the deaths, the spirits and the effects of the blasts', () {
      final map = _deaths();
      expect(map.deaths, hasLength(2));
      expect(map.tokenById('spirit')!.isSpirit, isTrue);
      expect(
        {for (final effect in map.effects) (effect.part, effect.test)},
        {
          (SpellEffectPart.main, SpellEffectTest.none),
          (SpellEffectPart.spirit, SpellEffectTest.none),
          (SpellEffectPart.spread, SpellEffectTest.awaited),
        },
      );
      expect(map.effects.any((effect) => effect.isFired), isTrue);
      final json = _json(BattleMapStateSent(id: 's1', map: map, revision: 7));
      final state = _codec.decode(json) as BattleMapStateSent;

      expect(state.map, map);
      expect(state.map.checksum, map.checksum);
      final rewind = _codec.decode(
        _json(_sent(RewindTurn(4, start: map))),
      ) as BattleMapActionSent;
      expect((rewind.action as RewindTurn).start, map);
    });

    test('refuses a map with a broken or doubled death', () {
      void expectRefused(void Function(List<dynamic> deaths) change) {
        final json = _json(
          BattleMapStateSent(id: 's1', map: _deaths(), revision: 1),
        );
        expect(_codec.decode(json), isNotNull);
        change(json['deaths'] as List<dynamic>);

        expect(_codec.decode(json), isNull);
      }

      List<dynamic> reactionsOf(List<dynamic> deaths) =>
          (deaths.last as List)[4] as List<dynamic>;

      expectRefused((deaths) => deaths.add(deaths.first));
      expectRefused((deaths) => deaths[0] = 'n1');
      expectRefused((deaths) => (deaths[0] as List)[0] = 'nobody');
      expectRefused((deaths) => (deaths[0] as List)[1] = 'maybe');
      expectRefused((deaths) => (deaths[0] as List)[2] = null);
      expectRefused((deaths) => (deaths[0] as List).removeLast());
      expectRefused((deaths) => reactionsOf(deaths)[0] = 'bomb');
      expectRefused((deaths) => (reactionsOf(deaths)[0] as List)[1] = [true]);
      // A spell that does not answer to deaths.
      expectRefused(
        (deaths) => ((reactionsOf(deaths)[0] as List)[0] as List)[1] = 'haste',
      );
    });

    test('refuses an effect with a broken part or test', () {
      final map = _deaths();
      void expectRefused(void Function(List<dynamic> extra) change) {
        final json = _json(BattleMapStateSent(id: 's1', map: map, revision: 1));
        change(
          (json['effects'] as List)
              .map((effect) => (effect as List).last)
              .whereType<List<dynamic>>()
              .first,
        );

        expect(_codec.decode(json), isNull);
      }

      expectRefused((extra) => extra[0] = 'strong');
      expectRefused((extra) => extra[1] = 'half');
      expectRefused((extra) => extra[2] = 'maybe');
      expectRefused((extra) => extra.removeLast());
    });

    test('keeps the zones and what they wait for', () {
      final map = _zones();
      expect(map.zones, hasLength(2));
      expect(map.zoneEvents, isNotEmpty);
      final json = _json(BattleMapStateSent(id: 's1', map: map, revision: 7));
      final state = _codec.decode(json) as BattleMapStateSent;

      expect(state.map, map);
      expect(state.map.checksum, map.checksum);
      final rewind = _codec.decode(
        _json(_sent(RewindTurn(4, start: map))),
      ) as BattleMapActionSent;
      expect((rewind.action as RewindTurn).start, map);
    });

    test('refuses a map with a broken or doubled zone or event', () {
      void expectRefused(String list, void Function(List<dynamic>) change) {
        final json = _json(
          BattleMapStateSent(id: 's1', map: _zones(), revision: 1),
        );
        expect(_codec.decode(json), isNotNull);
        change(json[list] as List<dynamic>);

        expect(_codec.decode(json), isNull, reason: list);
      }

      expectRefused('zones', (zones) => zones.add(zones.first));
      expectRefused('zones', (zones) => zones[0] = 'tempest');
      expectRefused('zones', (zones) => (zones[0] as List)[1] = 7);
      expectRefused('zones', (zones) => (zones[0] as List)[4] = 'elf');
      expectRefused('zones', (zones) => (zones[0] as List)[7] = 'for ever');
      expectRefused('zones', (zones) => (zones[0] as List)[10] = 'here');
      expectRefused('zones', (zones) => (zones[0] as List)[10] = [99, 1]);
      expectRefused('zones', (zones) => (zones[0] as List).removeLast());
      expectRefused('zones', (zones) => (zones[0] as List)[14] = [true]);
      expectRefused('zones', (zones) => (zones[0] as List)[15] = [true]);
      expectRefused('zones', (zones) => (zones[0] as List)[16] = ['n1']);
      expectRefused('zoneEvents', (all) => all.add(all.first));
      expectRefused('zoneEvents', (all) => (all[0] as List)[0] = 'none');
      expectRefused('zoneEvents', (all) => (all[0] as List)[2] = 9);
      expectRefused('zoneEvents', (all) => (all[0] as List)[3] = 'flew');
      expectRefused('zoneEvents', (all) => (all[0] as List)[6] = null);
    });

    test('refuses a map with a broken fight', () {
      void expectRefused(void Function(Map<String, dynamic> fight) change) {
        final json = _json(
          BattleMapStateSent(id: 's1', map: _fight(), revision: 1),
        );
        change(json['fight'] as Map<String, dynamic>);

        expect(_codec.decode(json), isNull);
      }

      expectRefused((fight) => fight['c'] = 3);
      expectRefused((fight) => fight['e'] = [-1]);
      expectRefused((fight) => fight.remove('r'));
      expectRefused((fight) => (fight['o'] as List)[0] = ['t1']);
      expectRefused(
        (fight) => (fight['o'] as List)[1] = (fight['o'] as List)[0],
      );
      expectRefused(
        (fight) =>
            (((fight['o'] as List)[0] as List)[1] as List)[0] = [7, 1, 1],
      );
    });

    // PubNub takes up to 32 KB, the address the message goes in included.
    test('fits a large fight into one message', () {
      String uuid(int i) => '3f2504e0-4f89-41d3-9a0c-${'$i'.padLeft(12, '0')}';
      final map = BattleMap.ofTokens(
        [
          for (var i = 0; i < 60; i++)
            BattleMapToken(
              id: uuid(i),
              kind: BattleMapTokenKind.npc,
              sourceId: uuid(i),
              name: 'Генлок-розвідник',
              number: i + 1,
              cell: HexCell(i % BattleMap.columns, i ~/ BattleMap.columns),
              health: 100,
              maxHealth: 100,
            ),
        ],
        encounter: Encounter(
          id: uuid(4),
          round: 12,
          turn: 700,
          currentId: uuid(59),
          endedIds: [for (var i = 0; i < 59; i++) uuid(i)],
          previousEndedIds: [for (var i = 0; i < 60; i++) uuid(i)],
          combatants: [
            for (var i = 0; i < 60; i++)
              Combatant(
                tokenId: uuid(i),
                roll: _roll(3, hidesDetails: true),
                turns: 12,
                startedRound: 12,
                setTotal: 10,
              ),
          ],
        ),
      )!;
      final json = jsonEncode(
        _codec.encode(
          BattleMapAnswered(
            id: uuid(1),
            requestId: uuid(2),
            deviceId: uuid(3),
            map: map,
            revision: 1000,
            trust: BattleMapTrust.sure,
            outcomes: {for (var i = 0; i < 40; i++) uuid(i): true},
          ),
        ),
      );

      expect(Uri(pathSegments: [json]).toString().length, lessThan(30 * 1024));
    });

    test('refuses a map with a broken, doubled or misplaced token', () {
      void expectRefused(void Function(List<dynamic> tokens) change) {
        final json = _json(
          BattleMapStateSent(id: 's1', map: _map(), revision: 1),
        );
        change(json['tokens'] as List<dynamic>);

        expect(_codec.decode(json), isNull);
      }

      expectRefused((tokens) => (tokens[0] as Map).remove('n'));
      expectRefused((tokens) => (tokens[0] as Map)['i'] = 'n1');
      expectRefused(
        (tokens) => (tokens[0] as Map)['c'] = (tokens[1] as Map)['c'],
      );
      expectRefused((tokens) => (tokens[0] as Map)['c'] = [-1, 0]);
      // A second token of the same hero.
      expectRefused(
        (tokens) => (tokens[1] as Map)
          ..['k'] = 'hero'
          ..['s'] = 'alistair',
      );
    });

    test('refuses what is not an event it can read', () {
      final json = _json(_sent(const RemoveBattleMapToken('t1')));

      for (final other in <Object?>[
        null,
        'map.action',
        {...json, 'v': BattleMapJsonCodec.version + 1},
        {...json, 'type': 'roll'},
        {...json, 'id': 1},
        {
          ...json,
          'action': {'type': 'dance', 'tokenId': 't1'},
        },
        {
          ...json,
          'action': {
            'type': 'move',
            'tokenId': 't1',
            'to': [1],
          },
        },
      ]) {
        expect(_codec.decode(other), isNull, reason: '$other');
      }
    });
  });
}
