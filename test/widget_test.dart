//test/widget_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/main.dart';
import 'package:da_roller/models/user/user_preferences.dart';
import 'package:da_roller/repositories/user_preferences_repository.dart';
import 'package:da_roller/widgets/character/creation/steps/race_step.dart';

void main() {
  testWidgets('Character Selection screen is displayed', (tester) async {
    await tester.pumpWidget(const DiceRollerApp());

    expect(find.text('MY CHARACTERS'), findsOneWidget);
    expect(find.text('Character 1'), findsOneWidget);
    expect(find.text('CREATE NEW CHARACTER'), findsOneWidget);
    expect(find.text('OPEN DICE ROLLER'), findsOneWidget);
    expect(find.byTooltip('Language'), findsOneWidget);
  });

  testWidgets('uses the chosen language for the app', (tester) async {
    final preferences = UserPreferencesController(
      repository: InMemoryUserPreferencesRepository(
        const UserPreferences(languageCode: 'uk'),
      ),
    );
    addTearDown(preferences.dispose);

    await tester.pumpWidget(DiceRollerApp(preferences: preferences));
    await tester.pumpAndSettle();

    expect(find.text('МОЇ ПЕРСОНАЖІ'), findsOneWidget);
    expect(find.text('СТВОРИТИ ПЕРСОНАЖА'), findsOneWidget);
    expect(find.byTooltip('Мова'), findsOneWidget);

    await preferences.setLanguage('en');
    await tester.pumpAndSettle();

    expect(find.text('MY CHARACTERS'), findsOneWidget);
    expect(find.text('МОЇ ПЕРСОНАЖІ'), findsNothing);
  });

  testWidgets('shows game data in Ukrainian', (tester) async {
    final preferences = UserPreferencesController(
      repository: InMemoryUserPreferencesRepository(
        const UserPreferences(languageCode: 'uk'),
      ),
    );
    addTearDown(preferences.dispose);

    await tester.pumpWidget(DiceRollerApp(preferences: preferences));
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: RaceStep(selectedRace: '', onSelectRace: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Гном'), findsOneWidget);
    expect(find.text('Dwarf'), findsNothing);
  });
}
