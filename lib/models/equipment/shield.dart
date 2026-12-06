//lib/models/equipment/shield.dart

import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Shield {
  final String id;

  /// Id of the catalog entry this item came from, or null for items the
  /// player created or renamed. Used to show the translated name.
  final String? catalogId;
  final String name;
  final int defenseBonus;
  final int cost;
  final String details;

  Shield({
    String? id,
    this.catalogId,
    required this.name,
    required this.defenseBonus,
    required this.cost,
    this.details = '',
  }) : id = id ?? _uuid.v4();
}
