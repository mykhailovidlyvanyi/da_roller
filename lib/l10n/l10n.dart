//lib/l10n/l10n.dart

import 'package:flutter/widgets.dart';

import 'package:da_roller/l10n/app_localizations.dart';

export 'package:da_roller/l10n/app_localizations.dart';

extension AppLocalizationsContext on BuildContext {
  /// Interface texts in the app language. Falls back to English when the
  /// widget tree has no AppLocalizations (for example in widget tests).
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}
