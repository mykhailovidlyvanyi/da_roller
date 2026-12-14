//lib/widgets/character/common/armor_type_name.dart

import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/equipment/armor_type.dart';

/// Translated name of an armour type: Leather, Mail or Plate.
String armorTypeName(AppLocalizations l10n, ArmorType type) {
  return switch (type) {
    ArmorType.leather => l10n.leatherArmor,
    ArmorType.mail => l10n.mailArmor,
    ArmorType.plate => l10n.plateArmor,
  };
}
