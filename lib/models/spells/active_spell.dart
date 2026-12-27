//lib/models/spells/active_spell.dart

// A spell the character cast that still lasts. It keeps what the cast gave,
// so a later change of Magic does not change its length.
class ActiveSpell {
  final String spellId;

  // The power step it was cast at.
  final int step;

  // False when someone else is under the spell: then it changes nothing on
  // the sheet of the caster, who still pays to keep it going.
  final bool onSelf;

  // Rounds left, the current one included. 0 at the start of a turn means
  // that the spell ends unless its upkeep is paid. Null for a spell that is
  // not counted in rounds.
  final int? roundsLeft;

  // Mana for one more round, or null for a spell that cannot be extended.
  final int? upkeep;

  // How many more times it can be extended. Null for no limit.
  final int? extensionsLeft;

  // True for a spell that lasts until the end of the encounter. A spell of
  // minutes or hours has neither this nor rounds: the player ends it.
  final bool endsWithEncounter;

  // DiceRollResult.id of the cast, to end the spell when the cast comes to
  // nothing.
  // Not saved.
  final String? castId;

  const ActiveSpell({
    required this.spellId,
    this.step = 0,
    this.onSelf = true,
    this.roundsLeft,
    this.upkeep,
    this.extensionsLeft,
    this.endsWithEncounter = false,
    this.castId,
  });

  bool get canExtend => upkeep != null && extensionsLeft != 0;

  bool get needsUpkeep => roundsLeft == 0;

  ActiveSpell copyWith({bool? onSelf, int? roundsLeft, int? extensionsLeft}) {
    return ActiveSpell(
      spellId: spellId,
      step: step,
      onSelf: onSelf ?? this.onSelf,
      roundsLeft: roundsLeft ?? this.roundsLeft,
      upkeep: upkeep,
      extensionsLeft: extensionsLeft ?? this.extensionsLeft,
      endsWithEncounter: endsWithEncounter,
      castId: castId,
    );
  }
}
