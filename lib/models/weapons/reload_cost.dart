//lib/models/weapons/reload_cost.dart

import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/talents/talent_level.dart';

/// What it costs to reload a weapon, with the talent that lowers it.
class ReloadCost {
  final ActionCost cost;

  /// The cost without talents.
  final ActionCost baseCost;

  /// The talent that lowers the cost, with the rank the character has in it.
  /// Both are null when nothing lowers it.
  final String? talentId;
  final TalentLevel? talentLevel;

  const ReloadCost({
    required this.cost,
    required this.baseCost,
    this.talentId,
    this.talentLevel,
  });
}
