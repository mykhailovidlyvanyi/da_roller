//lib/data/attribute_advance_costs.dart

// Attribute advances needed to raise an attribute to a new rating.
//
// Each level gives one advance. Advances spent on an attribute add up until
// they reach the cost of its next rating; then the rating grows by 1 and the
// cost is taken off them.
class AttributeAdvanceCost {
  final int minRating;
  final int maxRating;
  final int advances;

  const AttributeAdvanceCost({
    required this.minRating,
    required this.maxRating,
    required this.advances,
  });
}

const List<AttributeAdvanceCost> attributeAdvanceCosts = [
  AttributeAdvanceCost(minRating: -1, maxRating: 5, advances: 1),
  AttributeAdvanceCost(minRating: 6, maxRating: 8, advances: 2),
  AttributeAdvanceCost(minRating: 9, maxRating: 12, advances: 3),
];

// Advances needed to reach the rating, or null when the table has no such
// rating and the attribute cannot be raised to it.
int? advancesToReach(int rating) {
  for (final cost in attributeAdvanceCosts) {
    if (rating >= cost.minRating && rating <= cost.maxRating) {
      return cost.advances;
    }
  }

  return null;
}
