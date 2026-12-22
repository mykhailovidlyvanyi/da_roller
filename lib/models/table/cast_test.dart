//lib/models/table/cast_test.dart

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// The test the [target] of a cast was asked for, and how it stands.
typedef CastTest = ({
  RollTarget target,
  TargetTestStage stage,
  int? castDragonDie,
});

// The damage one of the targets of a roll takes from it.
typedef TargetHit = ({RollTarget target, int damage});
