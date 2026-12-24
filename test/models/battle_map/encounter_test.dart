//test/models/battle_map/encounter_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';

const _gm = BattleMapActor.gameMaster();

BattleMapActor _hero(String id) => BattleMapActor.hero(id);

// Rolls [total] with this Dragon Die.
RollInitiative _roll(
  String tokenId,
  int total, {
  int dragon = 3,
  int focus = 0,
  int dexterity = 0,
  bool isReroll = false,
}) => RollInitiative(
  encounterId: 'fight',
  tokenId: tokenId,
  isReroll: isReroll,
  roll: InitiativeRoll(
    dice: [3, 3, dragon],
    modifier: total - 6 - dragon,
    focusBonus: focus,
    dexterity: dexterity,
  ),
);

// Heroes a, b, c and d, and two copies of a genlock, n1 and n2.
final _map = [
  for (final id in ['a', 'b', 'c', 'd'])
    AddBattleMapToken(
      tokenId: id,
      kind: BattleMapTokenKind.hero,
      sourceId: id,
      name: id,
    ),
  for (final id in ['n1', 'n2'])
    AddBattleMapToken(
      tokenId: id,
      kind: BattleMapTokenKind.npc,
      sourceId: 'genlock',
      name: 'Genlock',
      health: 10,
      maxHealth: 10,
    ),
].fold(const BattleMap(), (map, action) => map.apply(action, by: _gm)!);

BattleMap _after(BattleMap map, List<BattleMapAction> actions) =>
    actions.fold(map, (map, action) => map.apply(action, by: _gm)!);

List<String> _order(BattleMap map) => [
  for (final one in map.turnOrder) one.token.id,
];

BattleMap _next(BattleMap map) =>
    map.apply(EndTurn(map.encounter!.turn), by: _gm)!;

BattleMap _back(BattleMap map) =>
    map.apply(StepTurnBack(map.encounter!.turn), by: _gm)!;

// Whose turns follow, with the round of each.
List<String> _turns(BattleMap map, int count) {
  final turns = <String>[];
  for (var i = 0; i < count; i++) {
    turns.add('${map.encounter!.currentId}${map.encounter!.round}');
    map = _next(map);
  }
  return turns;
}

