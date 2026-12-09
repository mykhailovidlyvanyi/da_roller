//lib/models/ammunition/ammunition.dart

import 'package:da_roller/models/ammunition/ammunition_type.dart';

class Ammunition {
  /// Id of the catalog entry this item came from, or null for items the
  /// player created or renamed. Used to show the translated name.
  final String? catalogId;
  final String name;
  final String details;

  /// The kind of ammunition, or null when not specified: such ammunition
  /// fits no weapon.
  final AmmunitionType? type;

  const Ammunition({
    this.catalogId,
    required this.name,
    this.details = '',
    this.type,
  });
}
