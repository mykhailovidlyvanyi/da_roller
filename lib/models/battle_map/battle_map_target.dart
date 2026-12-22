//lib/models/battle_map/battle_map_target.dart

import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// Whether an action reaches its target.
enum TargetReach {
  inReach,
  tooFar,

  // In a forbidden zone, such as a foe already next to a charging hero.
  tooClose,
}

// The token the hero acts against: another one made active on the battle
// map, while the token of the hero stands on [hero] and stood on [turnStart]
// when the turn started.
class BattleMapTarget {
  final String tokenId;
  final String name;

  // The character of a hero token; null for an NPC.
  final String? characterId;
  final HexCell cell;
  final HexCell hero;
  final HexCell turnStart;

  const BattleMapTarget({
    required this.tokenId,
    required this.name,
    this.characterId,
    required this.cell,
    required this.hero,
    required this.turnStart,
  });

  int get meters => BattleMap.metersBetween(hero, cell);

  // Who the rolls of an action against the target are made against.
  RollTarget get rollTarget =>
      RollTarget(name: name, tokenId: tokenId, characterId: characterId);

  // Whether an action with [zones], see ActionReachService, reaches the
  // target. Null for an action that is made on no one, such as a Move. A
  // forbidden zone wins over the others; any other zone of a strike, a shot or
  // a spell reaches, even where the hero first comes up with a move.
  TargetReach? reachOf(List<ReachZone> zones) {
    if (!zones.any((zone) => zone.kind.reachesTarget)) return null;
    if (cell == hero) return TargetReach.tooClose;

    bool covers(ReachZone zone) =>
        zone.covers(cell, hero: hero, turnStart: turnStart);

    if (zones.any((zone) => zone.kind == ReachKind.forbidden && covers(zone))) {
      return TargetReach.tooClose;
    }

    return zones.any((zone) => zone.kind.reachesTarget && covers(zone))
        ? TargetReach.inReach
        : TargetReach.tooFar;
  }

  @override
  bool operator ==(Object other) =>
      other is BattleMapTarget &&
      other.tokenId == tokenId &&
      other.name == name &&
      other.characterId == characterId &&
      other.cell == cell &&
      other.hero == hero &&
      other.turnStart == turnStart;

  @override
  int get hashCode =>
      Object.hash(tokenId, name, characterId, cell, hero, turnStart);
}
