//lib/data/spells/spell_durations.dart

enum SpellDurationKind {
  rounds,
  magicRounds,
  halfMagicRounds,
  dragonDieRounds,
  encounter,

  // Rounds in a fight, see [SpellDuration.roundsPerMinute], and until dismissed out
  // of one.
  minutes,

  // Hours or until dismissed: the app counts turns only.
  long,
}

// How long a spell lasts. Rounds and minutes paid for on the cast (see
// SpellScaling) are added to these.
class SpellDuration {
  static const int roundsPerMinute = 4;

  final SpellDurationKind kind;
  final int rounds;

  // Mana for one more round, paid at the start of the turn.
  final int? upkeep;

  const SpellDuration.rounds(this.rounds, {this.upkeep})
    : kind = SpellDurationKind.rounds;

  const SpellDuration.magicRounds()
    : kind = SpellDurationKind.magicRounds,
      rounds = 0,
      upkeep = null;

  const SpellDuration.halfMagicRounds({this.upkeep})
    : kind = SpellDurationKind.halfMagicRounds,
      rounds = 0;

  const SpellDuration.dragonDieRounds()
    : kind = SpellDurationKind.dragonDieRounds,
      rounds = 0,
      upkeep = null;

  const SpellDuration.encounter()
    : kind = SpellDurationKind.encounter,
      rounds = 0,
      upkeep = null;

  const SpellDuration.minutes(int minutes)
    : kind = SpellDurationKind.minutes,
      rounds = minutes * roundsPerMinute,
      upkeep = null;

  const SpellDuration.long()
    : kind = SpellDurationKind.long,
      rounds = 0,
      upkeep = null;
}

// The spells the app keeps track of, by spell id. Not here: spells over at
// once, glyphs that wait for a victim, and spells that last until the target
// passes a test, which only the GM sees.
const Map<String, SpellDuration> spellDurations = {
  // Kept going for Mana.
  'haste': SpellDuration.rounds(1, upkeep: 10),
  'repulsion_field': SpellDuration.rounds(1, upkeep: 1),
  'heroic_defense': SpellDuration.halfMagicRounds(upkeep: 4),
  'small_animal_form': SpellDuration.rounds(1, upkeep: 1),
  'large_animal_form': SpellDuration.rounds(1, upkeep: 3),
  'wrath_of_the_elvhen': SpellDuration.rounds(1, upkeep: 2),
  'inferno': SpellDuration.rounds(1, upkeep: 10),
  'levitate': SpellDuration.rounds(1, upkeep: 1),
  'miasma': SpellDuration.rounds(1, upkeep: 2),
  'shape_earth': SpellDuration.rounds(1, upkeep: 1),
  'blizzard': SpellDuration.rounds(1, upkeep: 10),
  'death_cloud': SpellDuration.rounds(1, upkeep: 10),
  'invigorate': SpellDuration.rounds(1, upkeep: 1),
  'tempest': SpellDuration.rounds(1, upkeep: 10),
  'earthquake': SpellDuration.rounds(1, upkeep: 5),

  // A number of rounds set on the cast.
  'force_field': SpellDuration.rounds(1),
  'arcane_shield': SpellDuration.rounds(1),
  'fade_shield': SpellDuration.rounds(1),
  'daze': SpellDuration.rounds(1),
  'pull_of_the_abyss': SpellDuration.rounds(1),
  'cone_of_cold': SpellDuration.halfMagicRounds(),
  'stinging_swarm': SpellDuration.halfMagicRounds(),
  'spell_shield': SpellDuration.magicRounds(),
  'spellbloom': SpellDuration.magicRounds(),
  'death_magic': SpellDuration.magicRounds(),
  'death_syphon': SpellDuration.magicRounds(),
  'winters_grasp': SpellDuration.magicRounds(),
  'misdirection_hex': SpellDuration.magicRounds(),
  'curse_of_mortality': SpellDuration.magicRounds(),
  'death_hex': SpellDuration.magicRounds(),
  'spirit_mark': SpellDuration.magicRounds(),
  'lasting_mark': SpellDuration.magicRounds(),
  'mass_paralysis': SpellDuration.magicRounds(),
  'rejuvenate': SpellDuration.magicRounds(),
  'mass_rejuvenation': SpellDuration.magicRounds(),
  'weakness': SpellDuration.dragonDieRounds(),

  // Until the end of the encounter.
  'heroic_aura': SpellDuration.encounter(),
  'heroic_offense': SpellDuration.encounter(),
  'mana_drain': SpellDuration.encounter(),
  'mana_cleanse': SpellDuration.encounter(),
  'spell_might': SpellDuration.encounter(),
  'affliction_hex': SpellDuration.encounter(),
  'vulnerability_hex': SpellDuration.encounter(),
  'entropic_cloud': SpellDuration.encounter(),
  'paralyze': SpellDuration.encounter(),
  'anti_magic_ward': SpellDuration.encounter(),
  'life_ward': SpellDuration.encounter(),
  'glyph_of_warding': SpellDuration.encounter(),

  // Minutes.
  'frost_weapons': SpellDuration.minutes(1),
  'flaming_weapons': SpellDuration.minutes(1),
  'telekinetic_weapons': SpellDuration.minutes(1),
  'aura_of_might': SpellDuration.minutes(1),
  'elemental_mastery': SpellDuration.minutes(1),

  // Longer, or until dismissed.
  'rock_armor': SpellDuration.long(),
  'spell_wisp': SpellDuration.long(),
  'vicious_beast_form': SpellDuration.long(),
  'shelter': SpellDuration.long(),
  'hallucination': SpellDuration.long(),
  'summon_beast': SpellDuration.long(),
  'animate_dead': SpellDuration.long(),
  'wind_weaving': SpellDuration.long(),
};
