//lib/models/battle_map/spell_death.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/battle_map/spell_effect.dart';

// What the game master has told of a death.
enum SpellDeathStage { awaited, confirmed, declined }

// A spell that answers to a death.
class DeathReaction {
  // The effect as it was at the moment of the death: on the dead one, or on the mage who
  // gains from the death.
  final SpellEffect effect;

  // The tokens a blast hits. Known once the death is confirmed.
  final List<String> targetIds;

  DeathReaction(this.effect, {Iterable<String> targetIds = const []})
    : targetIds = List.unmodifiable(targetIds);

  List<Object?> get signature => [effect.signature, targetIds];
}

// The death of a token some spells answer to. The game master confirms it first. Then it
// keeps the spells that still wait for somebody, until nothing is left of them.
class SpellDeath {
  final String tokenId;

  // Whether it is a hero who has only fallen to 0 Health, which some spells answer to
  // too. Such a one is dying, not dead.
  final bool isDying;

  final SpellDeathStage stage;

  // Encounter.turn it came in, 0 out of a fight. One that is dealt with stays until the
  // turn is over, so the same death does not work twice. That of a hero stays until they
  // have risen or the fight is over: the map does not know their Health, and the game
  // master could mark them again.
  final int turn;

  // Whether the Health of the hero has risen since: they may die once more.
  final bool hasRisen;

  final List<DeathReaction> reactions;

  SpellDeath({
    required this.tokenId,
    this.isDying = false,
    this.stage = SpellDeathStage.awaited,
    required this.turn,
    this.hasRisen = false,
    required Iterable<DeathReaction> reactions,
  }) : reactions = List.unmodifiable(reactions);

  static String idOf(String tokenId, {required bool isDying}) =>
      isDying ? '$tokenId dying' : tokenId;

  // A token has one death at a time, and one fall to 0 Health.
  String get id => idOf(tokenId, isDying: isDying);

  bool get isAwaited => stage == SpellDeathStage.awaited;

  // Whether nobody has to do anything about it any more.
  bool get isOver => switch (stage) {
    SpellDeathStage.awaited => false,
    SpellDeathStage.confirmed => reactions.isEmpty,
    SpellDeathStage.declined => true,
  };

  DeathReaction? reactionOf(String castId) => reactions.firstWhereOrNull(
    (reaction) => reaction.effect.castId == castId,
  );

  SpellDeath copyWith({
    SpellDeathStage? stage,
    bool? hasRisen,
    Iterable<DeathReaction>? reactions,
  }) => SpellDeath(
    tokenId: tokenId,
    isDying: isDying,
    stage: stage ?? this.stage,
    turn: turn,
    hasRisen: hasRisen ?? this.hasRisen,
    reactions: reactions ?? this.reactions,
  );

  // All there is of it, in a form JSON takes.
  List<Object?> get signature => [
    tokenId,
    isDying,
    stage.name,
    turn,
    if (hasRisen) 'risen',
    for (final reaction in reactions) reaction.signature,
  ];

  static const _equality = DeepCollectionEquality();

  @override
  bool operator ==(Object other) =>
      other is SpellDeath && _equality.equals(other.signature, signature);

  @override
  int get hashCode => _equality.hash(signature);
}
