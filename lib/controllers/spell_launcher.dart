//lib/controllers/spell_launcher.dart

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/cast_plan.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_cast.dart';

// See CharacterController.onRequestTest.
typedef RequestSpellTest = String? Function(
  Spell spell,
  RollTarget target,
  int spellpower,
  int? castDragonDie, {
  bool isSecondary,
});

// Sets a successful cast going, the same whether nobody could stop it or somebody has
// let it be.
class SpellLauncher {
  SpellLauncher._();

  // Notes the cast in the [rolls] of the caster and asks its targets for their tests,
  // all but those [spared] by it, by the ids of their tokens. Returns the cast with
  // its tests.
  static SpellCast start(
    CastPlan plan,
    TurnRolls rolls, {
    Set<String> spared = const {},
    RequestSpellTest? requestTest,
  }) {
    final cast = plan.cast;
    final spell = cast.spell;
    final target = spared.contains(cast.target?.tokenId) ? null : cast.target;
    final secondaries = [
      for (final one in cast.secondaries)
        if (!spared.contains(one.tokenId)) one,
    ];
    final hadTargets = cast.target != null || cast.secondaries.isNotEmpty;
    final hasTargets = target != null || secondaries.isNotEmpty;

    rolls.casts.remove(spell.id);
    if (target == null) {
      rolls.spellTargets.remove(spell.id);
    } else {
      rolls.spellTargets[spell.id] = target;
    }
    if (secondaries.isEmpty) {
      rolls.spellSecondaries.remove(spell.id);
    } else {
      rolls.spellSecondaries[spell.id] = secondaries;
    }
    if (plan.castDragonDie case final dragonDie?) {
      rolls.castDragonDice[spell.id] = dragonDie;
    } else {
      rolls.castDragonDice.remove(spell.id);
    }
    // It works on none of them, so there is nothing to roll.
    rolls.spellStages[spell.id] = hadTargets && !hasTargets
        ? EffectRollStage.done
        : EffectRollStage.ready;

    final testIds = <String, String>{};
    if (spell.test?.isAskedOnCast ?? false) {
      void ask(RollTarget one, {required bool isSecondary}) {
        final id = requestTest?.call(
          spell,
          one,
          plan.spellpower,
          plan.castDragonDie,
          isSecondary: isSecondary,
        );
        if (id != null) testIds[one.tokenId] = id;
      }

      if (target != null) ask(target, isSecondary: false);
      for (final one in secondaries) {
        ask(one, isSecondary: true);
      }
    }
    if (testIds.isNotEmpty) {
      rolls.casts[spell.id] = (rollId: cast.id, testIds: [...testIds.values]);
    }

    return (
      id: cast.id,
      spell: spell,
      step: cast.step,
      target: cast.target,
      secondaries: cast.secondaries,
      mainTargetId: cast.mainTargetId,
      place: cast.place,
      testIds: testIds,
    );
  }
}
