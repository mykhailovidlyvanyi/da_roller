//lib/models/equipment/armor.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/equipment/armor_type.dart';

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

  /// Leather, mail or plate.
  final ArmorType type;

  Armor({
    String? id,
    this.catalogId,
    required this.name,
    required this.armorRating,
    required this.armorPenalty,
    int strain = 0,
    required this.cost,
    this.details = '',
    this.type = ArmorType.mail,
  }) : id = id ?? _uuid.v4(),
       strain = strain < 0 ? 0 : strain;

  /// Whether this is plate armour: a character wearing it hits with a
  /// Gauntlet instead of a Fist.
  bool get isPlate => type == ArmorType.plate;

  /// Size of the armour penalty, never below 0. Players may enter the
  /// penalty as a negative number, as the rulebook prints it.
  int get penalty => armorPenalty.abs();
}
