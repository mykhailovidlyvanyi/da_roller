//test/widgets/settings/language_menu_button_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/widgets/settings/language_menu_button.dart';

void main() {
  Future<UserPreferencesController> pumpMenu(WidgetTester tester) async {
    final controller = UserPreferencesController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      UserPreferencesScope(
        controller: controller,
        child: const MaterialApp(
          home: Scaffold(body: Center(child: LanguageMenuButton())),
        ),
      ),
    );

    return controller;
  }

  group('LanguageMenuButton', () {
    testWidgets('lists the device language and supported languages', (
      tester,
    ) async {
      await pumpMenu(tester);

      await tester.tap(find.byTooltip('Language'));
      await tester.pumpAndSettle();

      expect(find.text('System'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Українська'), findsOneWidget);
    });

    testWidgets('changes the language', (tester) async {
      final controller = await pumpMenu(tester);

      await tester.tap(find.byTooltip('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Українська'));
      await tester.pumpAndSettle();

      expect(controller.languageCode, 'uk');

      await tester.tap(find.byTooltip('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('System'));
      await tester.pumpAndSettle();

      expect(controller.languageCode, isNull);
    });
  });
}
