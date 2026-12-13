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
    // Room for the whole character list, up to its create and import row.
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const DiceRollerApp());

    expect(find.text('MY CHARACTERS'), findsOneWidget);
    expect(find.text('CREATE NEW CHARACTER'), findsOneWidget);
    expect(find.text('IMPORT CHARACTER'), findsOneWidget);
    expect(find.byTooltip('Language'), findsOneWidget);
  });

  testWidgets('uses the chosen language for the app', (tester) async {
    // Room for the whole character list, up to its create and import row.
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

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

  testWidgets('continues a saved draft on the step where it was saved', (
    tester,
  ) async {
    // Room for the app bar, the step and the dice panel.
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const DiceRollerApp());

    await tester.tap(find.text('all4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elf'));
    await tester.pump();
    await tester.tap(find.text('SAVE AS DRAFT'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('MY CHARACTERS'), findsOneWidget);

    await tester.tap(find.text('all4'));
    await tester.pumpAndSettle();

    expect(tester.widget<RaceStep>(find.byType(RaceStep)).selectedRace, 'elf');
  });

  testWidgets('drops the changes when the draft is not saved on leaving', (
    tester,
  ) async {
    // Room for the app bar, the step and the dice panel.
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const DiceRollerApp());

    await tester.tap(find.text('all4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elf'));
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text("DON'T SAVE"));
    await tester.pumpAndSettle();

    await tester.tap(find.text('all4'));
    await tester.pumpAndSettle();

    expect(tester.widget<RaceStep>(find.byType(RaceStep)).selectedRace, '');
  });
}
