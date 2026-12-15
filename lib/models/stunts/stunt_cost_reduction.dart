//lib/models/stunts/stunt_cost_reduction.dart

import 'package:da_roller/models/talents/talent_level.dart';

// A lower cost of a stunt and the talent that gives it, with the rank the
// character has in it.
class StuntCostReduction {
  final int cost;
  final String talentId;
  final TalentLevel talentLevel;

  const StuntCostReduction({
    required this.cost,
    required this.talentId,
    required this.talentLevel,
  });
}
