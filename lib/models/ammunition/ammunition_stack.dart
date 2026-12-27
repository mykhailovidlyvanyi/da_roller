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

  // This edit of [before], made while the stack became [now]: the number stays as
  // it is by now, unless it was edited.
  AmmunitionStack editedOn(
    AmmunitionStack now, {
    required AmmunitionStack before,
  }) => quantity != before.quantity
      ? this
      : AmmunitionStack(
          id: id,
          ammunition: ammunition,
          quantity: now.quantity,
          purchasedQuantity: purchasedQuantity,
        );
}
