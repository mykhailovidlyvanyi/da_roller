//lib/models/equipment/shield.dart

import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Shield {
  final String id;
  final String name;
  final int defenseBonus;
  final int cost;
  final String details;

  Shield({
    String? id,
    required this.name,
    required this.defenseBonus,
    required this.cost,
    this.details = '',
  }) : id = id ?? _uuid.v4();
}
