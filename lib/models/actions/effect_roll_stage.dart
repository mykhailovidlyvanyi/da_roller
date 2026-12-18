//lib/models/actions/effect_roll_stage.dart

// What became of the last attack or cast of the turn, for the button that
// rolls its damage or healing. Without one the button waits for it.
enum EffectRollStage {
  // The casting roll failed. The app cannot tell whether an attack hit.
  failed,

  // The damage or healing can be rolled.
  ready,

  // It is already rolled.
  done,
}
