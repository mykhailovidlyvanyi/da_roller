//lib/models/user/user_preferences.dart

// Settings chosen by the user. Kept as plain values so they can be stored
// with a user account later.
class UserPreferences {
  // Language code such as 'en' or 'uk'; null follows the device language.
  final String? languageCode;

  const UserPreferences({this.languageCode});

  UserPreferences copyWith({String? languageCode, bool clearLanguage = false}) {
    return UserPreferences(
      languageCode: clearLanguage ? null : languageCode ?? this.languageCode,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UserPreferences && other.languageCode == languageCode;
  }

  @override
  int get hashCode => languageCode.hashCode;
}
