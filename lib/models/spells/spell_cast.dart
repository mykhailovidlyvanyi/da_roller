//lib/models/spells/spell_cast.dart

import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell.dart';

// A spell that was cast with success. [id] is DiceRollResult.id of the roll,
// [target] and [secondaries] those picked for it, and [testIds] the tests they were
// asked for, by the ids of their tokens. [mainTargetId] is the token of the one
// among [secondaries] the area of the spell is around, null for any other cast, and
// [place] the middle of the area the caster picked on the battle map.
typedef SpellCast = ({
  String id,
  Spell spell,
  int step,
  RollTarget? target,
  List<RollTarget> secondaries,
  String? mainTargetId,
  HexCell? place,
  Map<String, String> testIds,
});