void main() {
  final rolled = _after(_map, [_roll('b', 12), _roll('a', 15), _roll('c', 9)]);
  final fight = _after(rolled, [const BeginEncounter()]);

  group('Initiative order', () {
    test('goes from the highest total to the lowest', () {
      expect(_order(rolled), ['a', 'b', 'c']);
      expect(rolled.outOfOrder.map((token) => token.id), ['d', 'n1', 'n2']);
      expect(rolled.encounter!.hasBegun, isFalse);
      expect(rolled.currentToken, isNull);
    });

    test('settles a tie by the Dragon Die, the focus and the Dexterity', () {
      final map = _after(_map, [
        _roll('n1', 12, dragon: 2, focus: 3, dexterity: 5),
        _roll('d', 12, dexterity: 2),
        _roll('c', 12, dexterity: 4),
        _roll('b', 12, focus: 2, dexterity: 1),
        _roll('a', 12, focus: 3),
      ]);

      expect(_order(map), ['a', 'b', 'c', 'd', 'n1']);
      expect(_order(map).any(map.isTied), isFalse);
    });

    test('leaves a full tie to the game master, who may settle it', () {
      final tied = _after(_map, [_roll('b', 12), _roll('a', 12)]);
      expect(_order(tied), ['b', 'a']);
      expect(tied.isTied('a') && tied.isTied('b'), isTrue);

      final kept = _after(tied, [const SettleInitiativeTie('b')]);
      expect(_order(kept), ['b', 'a']);
      expect(kept.isTied('a') || kept.isTied('b'), isFalse);

      final swapped = _after(tied, [
        const PlaceInOrder(tokenId: 'a', beforeId: 'b'),
      ]);
      expect(_order(swapped), ['a', 'b']);
      expect(swapped.isTied('a') || swapped.isTied('b'), isFalse);

      final third = _after(kept, [_roll('c', 12)]);
      expect(_order(third), ['b', 'a', 'c']);
      expect(third.isTied('c'), isTrue);
    });

    test('does not ask about the copies of one NPC', () {
      final map = _after(_map, [_roll('n1', 12), _roll('n2', 12)]);

      expect(map.isTied('n1') || map.isTied('n2'), isFalse);
    });

    test('counts the first roll, and then only a reroll', () {
      expect(rolled.apply(_roll('c', 18), by: _gm), isNull);

      final rerolled = _after(rolled, [_roll('c', 18, isReroll: true)]);
      expect(_order(rerolled), ['c', 'a', 'b']);
    });

    test('follows a total the game master sets', () {
      final map = _after(rolled, [
        const SetInitiative(tokenId: 'c', total: 13),
      ]);

      expect(_order(map), ['a', 'c', 'b']);
      expect(map.encounter!.combatantOf('c')!.total, 13);
    });

    test('keeps the one who seized the initiative on top', () {
      final map = _after(rolled, [const SeizeInitiative('c'), _roll('d', 18)]);
      expect(_order(map), ['c', 'd', 'a', 'b']);

      expect(_order(_after(map, [const SeizeInitiative('b')])), [
        'b',
        'c',
        'd',
        'a',
      ]);
    });
  });

  group('Turns of an encounter', () {
    test('go through the order round by round', () {
      expect(_turns(fight, 5), ['a1', 'b1', 'c1', 'a2', 'b2']);
      expect(rolled.apply(const EndTurn(0), by: _gm), isNull);
    });

    test('pass once when two devices end the same one', () {
      final turn = fight.encounter!.turn;
      final next = fight.apply(EndTurn(turn), by: _hero('a'))!;

      expect(next.encounter!.currentId, 'b');
      expect(next.apply(EndTurn(turn), by: _gm), isNull);
    });

    test('may be ended only by the one who has it and the game master', () {
      final turn = fight.encounter!.turn;

      expect(fight.apply(EndTurn(turn), by: _hero('b')), isNull);
      for (final action in [
        const BeginEncounter(),
        const EndEncounter(),
        StepTurnBack(turn),
        const SeizeInitiative('b'),
        const SetInitiative(tokenId: 'a', total: 3),
        const PlaceInOrder(tokenId: 'a'),
        _roll('d', 10),
      ]) {
        expect(
          (action is BeginEncounter ? rolled : fight).apply(
            action,
            by: _hero('a'),
          ),
          isNull,
          reason: '${action.runtimeType}',
        );
      }
    });

    test('step back over a round and do not start again', () {
      final second = _next(_next(_next(fight)));
      expect(second.encounter!.round, 2);

      final back = _back(second);
      expect(back.encounter!.currentId, 'c');
      expect(back.encounter!.round, 1);

      final again = _next(back);
      expect(again.encounter!.currentId, 'a');
      expect(again.encounter!.round, 2);
      expect(again.encounter!.combatantOf('a')!.turns, 2);

      expect(fight.apply(StepTurnBack(fight.encounter!.turn), by: _gm), isNull);
    });

    test('skip a defeated NPC until it is healed', () {
      final map = _after(_map, [
        _roll('n1', 15),
        _roll('a', 12),
        const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -10),
        const BeginEncounter(),
      ]);
      expect(_turns(map, 2), ['a1', 'a2']);

      final healed = _after(map, [
        const ChangeBattleMapTokenHealth(tokenId: 'n1', change: 3),
      ]);
      expect(_turns(healed, 3), ['a1', 'n11', 'n12']);
    });

    test('pass on when the token leaves the map', () {
      final map = _after(fight, [const RemoveBattleMapToken('a')]);

      expect(_order(map), ['b', 'c']);
      expect(_turns(map, 3), ['b1', 'c1', 'b2']);
    });

    test('pass on when the NPC is deleted, and end with the last token', () {
      final map = _after(_map, [
        _roll('n1', 15),
        _roll('a', 12),
        const BeginEncounter(),
        const RemoveNpcFromBattleMap('genlock'),
      ]);
      expect(map.encounter!.currentId, 'a');
      expect(map.encounter!.combatants, hasLength(1));

      expect(_after(map, [const ClearBattleMap()]), const BattleMap());
    });

    test('let one who comes in the middle act once in the round', () {
      final late = _after(_next(fight), [_roll('d', 18)]);
      expect(late.encounter!.currentId, 'b');
      expect(_turns(late, 5), ['b1', 'd1', 'c1', 'd2', 'a2']);
    });

    test('do not give a second turn to one who seized the initiative', () {
      final map = _after(_next(fight), [const SeizeInitiative('b')]);

      expect(_turns(map, 4), ['b1', 'c1', 'b2', 'a2']);
    });

    test('wait when nobody can act', () {
      final map = _after(_map, [
        _roll('n1', 15),
        const BeginEncounter(),
        const RemoveBattleMapToken('n1'),
      ]);
      expect(map.encounter!.currentId, isNull);

      expect(_after(map, [_roll('a', 12)]).encounter!.currentId, 'a');
    });
  });

  test('two maps with another fight are not the same', () {
    final other = _next(fight);

    expect(other == fight, isFalse);
    expect(other.checksum, isNot(fight.checksum));
    expect(_back(other).checksum, isNot(fight.checksum));
    expect(_after(fight, [const EndEncounter()]), _map);
    expect(_after(fight, [const EndEncounter()]).checksum, _map.checksum);
  });
}
