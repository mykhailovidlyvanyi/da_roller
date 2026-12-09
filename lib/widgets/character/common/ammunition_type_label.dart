//lib/widgets/character/common/ammunition_type_label.dart

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';

String ammunitionTypeLabel(AmmunitionType type, AppLocalizations l10n) {
  switch (type) {
    case AmmunitionType.arrows:
      return l10n.ammunitionTypeArrows;
    case AmmunitionType.bolts:
      return l10n.ammunitionTypeBolts;
  }
}
