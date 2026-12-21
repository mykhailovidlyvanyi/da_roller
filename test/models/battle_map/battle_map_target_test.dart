//test/models/battle_map/battle_map_target_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map_target.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';

void main() {
  const hero = HexCell(10, 10);

  BattleMapTarget at(int column, {HexCell turnStart = hero}) => BattleMapTarget(
    tokenId: 'genlock',
    name: 'Genlock',
    cell: HexCell(column, 10),
    hero: hero,
    turnStart: turnStart,
  );

  test('tells the metres to the target', () {
    expect(at(13).meters, 6);
  });

  test('a melee attack reaches only the hexagons next to the hero', () {
    const melee = [ReachZone(ReachKind.attack, 2)];

    expect(at(11).reachOf(melee), TargetReach.inReach);
    expect(at(12).reachOf(melee), TargetReach.tooFar);
  });

  test('a shot reaches as far as its long range', () {
    const bow = [
      ReachZone(ReachKind.attack, 4),
      ReachZone(ReachKind.farAttack, 8),
    ];

    expect(at(12).reachOf(bow), TargetReach.inReach);
    expect(at(14).reachOf(bow), TargetReach.inReach);
    expect(at(15).reachOf(bow), TargetReach.tooFar);
  });

  test('a target that a charge only runs up to is out of reach and one next '
      'to the hero is too close', () {
    const charge = [
      ReachZone(ReachKind.forbidden, 2),
      ReachZone(ReachKind.move, 6),
      ReachZone(ReachKind.attack, 8),
    ];

    expect(at(11).reachOf(charge), TargetReach.tooClose);
    expect(at(13).reachOf(charge), TargetReach.inReach);
    expect(at(14).reachOf(charge), TargetReach.inReach);
    expect(at(15).reachOf(charge), TargetReach.tooFar);
  });

  test('counts a zone of the turn start from where the hero stood then', () {
    const backstab = [
      ReachZone(ReachKind.forbidden, 2, fromTurnStart: true),
      ReachZone(ReachKind.move, 8),
      ReachZone(ReachKind.attack, 10),
    ];

    expect(
      at(11, turnStart: const HexCell(12, 10)).reachOf(backstab),
      TargetReach.tooClose,
    );
    expect(at(11).reachOf(backstab), TargetReach.tooClose);
    expect(
      at(11, turnStart: const HexCell(5, 10)).reachOf(backstab),
      TargetReach.inReach,
    );
  });

  test('a helpful spell reaches its target too', () {
    const heal = [ReachZone(ReachKind.support, 6)];

    expect(at(13).reachOf(heal), TargetReach.inReach);
    expect(at(14).reachOf(heal), TargetReach.tooFar);
  });

  test('an action made on no one has no reach', () {
    expect(at(11).reachOf(const []), isNull);
    expect(at(11).reachOf(const [ReachZone(ReachKind.move, 8)]), isNull);
  });
}
