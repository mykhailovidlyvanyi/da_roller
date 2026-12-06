//lib/controllers/user_preferences_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/app_languages.dart';
import 'package:da_roller/models/user/user_preferences.dart';
import 'package:da_roller/repositories/user_preferences_repository.dart';

// The one place that reads and changes user preferences. The app and the
// language menu use it; the repository decides where preferences are kept.
class UserPreferencesController extends ChangeNotifier {
  final UserPreferencesRepository _repository;

  // Defaults until load() reads the stored preferences.
  UserPreferences _preferences = const UserPreferences();

  UserPreferencesController({UserPreferencesRepository? repository})
    : _repository = repository ?? InMemoryUserPreferencesRepository();

  UserPreferences get preferences => _preferences;

  String? get languageCode => _preferences.languageCode;

  // The chosen locale, or null to follow the device language.
  Locale? get locale {
    final code = languageCode;

    return code == null ? null : Locale(code);
  }

  // Replaces the preferences with the stored ones, for example after a
  // user signs in.
  Future<void> load() async {
    _update(await _repository.load());
  }

  // Sets the app language; null follows the device language.
  // Unsupported languages are ignored.
  Future<void> setLanguage(String? languageCode) async {
    if (languageCode != null && !isAppLanguageSupported(languageCode)) {
      return;
    }

    final preferences = languageCode == null
        ? _preferences.copyWith(clearLanguage: true)
        : _preferences.copyWith(languageCode: languageCode);

    if (_update(preferences)) {
      await _repository.save(preferences);
    }
  }

  bool _update(UserPreferences preferences) {
    if (preferences == _preferences) return false;

    _preferences = preferences;
    notifyListeners();

    return true;
  }
}

// Gives widgets below it access to the preferences controller.
class UserPreferencesScope
    extends InheritedNotifier<UserPreferencesController> {
  const UserPreferencesScope({
    super.key,
    required UserPreferencesController controller,
    required super.child,
  }) : super(notifier: controller);

  static UserPreferencesController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<UserPreferencesScope>();

    assert(scope != null, 'No UserPreferencesScope above this widget.');

    return scope!.notifier!;
  }
}
