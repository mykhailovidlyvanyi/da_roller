//lib/models/stunts/stunt.dart

// A stunt bought with stunt points after a roll with doubles.
class Stunt {
  final String id;

  // The lowest number of stunt points the stunt costs.
  final int cost;

  // True when more points can be spent on the stunt for a bigger effect,
  // shown as "1+".
  final bool isScalable;

  const Stunt({required this.id, required this.cost, this.isScalable = false});

  String get nameId => 'stunt.$id.name';
  String get descriptionId => 'stunt.$id.description';

  bool isAffordable(int stuntPoints) => stuntPoints >= cost;
}
