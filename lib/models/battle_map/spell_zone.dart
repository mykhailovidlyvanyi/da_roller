//lib/models/battle_map/spell_zone.dart

import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/lasting_spell.dart';

export 'package:da_roller/models/battle_map/lasting_spell.dart';

// The Spell Shield of the cast [castId], on the token [tokenId].
typedef PaidShield = ({String tokenId, String castId});

// A spell that lasts in a place of the battle map, whoever stands there. What it does
// to them is in the catalog, see spellZoneRules.
class SpellZone extends LastingSpell {
  // Null for a zone around the caster, which moves with their token and is gone
  // with it.
  final HexCell? center;

  // In metres.
  final int radius;

  // The side of the caster now. Once their token has left the map, the last one it had.
  final BattleMapSide casterSide;

  // The tokens that failed the test of their stay in it, and those that passed it, see
  // SpellZoneRule.testsStay. One who leaves is in neither.
  final List<String> failedIds;
  final List<String> passedIds;

  // The Spell Shields that have paid for it, each once. It does nothing to their mages
  // while they last.
  final List<PaidShield> paidShields;

  // Whether it was set on fire, see SpellZoneRule.fire.
  final bool isBurning;

  // Whether a zone that works once has done so. It goes once that is over.
  final bool isUsed;

  // How many events it has had, so each of them has an id of its own.
  final int eventCount;

  SpellZone({
    required super.castId,
    required super.spellId,
    super.step = 0,
    required super.casterId,
    required this.casterSide,
    super.magic = 0,
    super.spellpower = 0,
    required super.span,
    super.rounds,
    super.endRound,
    super.hasUpkeep = false,
    required this.center,
    required this.radius,
    Iterable<String> failedIds = const [],
    Iterable<String> passedIds = const [],
    Iterable<PaidShield> paidShields = const [],
    this.isBurning = false,
    this.isUsed = false,
    this.eventCount = 0,
  }) : failedIds = List.unmodifiable(failedIds),
       passedIds = List.unmodifiable(passedIds),
       paidShields = List.unmodifiable(paidShields);

  // The cast id of what it leaves on those who were in it: that goes on when the zone
  // is over.
  String get leftCastId => '$castId left';

  bool hasTested(String tokenId) =>
      failedIds.contains(tokenId) || passedIds.contains(tokenId);

  SpellZone withTested(String tokenId, {required bool hasPassed}) => copyWith(
    failedIds: [
      for (final id in failedIds)
        if (id != tokenId) id,
      if (!hasPassed) tokenId,
    ],
    passedIds: [
      for (final id in passedIds)
        if (id != tokenId) id,
      if (hasPassed) tokenId,
    ],
  );

  SpellZone copyWith({
    BattleMapSide? casterSide,
    SpellEffectSpan? span,
    int? rounds,
    int? Function()? endRound,
    bool? hasUpkeep,
    Iterable<String>? failedIds,
    Iterable<String>? passedIds,
    Iterable<PaidShield>? paidShields,
    bool? isBurning,
    bool? isUsed,
    int? eventCount,
  }) => SpellZone(
    castId: castId,
    spellId: spellId,
    step: step,
    casterId: casterId,
    casterSide: casterSide ?? this.casterSide,
    magic: magic,
    spellpower: spellpower,
    span: span ?? this.span,
    rounds: rounds ?? this.rounds,
    endRound: endRound == null ? this.endRound : endRound(),
    hasUpkeep: hasUpkeep ?? this.hasUpkeep,
    center: center,
    radius: radius,
    failedIds: failedIds ?? this.failedIds,
    passedIds: passedIds ?? this.passedIds,
    paidShields: paidShields ?? this.paidShields,
    isBurning: isBurning ?? this.isBurning,
    isUsed: isUsed ?? this.isUsed,
    eventCount: eventCount ?? this.eventCount,
  );

  // All there is of it, in a form JSON takes. The order of [failedIds], of
  // [passedIds] and of [paidShields] does not matter.
  List<Object?> get signature => [
    castId,
    spellId,
    step,
    casterId,
    casterSide.name,
    magic,
    spellpower,
    span.name,
    rounds,
    endRound,
    hasUpkeep,
    center?.column,
    center?.row,
    radius,
    isBurning,
    isUsed,
    eventCount,
    failedIds.length,
    ...[...failedIds]..sort(),
    passedIds.length,
    ...[...passedIds]..sort(),
    ...[for (final paid in paidShields) '${paid.tokenId} ${paid.castId}']
      ..sort(),
  ];

  @override
  bool operator ==(Object other) =>
      other is SpellZone && _areSame(other.signature, signature);

  @override
  int get hashCode => Object.hashAll(signature);
}

// What makes a zone work on a token.
enum SpellZoneTrigger {
  // Its move began outside and ended inside. For a zone that tests each stay in it also
  // that the zone was cast over it, or that it became an enemy there.
  entered,

  // Its turn has started inside.
  turnStarted,

  // It has moved within the zone.
  moved,

  // The zone was set on fire with it inside.
  ignited,

  // It has left the zone.
  left,

  // Not of a zone: a spell pushed it into something, and the game master tells what
  // comes of it.
  bumped,
}

// How the test of a token against a zone stands.
enum SpellZoneTest {
  // Nobody has to roll it.
  none,
  awaited,

  // Failed, but it may be made again, see TestRoll.canReroll.
  rerollable,
  passed,
  failed;

  bool get isOver => this == passed || this == failed;
}

// What a zone has to do to one token now: the test of the token and the roll of the
// caster that are awaited. It goes with the turn it happened in.
class SpellZoneEvent {
  final String castId;
  final String spellId;
  final String targetId;
  final SpellZoneTrigger trigger;

  // Encounter.turn it happened in, 0 out of a fight, and the number of the event of
  // its zone. A turn taken back starts under another number, so an event after it
  // never has the id of one that was taken back.
  final int turn;
  final int serial;

  final SpellZoneTest test;

  // Whether the caster has rolled the damage.
  final bool isRolled;

  const SpellZoneEvent({
    required this.castId,
    required this.spellId,
    required this.targetId,
    required this.trigger,
    required this.turn,
    required this.serial,
    this.test = SpellZoneTest.none,
    this.isRolled = false,
  });

  String get id => '$castId $targetId $turn.$serial';

  // Whether [zone] does it to the token [tokenId].
  bool isOfZone(SpellZone zone, String tokenId) =>
      castId == zone.castId &&
      targetId == tokenId &&
      trigger != SpellZoneTrigger.bumped;

  SpellZoneEvent copyWith({SpellZoneTest? test, bool? isRolled, int? turn}) =>
      SpellZoneEvent(
        castId: castId,
        spellId: spellId,
        targetId: targetId,
        trigger: trigger,
        turn: turn ?? this.turn,
        serial: serial,
        test: test ?? this.test,
        isRolled: isRolled ?? this.isRolled,
      );

  List<Object?> get signature => [
    castId,
    spellId,
    targetId,
    trigger.name,
    turn,
    serial,
    test.name,
    isRolled,
  ];

  @override
  bool operator ==(Object other) =>
      other is SpellZoneEvent && _areSame(other.signature, signature);

  @override
  int get hashCode => Object.hashAll(signature);
}

bool _areSame(List<Object?> one, List<Object?> other) {
  if (one.length != other.length) return false;

  for (var index = 0; index < one.length; index++) {
    if (one[index] != other[index]) return false;
  }
  return true;
}
