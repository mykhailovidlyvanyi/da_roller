//lib/models/actions/effect_roll_stage.dart

// What became of the last attack or cast of the turn, for the button that
// rolls its damage or healing. Without one the button waits for it.
enum EffectRollStage {
  // Another device has not told yet whether the attack hit.
  awaited,

  // The casting roll failed. The app cannot tell whether an attack hit.
  failed,

  // The damage or healing can be rolled.
  ready,

  // It is already rolled.
  done,
}

// How the test of the target of a cast stands, for the button that rolls the
// damage of the spell: the damage waits for it, and a target who passed it may
// take less or none.
enum TargetTestStage {
  // The target has not made the test yet.
  awaited,

  // The target passed it.
  passed,

  // The target failed it.
  failed,
}
