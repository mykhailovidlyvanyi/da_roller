//lib/models/battle_map/battle_map_target.dart

import 'package:flutter/foundation.dart';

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

// How the hero picks the targets a spell goes on to after the first one, as
// the arcs of Chain Lightning. While [pickerId] picks, a tap on another token
// on the map within [meters] of the first target adds or takes it out, up to
// [max] of them, and [onCount] hears how many there are.
class SecondaryTargetPicking {
  // Who picks now, such as the key of a spell, or null while no one does.
  final String? pickerId;
  final int meters;

  final void Function(
    String pickerId, {
    required int meters,
    required int max,
    required ValueChanged<int> onCount,
  })
  start;
  final VoidCallback stop;

  const SecondaryTargetPicking({
    required this.pickerId,
    required this.meters,
    required this.start,
    required this.stop,
  });
}

// The token the one who acts, a hero or an NPC of the game master, is against,
// while their own token stands on [hero] and stood on [turnStart] when the
// turn started. A spell may go on from it to [secondaries].
class BattleMapTarget {
  final String tokenId;
  final String name;

  // The character of a hero token; null for an NPC.
  final String? characterId;
  final HexCell cell;
  final HexCell hero;
  final HexCell turnStart;

  // The targets picked after this one, in the order they were picked.
  final List<BattleMapTarget> secondaries;

  // Null where no more targets can be picked, as on a test screen.
  final SecondaryTargetPicking? picking;

  // This target as it is by now, for what outlives the build it was made for: null
  // once it or the one who acts has left the map.
  final BattleMapTarget? Function()? latest;

  const BattleMapTarget({
    required this.tokenId,
    required this.name,
    this.characterId,
    required this.cell,
    required this.hero,
    required this.turnStart,
    this.secondaries = const [],
    this.picking,
    this.latest,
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
      other.turnStart == turnStart &&
      listEquals(other.secondaries, secondaries);

  @override
  int get hashCode => Object.hash(
    tokenId,
    name,
    characterId,
    cell,
    hero,
    turnStart,
    Object.hashAll(secondaries),
  );
}
