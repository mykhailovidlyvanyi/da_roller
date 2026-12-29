//lib/models/battle_map/spell_effect.dart

// What a spell effect lasts for.
enum SpellEffectSpan {
  // Rounds counted by the turns of the caster.
  rounds,

  // Minutes: rounds while a fight goes on, and until somebody ends it out of one.
  minutes,

  // The rest of the fight.
  encounter,

  // Until somebody ends it.
  untilRemoved,
}

// A spell that lasts on a token of the battle map: a hero or a copy of an NPC. It
// keeps what the cast gave, so a later change of the caster does not change it.
// What it does to the target is in the catalog, see spellEffectRules.
class SpellEffect {
  // DiceRollResult.id of the cast, the same for all its targets.
  final String castId;
  final String spellId;

  // The power step it was cast at.
  final int step;

  // The tokens. That of the caster may have left the map.
  final String casterId;
  final String targetId;

  // Of the caster, at the cast.
  final int magic;
  final int spellpower;

  // Whether the target passed the test against the spell. False without one.
  final bool isResisted;

  final SpellEffectSpan span;

  // How many rounds it lasts, for the spans that count them, while no fight that
  // has begun counts them, see [endRound].
  final int? rounds;

  // The round in which it ends, at the start of the turn of the caster. Null until
  // a fight counts it. So nothing has to change from round to round.
  final int? endRound;

  // Whether the caster may still pay for one more round. Such an effect waits for
  // the Mana for a turn when its rounds are over, and does nothing meanwhile.
  final bool hasUpkeep;

  // Whether it ends once the target takes any damage.
  final bool endsOnDamage;

  // What happens to it from turn to turn, by the turns of the target, see
  // Combatant.turns: the turn it was put in, of the last test against it and of the
  // last roll the caster made for it. 0 for none in this fight. A turn that is
  // stepped back to has the same number, so nothing works twice in it.
  final int putAt;
  final int triedAt;
  final int rolledAt;

  // The turn of the last failed test that could still be made again, see
  // TestRoll.canReroll. It counts as failed only once [triedAt] tells so.
  final int rerollAt;

  // How many of the tests on the turns of the target have failed.
  final int failures;

  const SpellEffect({
    required this.castId,
    required this.spellId,
    this.step = 0,
    required this.casterId,
    required this.targetId,
    this.magic = 0,
    this.spellpower = 0,
    this.isResisted = false,
    required this.span,
    this.rounds,
    this.endRound,
    this.hasUpkeep = false,
    this.endsOnDamage = false,
    this.putAt = 0,
    this.triedAt = 0,
    this.rolledAt = 0,
    this.rerollAt = 0,
    this.failures = 0,
  });

  String get id => '$castId $targetId';

  bool get countsRounds =>
      span == SpellEffectSpan.rounds || span == SpellEffectSpan.minutes;

  // Whether it is the same spell on the same target as [other], whoever has cast
  // them. A token has only one of these.
  bool isSameOnTarget(SpellEffect other) =>
      other.spellId == spellId && other.targetId == targetId;

  SpellEffect copyWith({
    int? rounds,
    int? Function()? endRound,
    bool? hasUpkeep,
    bool? isResisted,
    int? putAt,
    int? triedAt,
    int? rolledAt,
    int? rerollAt,
    int? failures,
  }) => SpellEffect(
    castId: castId,
    spellId: spellId,
    step: step,
    casterId: casterId,
    targetId: targetId,
    magic: magic,
    spellpower: spellpower,
    isResisted: isResisted ?? this.isResisted,
    span: span,
    rounds: rounds ?? this.rounds,
    endRound: endRound == null ? this.endRound : endRound(),
    hasUpkeep: hasUpkeep ?? this.hasUpkeep,
    endsOnDamage: endsOnDamage,
    putAt: putAt ?? this.putAt,
    triedAt: triedAt ?? this.triedAt,
    rolledAt: rolledAt ?? this.rolledAt,
    rerollAt: rerollAt ?? this.rerollAt,
    failures: failures ?? this.failures,
  );

  // All there is of it, in a form JSON takes.
  List<Object?> get signature => [
    castId,
    spellId,
    step,
    casterId,
    targetId,
    magic,
    spellpower,
    isResisted,
    span.name,
    rounds,
    endRound,
    hasUpkeep,
    endsOnDamage,
    putAt,
    triedAt,
    rolledAt,
    rerollAt,
    failures,
  ];

  @override
  bool operator ==(Object other) =>
      other is SpellEffect &&
      other.castId == castId &&
      other.spellId == spellId &&
      other.step == step &&
      other.casterId == casterId &&
      other.targetId == targetId &&
      other.magic == magic &&
      other.spellpower == spellpower &&
      other.isResisted == isResisted &&
      other.span == span &&
      other.rounds == rounds &&
      other.endRound == endRound &&
      other.hasUpkeep == hasUpkeep &&
      other.endsOnDamage == endsOnDamage &&
      other.putAt == putAt &&
      other.triedAt == triedAt &&
      other.rolledAt == rolledAt &&
      other.rerollAt == rerollAt &&
      other.failures == failures;

  @override
  int get hashCode => Object.hashAll(signature);
}
