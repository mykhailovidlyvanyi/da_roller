//lib/models/actions/reach_zone.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';

// What the hexagons of a zone around the hero mean for an action.
enum ReachKind {
  // The action cannot be made on what stands here.
  forbidden,

  // Where the hero can get to on the way, before the strike.
  move,

  // What the action reaches: a strike, or the short range of a shot.
  attack,

  // The long range of a shot, or how far the blast of an area spell reaches
  // past where it can be centred.
  farAttack,

  // What a helpful action reaches, such as a healing or protecting spell.
  support,

  // How far a helpful area reaches past where it can be centred.
  farSupport;

  // Whether the action can be made on what stands here. A move only leads
  // the hero closer.
  bool get reachesTarget => switch (this) {
    forbidden || move => false,
    attack || farAttack || support || farSupport => true,
  };
}

// The hexagons within [meters] of the hero, or of where they stood at the
// start of the turn when [fromTurnStart].
class ReachZone {
  final ReachKind kind;
  final int meters;
  final bool fromTurnStart;

  const ReachZone(this.kind, this.meters, {this.fromTurnStart = false});

  // A zone of a spell whose range is what the caster can see, such as
  // Levitate: every hexagon of the map. Whether the target is in sight is
  // left to the players.
  const ReachZone.inSight(this.kind)
    : meters = inSightMeters,
      fromTurnStart = false;

  // Farther than any two hexagons of the map are apart.
  static const int inSightMeters = 1 << 30;

  // What [cell] is for an action of [zones] made by the hero on [hero], who
  // stood on [turnStart] when the turn started, or null when it is out of all
  // of them. A forbidden zone wins over the others, the nearest of them over
  // the rest. The hexagon of the hero is in none.
  static ReachKind? kindAt(
    List<ReachZone> zones, {
    required HexCell hero,
    required HexCell turnStart,
    required HexCell cell,
  }) {
    if (cell == hero) return null;

    bool covers(ReachZone zone) =>
        zone.covers(cell, hero: hero, turnStart: turnStart);

    final forbidden = zones.any(
      (zone) => zone.kind == ReachKind.forbidden && covers(zone),
    );
    if (forbidden) return ReachKind.forbidden;

    return zones
        .where((zone) => zone.kind != ReachKind.forbidden && covers(zone))
        .map((zone) => zone.kind)
        .firstOrNull;
  }

  // Whether [cell] is within the zone, for the hero on [hero] who stood on
  // [turnStart] when the turn started.
  bool covers(
    HexCell cell, {
    required HexCell hero,
    required HexCell turnStart,
  }) =>
      BattleMap.metersBetween(fromTurnStart ? turnStart : hero, cell) <= meters;

  @override
  bool operator ==(Object other) =>
      other is ReachZone &&
      other.kind == kind &&
      other.meters == meters &&
      other.fromTurnStart == fromTurnStart;

  @override
  int get hashCode => Object.hash(kind, meters, fromTurnStart);

  @override
  String toString() => meters == inSightMeters
      ? 'ReachZone(${kind.name}, in sight)'
      : 'ReachZone(${kind.name}, $meters${fromTurnStart ? ', turn start' : ''})';
}
