//test/controllers/user_preferences_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/models/user/user_preferences.dart';
import 'package:da_roller/repositories/user_preferences_repository.dart';

void main() {
  group('UserPreferencesController', () {
    test('follows the device language by default', () {
      final controller = UserPreferencesController();

      expect(controller.languageCode, isNull);
      expect(controller.locale, isNull);
    });

    test('loads the stored preferences', () async {
      final controller = UserPreferencesController(
        repository: InMemoryUserPreferencesRepository(
          const UserPreferences(languageCode: 'uk'),
        ),
      );

      await controller.load();

      expect(controller.languageCode, 'uk');
      expect(controller.locale?.languageCode, 'uk');
    });

    test('changes and stores the language', () async {
      final repository = InMemoryUserPreferencesRepository();
      final controller = UserPreferencesController(repository: repository);
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.setLanguage('uk');

      expect(controller.languageCode, 'uk');
      expect((await repository.load()).languageCode, 'uk');
      expect(notifications, 1);

      await controller.setLanguage('uk');
      expect(notifications, 1);
    });

    test('goes back to the device language', () async {
      final repository = InMemoryUserPreferencesRepository();
      final controller = UserPreferencesController(repository: repository);

      await controller.setLanguage('uk');
      await controller.setLanguage(null);

      expect(controller.languageCode, isNull);
      expect((await repository.load()).languageCode, isNull);
    });

    test('ignores an unsupported language', () async {
      final controller = UserPreferencesController();

      await controller.setLanguage('de');

      expect(controller.languageCode, isNull);
    });
  });
}
