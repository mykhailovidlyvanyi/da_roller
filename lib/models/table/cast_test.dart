//lib/models/table/cast_test.dart

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// The test the [target] of a cast was asked for, and how it stands.
typedef CastTest = ({
  RollTarget target,
  TargetTestStage stage,
  int? castDragonDie,
});

// How much of a roll shared by several targets one of them takes: its first
// [dice] dice with all its bonuses, and [bonus] more, below 0 for a target whose
// lesser damage leaves some of them out.
typedef DamageShare = ({int dice, int bonus});

typedef TargetHit = ({RollTarget target, DamageShare share});
