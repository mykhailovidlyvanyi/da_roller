//lib/models/battle_map/lasting_spell.dart

// What a spell on the battle map lasts for.
enum SpellEffectSpan {
  // Rounds counted by the turns of the caster.
  rounds,

  // Minutes: rounds while a fight goes on, and until somebody ends it out of one.
  minutes,

  // The rest of the fight.
  encounter,

  // Until somebody ends it.
  untilRemoved,

  // Until the next turn of the target starts, or for as many of their turns as it has
  // rounds. Only for what is on a token.
  targetTurn,

  // Rounds counted from the one it was put in, that one included. It ends at the start
  // of the turn of the target, and the turns of the caster change nothing. Only for
  // what is on a token.
  targetRounds,
}

// A spell that lasts on the battle map, on a token or in a place. It keeps what the
// cast gave, so a later change of the caster does not change it.
abstract class LastingSpell {
  // DiceRollResult.id of the cast, the same for all it has put on the map. What a
  // zone leaves on those who were in it has an id of its own, see
  // SpellZone.leftCastId.
  final String castId;
  final String spellId;

  // The power step it was cast at.
  final int step;

  // The token of the caster, which may have left the map.
  final String casterId;

  // Of the caster, at the cast.
  final int magic;
  final int spellpower;

  final SpellEffectSpan span;

  // How many rounds it lasts, for the spans that count them, while no fight that
  // has begun counts them, see [endRound].
  final int? rounds;

  // The round in which it ends, at the start of the turn of the caster, or of the
  // target, see SpellEffectSpan.targetRounds. Null until a fight counts it. So nothing
  // has to change from round to round.
  final int? endRound;

  // Whether the caster may still pay for one more round. Such a spell waits for
  // the Mana for a turn when its rounds are over, and does nothing meanwhile.
  final bool hasUpkeep;

  const LastingSpell({
    required this.castId,
    required this.spellId,
    required this.step,
    required this.casterId,
    required this.magic,
    required this.spellpower,
    required this.span,
    required this.rounds,
    required this.endRound,
    required this.hasUpkeep,
  });

  bool get countsRounds =>
      span == SpellEffectSpan.rounds || span == SpellEffectSpan.minutes;
}
