//lib/models/character/miscellaneous_item.dart

import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class MiscellaneousItem {
  final String id;

  /// Id of the catalog entry this item came from, or null for items the
  /// player created or renamed. Used to show the translated name.
  final String? catalogId;
  final String name;
  final int quantity;
  final int? cost;
  final String details;

  MiscellaneousItem({
    String? id,
    this.catalogId,
    required this.name,
    this.quantity = 1,
    this.cost,
    this.details = '',
  }) : id = id ?? _uuid.v4();
}
