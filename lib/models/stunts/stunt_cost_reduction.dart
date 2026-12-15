//lib/models/stunts/stunt_cost_reduction.dart

import 'package:da_roller/models/stunts/stunt_source.dart';

// The lowest cost of a stunt and everything that lowers it.
class StuntCostReduction {
  final int cost;
  final List<StuntSource> sources;

  const StuntCostReduction({required this.cost, required this.sources});
}
