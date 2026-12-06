//test/widgets/character/creation/steps/name_and_appearance_step_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/widgets/character/creation/steps/name_and_appearance_step.dart';

Widget buildSubject({
  required CharacterInfo info,
  required ValueChanged<CharacterInfo> onChanged,
}) {
  return MaterialApp(
    home: Scaffold(
      body: NameAndAppearanceStep(info: info, onChanged: onChanged),
    ),
  );
}

void main() {
  group('NameAndAppearanceStep', () {
    testWidgets('renders all fields and selected gender', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            name: 'Aveline',
            age: '30',
            gender: 'female',
            height: '175 cm',
            weight: '65 kg',
            appearance: 'Tall with dark hair',
            race: 'human',
            backgroundId: 'fereldan_artisan',
          ),
          onChanged: (_) {},
        ),
      );

      expect(find.byKey(const ValueKey('character-name')), findsOneWidget);
      expect(find.byKey(const ValueKey('character-age')), findsOneWidget);
      expect(find.byKey(const ValueKey('character-height')), findsOneWidget);
      expect(find.byKey(const ValueKey('character-weight')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('character-appearance')),
        findsOneWidget,
      );

      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Name suggestions'), findsOneWidget);
    });

    testWidgets('shows only male names when gender is Male', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            race: 'dwarf',
            backgroundId: 'low_born_dwarf',
            gender: 'male',
          ),
          onChanged: (_) {},
        ),
      );

      expect(find.text('Male names'), findsOneWidget);
      expect(find.text('Female names'), findsNothing);
      expect(find.textContaining('Gorim'), findsOneWidget);
      expect(find.textContaining('Branka'), findsNothing);
    });

    testWidgets('shows only female names when gender is Female', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            race: 'dwarf',
            backgroundId: 'low_born_dwarf',
            gender: 'female',
          ),
          onChanged: (_) {},
        ),
      );

      expect(find.text('Female names'), findsOneWidget);
      expect(find.text('Male names'), findsNothing);
      expect(find.textContaining('Branka'), findsOneWidget);
      expect(find.textContaining('Gorim'), findsNothing);
    });

    testWidgets('shows both gender groups when gender is not selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            race: 'dwarf',
            backgroundId: 'low_born_dwarf',
          ),
          onChanged: (_) {},
        ),
      );

      expect(find.text('Female names'), findsOneWidget);
      expect(find.text('Male names'), findsOneWidget);
      expect(find.textContaining('Branka'), findsOneWidget);
      expect(find.textContaining('Gorim'), findsOneWidget);
    });

    testWidgets('shows both gender groups when gender is non-binary', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            race: 'dwarf',
            backgroundId: 'low_born_dwarf',
            gender: 'non_binary',
          ),
          onChanged: (_) {},
        ),
      );

      expect(find.text('Non-binary'), findsOneWidget);
      expect(find.text('Female names'), findsOneWidget);
      expect(find.text('Male names'), findsOneWidget);
    });

    testWidgets('displays gender as read-only information', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            gender: 'male',
            race: 'human',
            backgroundId: 'fereldan_artisan',
          ),
          onChanged: (_) {},
        ),
      );

      expect(find.text('Gender'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);
      expect(find.byType(DropdownButton<String>), findsNothing);
      expect(find.byType(RadioListTile<String>), findsNothing);
    });

    testWidgets('updates name and preserves other character information', (
      tester,
    ) async {
      CharacterInfo? updatedInfo;

      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            name: 'Old name',
            age: '30',
            gender: 'female',
            race: 'human',
            backgroundId: 'fereldan_artisan',
            goals: 'Become a Grey Warden',
          ),
          onChanged: (info) {
            updatedInfo = info;
          },
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('character-name')),
        'New name',
      );

      expect(updatedInfo, isNotNull);
      expect(updatedInfo!.name, 'New name');
      expect(updatedInfo!.age, '30');
      expect(updatedInfo!.gender, 'female');
      expect(updatedInfo!.race, 'human');
      expect(updatedInfo!.backgroundId, 'fereldan_artisan');
      expect(updatedInfo!.goals, 'Become a Grey Warden');
    });

    testWidgets('updates optional appearance information', (tester) async {
      CharacterInfo? updatedInfo;

      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            name: 'Aveline',
            gender: 'female',
            race: 'human',
            backgroundId: 'fereldan_artisan',
          ),
          onChanged: (info) {
            updatedInfo = info;
          },
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('character-appearance')),
        'Tall, with dark hair and blue eyes',
      );

      expect(updatedInfo, isNotNull);
      expect(updatedInfo!.appearance, 'Tall, with dark hair and blue eyes');
      expect(updatedInfo!.name, 'Aveline');
      expect(updatedInfo!.gender, 'female');
    });

    testWidgets('does not show suggestions for an unknown race', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            race: 'unknown',
            backgroundId: 'unknown_background',
          ),
          onChanged: (_) {},
        ),
      );

      expect(find.text('Name suggestions'), findsNothing);
    });
  });
}
