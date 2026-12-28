//lib/models/spells/spell_cast.dart

import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell.dart';

// A spell that was cast with success. [id] is DiceRollResult.id of the roll,
// [target] and [secondaries] those picked for it, and [testIds] the tests they were
// asked for, by the ids of their tokens.
typedef SpellCast = ({
  String id,
  Spell spell,
  int step,
  RollTarget? target,
  List<RollTarget> secondaries,
  Map<String, String> testIds,
});
