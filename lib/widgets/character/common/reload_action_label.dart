//lib/widgets/character/common/reload_action_label.dart

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/weapons/reload_action.dart';

String reloadActionLabel(ReloadAction action, AppLocalizations l10n) {
  switch (action) {
    case ReloadAction.majorAction:
      return l10n.majorAction;
    case ReloadAction.minorAction:
      return l10n.minorAction;
    case ReloadAction.none:
      return l10n.notApplicable;
  }
}
