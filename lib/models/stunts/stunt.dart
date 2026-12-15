//lib/models/stunts/stunt.dart

// A stunt bought with stunt points after a roll with doubles. Texts are
// looked up by nameId and descriptionId. A custom stunt, one only a game
// master's NPC has, carries its own texts instead.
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

  // The name and description of a custom stunt. Null for a stunt of the
  // rulebook, whose texts are translated.
  final String? customName;
  final String? customDescription;

  const Stunt({
    required this.id,
    required this.cost,
    this.isScalable = false,
    this.maxCost,
    this.customName,
    this.customDescription,
  }) : assert(maxCost == null || (isScalable && maxCost > cost));

  bool get isCustom => customName != null;

  String get nameId => 'stunt.$id.name';
  String get descriptionId => 'stunt.$id.description';

  String get costLabel {
    if (!isScalable) return '$cost';

    return maxCost == null ? '$cost+' : '$cost-$maxCost';
  }

  // [reducedCost] is the lower cost the character pays, null without one.
  bool isAffordable(int stuntPoints, {int? reducedCost}) =>
      stuntPoints >= (reducedCost ?? cost);
}
