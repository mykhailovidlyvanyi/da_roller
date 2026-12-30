//lib/models/battle_map/spell_effect.dart

import 'package:da_roller/models/battle_map/lasting_spell.dart';

export 'package:da_roller/models/battle_map/lasting_spell.dart';

// Which part of its spell an effect is. Each has rules of its own, see
// SpellEffect.ruleId.
enum SpellEffectPart {
  // What the cast puts on its target.
  main,

  // What a death under the spell has passed on to those around.
  spread,

  // What keeps the spirit the spell has raised, on the token of that spirit.
  spirit,
}

// A test that decides whether an effect works on its target at all. It lives within one
// turn, whoever has it.
enum SpellEffectTest {
  none,
  awaited,

  // It has failed, but the target may still make it again.
  rerollable,
}

// A spell that lasts on a token of the battle map: a hero or a copy of an NPC. What it
// does to the target is in the catalog, see spellEffectRules.
class SpellEffect extends LastingSpell {
  // [spellId] of a magical effect that comes from no spell.
  static const magicalEffectId = 'magical_effect';

  // What the game master has called such an effect. Null for a spell.
  final String? name;

  // The token it is on.
  final String targetId;

  // Whether the target passed the test against the spell. False without one.
  final bool isResisted;

  final SpellEffectPart part;

  // The Willpower of the caster at the cast.
  final int willpower;

  // Until it is over the effect does nothing.
  final SpellEffectTest test;

  // Whether the Health of the target has fallen so low that the caster rolls for the
  // spell, see SpellWardRule.
  final bool isFired;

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
    required super.castId,
    required super.spellId,
    super.step = 0,
    required super.casterId,
    required this.targetId,
    super.magic = 0,
    super.spellpower = 0,
    this.willpower = 0,
    this.part = SpellEffectPart.main,
    this.test = SpellEffectTest.none,
    this.isFired = false,
    this.isResisted = false,
    required super.span,
    super.rounds,
    super.endRound,
    super.hasUpkeep = false,
    this.endsOnDamage = false,
    this.putAt = 0,
    this.triedAt = 0,
    this.rolledAt = 0,
    this.rerollAt = 0,
    this.failures = 0,
    this.name,
  });

  // An effect the game master has put on the token by hand. It changes nothing by
  // itself, and [resistance] is what a test has to reach to take it off.
  const SpellEffect.magical({
    required super.castId,
    required String this.name,
    required this.targetId,
    required int resistance,
  }) : isResisted = false,
       part = SpellEffectPart.main,
       willpower = 0,
       test = SpellEffectTest.none,
       isFired = false,
       endsOnDamage = false,
       putAt = 0,
       triedAt = 0,
       rolledAt = 0,
       rerollAt = 0,
       failures = 0,
       super(
         spellId: magicalEffectId,
         step: 0,
         casterId: targetId,
         magic: 0,
         spellpower: resistance,
         span: SpellEffectSpan.untilRemoved,
         rounds: null,
         endRound: null,
         hasUpkeep: false,
       );

  String get id => '$castId $targetId';

  // Its key in spellEffectRules.
  String get ruleId =>
      part == SpellEffectPart.main ? spellId : '$spellId.${part.name}';

  // Whether it is the same spell on the same target as [other], whoever has cast
  // them. A token has only one of these. Of the effects with a [name] it may have
  // many.
  bool isSameOnTarget(SpellEffect other) =>
      other.spellId == spellId &&
      other.targetId == targetId &&
      (name == null || other.castId == castId);

  SpellEffect copyWith({
    String? castId,
    String? targetId,
    int? spellpower,
    SpellEffectPart? part,
    SpellEffectTest? test,
    bool? isFired,
    SpellEffectSpan? span,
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
    castId: castId ?? this.castId,
    spellId: spellId,
    step: step,
    casterId: casterId,
    targetId: targetId ?? this.targetId,
    magic: magic,
    spellpower: spellpower ?? this.spellpower,
    willpower: willpower,
    part: part ?? this.part,
    test: test ?? this.test,
    isFired: isFired ?? this.isFired,
    isResisted: isResisted ?? this.isResisted,
    span: span ?? this.span,
    rounds: rounds ?? this.rounds,
    endRound: endRound == null ? this.endRound : endRound(),
    hasUpkeep: hasUpkeep ?? this.hasUpkeep,
    endsOnDamage: endsOnDamage,
    putAt: putAt ?? this.putAt,
    triedAt: triedAt ?? this.triedAt,
    rolledAt: rolledAt ?? this.rolledAt,
    rerollAt: rerollAt ?? this.rerollAt,
    failures: failures ?? this.failures,
    name: name,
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
    willpower,
    part.name,
    test.name,
    isFired,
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
    ?name,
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
      other.willpower == willpower &&
      other.part == part &&
      other.test == test &&
      other.isFired == isFired &&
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
      other.failures == failures &&
      other.name == name;

  @override
  int get hashCode => Object.hashAll(signature);
}
