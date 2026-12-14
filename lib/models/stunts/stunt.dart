//lib/models/stunts/stunt.dart

// A stunt bought with stunt points after a roll with doubles.
class Stunt {
  final String id;

  // The lowest number of stunt points the stunt costs.
  final int cost;

  // True when more points can be spent on the stunt for a bigger effect,
  // shown as "1+".
  final bool isScalable;

  // The most stunt points a scalable stunt takes, shown as "1-3". Null when
  // there is no limit.
  final int? maxCost;

  const Stunt({
    required this.id,
    required this.cost,
    this.isScalable = false,
    this.maxCost,
  }) : assert(maxCost == null || (isScalable && maxCost > cost));

  String get nameId => 'stunt.$id.name';
  String get descriptionId => 'stunt.$id.description';

  String get costLabel {
    if (!isScalable) return '$cost';

    return maxCost == null ? '$cost+' : '$cost-$maxCost';
  }

  bool isAffordable(int stuntPoints) => stuntPoints >= cost;
}
