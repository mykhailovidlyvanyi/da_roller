//lib/models/ammunition/ammunition_stack.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/ammunition/ammunition.dart';

const _uuid = Uuid();

class AmmunitionStack {
  final String id;
  final Ammunition ammunition;
  final int quantity;
  final int purchasedQuantity;

  AmmunitionStack({
    String? id,
    required this.ammunition,
    required this.quantity,
    this.purchasedQuantity = 0,
  }) : id = id ?? _uuid.v4();
}
