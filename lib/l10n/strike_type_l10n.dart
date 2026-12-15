//lib/l10n/strike_type_l10n.dart

import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/weapons/strike_type.dart';

extension StrikeTypeL10n on AppLocalizations {
  String strikeTypeName(StrikeType type) => switch (type) {
    StrikeType.piercing => strikeTypePiercing,
    StrikeType.slashing => strikeTypeSlashing,
  };
}
