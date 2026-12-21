//lib/models/actions/reach_zone.dart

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
  farSupport,
}

// The hexagons within [meters] of the hero, or of where they stood at the
// start of the turn when [fromTurnStart].
class ReachZone {
  final ReachKind kind;
  final int meters;
  final bool fromTurnStart;

  const ReachZone(this.kind, this.meters, {this.fromTurnStart = false});

  @override
  bool operator ==(Object other) =>
      other is ReachZone &&
      other.kind == kind &&
      other.meters == meters &&
      other.fromTurnStart == fromTurnStart;

  @override
  int get hashCode => Object.hash(kind, meters, fromTurnStart);

  @override
  String toString() =>
      'ReachZone(${kind.name}, $meters${fromTurnStart ? ', turn start' : ''})';
}
