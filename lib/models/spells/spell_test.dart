//lib/models/spells/spell_test.dart

import 'package:da_roller/models/spells/spell.dart';

// When the target of a spell makes its test.
enum SpellTestTiming {
  // Right after a successful cast: the only one the app asks the target for.
  onCast,

  // At the start of each turn of the target, such as against Walking Bomb.
  startOfTargetTurn,

  // When something sets the spell off, such as an enemy coming up to a glyph.
  onTrigger,

  // At the end of the turn of the caster, such as the waves of Repulsion
  // Field.
  endOfCasterTurn,

  // When the target enters the area of the spell or starts its turn there.
  inArea,

  // As a free action of the target, to end the spell.
  toCancel,
}

// What the test of the target is made against.
sealed class SpellTestDifficulty {
  const SpellTestDifficulty();
}

// The target alone rolls, against the spellpower of the caster.
class AgainstSpellpower extends SpellTestDifficulty {
  const AgainstSpellpower();
}

// Both roll, and the higher result wins: the target one of its focuses, the
// caster one of [casterFocusIds].
class OpposedSpellTest extends SpellTestDifficulty {
  final List<String> casterFocusIds;

  const OpposedSpellTest(this.casterFocusIds);
}

// What a target who passes the test gets in place of the damage of the spell.
sealed class ResistedEffect {
  const ResistedEffect();
}

// The damage stays: the test is against another effect, such as a fall.
class SameDamage extends ResistedEffect {
  const SameDamage();
}

// No damage at all.
class NoDamage extends ResistedEffect {
  const NoDamage();
}

// Less damage, rolled as [roll] at any power step of the spell.
class ReducedDamage extends ResistedEffect {
  final SpellRoll roll;

  const ReducedDamage(this.roll);
}

// The same damage with one die less. A target in a shared roll, such as the
// secondary targets of Chain Lightning, leaves out its last die.
class OneDieLess extends ResistedEffect {
  const OneDieLess();
}

// The test a target of the spell makes. The rest of what passing or failing
// it does, such as a fall or a paralysis, is in the description of the spell
// and left to the GM.
class SpellTest {
  // Focus ids the target can test. Several ids mean the target picks one of
  // them, as in Perception (Hearing, Seeing or Smelling).
  final List<String> focusIds;

  final SpellTestTiming timing;
  final SpellTestDifficulty difficulty;

  // Added to the spellpower for this test, such as -2 for the victims of the
  // blast of Virulent Walking Bomb.
  final int spellpowerModifier;

  final ResistedEffect onSuccess;

  // Whether the target makes the test again on each turn while the spell
  // lasts.
  final bool repeats;

  // The allies of the caster make no test, as in Entropic Cloud, which helps
  // them.
  final bool sparesAllies;

  const SpellTest({
    required this.focusIds,
    this.timing = SpellTestTiming.onCast,
    this.difficulty = const AgainstSpellpower(),
    this.spellpowerModifier = 0,
    this.onSuccess = const SameDamage(),
    this.repeats = false,
    this.sparesAllies = false,
  });

  // Whether the app asks the target for the test once the spell is cast.
  bool get isAskedOnCast => timing == SpellTestTiming.onCast;

  bool get isOpposed => difficulty is OpposedSpellTest;
}
