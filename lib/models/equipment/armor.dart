//lib/models/equipment/armor.dart

import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Armor {
  final String id;

  /// Id of the catalog entry this item came from, or null for items the
  /// player created or renamed. Used to show the translated name.
  final String? catalogId;
  final String name;
  final int armorRating;
  final int armorPenalty;

  /// Armour strain: extra Mana a character pays for each spell cast while
  /// wearing this armour. Never below 0.
  final int strain;
  final int cost;
  final String details;

  /// Whether this is plate armour: a character wearing it hits with a
  /// Gauntlet instead of a Fist.
  final bool isPlate;

  Armor({
    String? id,
    this.catalogId,
    required this.name,
    required this.armorRating,
    required this.armorPenalty,
    int strain = 0,
    required this.cost,
    this.details = '',
    this.isPlate = false,
  }) : id = id ?? _uuid.v4(),
       strain = strain < 0 ? 0 : strain;
}
