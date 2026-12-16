//lib/widgets/character/inventory_board/item_stat.dart

/// One of the main numbers of an item. The higher the [score], the better.
typedef ItemStat = ({String text, double score});

/// [text] of a new item and whether it is better (above 0), worse (below 0) or
/// the same as that of the item it would replace.
typedef ComparedStat = ({String text, int change});

/// [items] next to the numbers of the old item, of the same kind and in the
/// same order. Without an old one the numbers are compared with 0.
List<ComparedStat> compareStats(List<ItemStat> items, List<ItemStat>? old) => [
  for (final (index, stat) in items.indexed)
    (text: stat.text, change: stat.score.compareTo(old?[index].score ?? 0)),
];
