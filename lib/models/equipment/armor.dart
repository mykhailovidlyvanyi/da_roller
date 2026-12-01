//lib/models/equipment/armor.dart

import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Armor {
  final String id;
  final String name;
  final int armorRating;
  final int armorPenalty;
  final int cost;
  final String details;

  Armor({
    String? id,
    required this.name,
    required this.armorRating,
    required this.armorPenalty,
    required this.cost,
    this.details = '',
  }) : id = id ?? _uuid.v4();
}
