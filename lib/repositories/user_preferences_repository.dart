//lib/repositories/user_preferences_repository.dart

import 'package:da_roller/models/user/user_preferences.dart';

// Where user preferences are stored. Today they live in memory; with user
// accounts an implementation will read and write the current user's
// preferences, without changes to the rest of the app.
abstract class UserPreferencesRepository {
  Future<UserPreferences> load();

  Future<void> save(UserPreferences preferences);
}

// Keeps preferences until the app is closed.
class InMemoryUserPreferencesRepository implements UserPreferencesRepository {
  UserPreferences _preferences;

  InMemoryUserPreferencesRepository([
    this._preferences = const UserPreferences(),
  ]);

  @override
  Future<UserPreferences> load() async => _preferences;

  @override
  Future<void> save(UserPreferences preferences) async {
    _preferences = preferences;
  }
}
