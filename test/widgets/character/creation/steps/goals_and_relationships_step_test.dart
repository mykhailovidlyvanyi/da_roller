//test/widgets/character/creation/steps/goals_and_relationships_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/widgets/character/creation/steps/goals_and_relationships_step.dart';

Widget buildSubject({
  required CharacterInfo info,
  required ValueChanged<CharacterInfo> onChanged,
}) {
  return MaterialApp(
    home: Scaffold(
      body: GoalsAndRelationshipsStep(info: info, onChanged: onChanged),
    ),
  );
}

void main() {
  group('GoalsAndRelationshipsStep', () {
    testWidgets('renders both fields', (tester) async {
      await tester.pumpWidget(
        buildSubject(info: const CharacterInfo(), onChanged: (_) {}),
      );

      expect(find.byKey(const ValueKey('character-goals')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('character-relationships')),
        findsOneWidget,
      );
      expect(find.text('Goals'), findsOneWidget);
      expect(find.text('Relationships'), findsOneWidget);
    });

    testWidgets('displays initial values', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            goals: 'Become a Grey Warden',
            relationships: 'Trusts the party leader',
          ),
          onChanged: (_) {},
        ),
      );

      final goalsField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('character-goals')),
      );
      final relationshipsField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('character-relationships')),
      );

      expect(goalsField.initialValue, 'Become a Grey Warden');
      expect(relationshipsField.initialValue, 'Trusts the party leader');
    });

    testWidgets('updates goals and preserves other information', (
      tester,
    ) async {
      CharacterInfo? updatedInfo;

      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(
            name: 'Aveline',
            race: 'Human',
            relationships: 'Trusts the party leader',
          ),
          onChanged: (info) {
            updatedInfo = info;
          },
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('character-goals')),
        'Become a Grey Warden\nProtect Ferelden',
      );

      expect(updatedInfo, isNotNull);
      expect(updatedInfo!.goals, 'Become a Grey Warden\nProtect Ferelden');
      expect(updatedInfo!.name, 'Aveline');
      expect(updatedInfo!.race, 'Human');
      expect(updatedInfo!.relationships, 'Trusts the party leader');
    });

    testWidgets('updates relationships and preserves other information', (
      tester,
    ) async {
      CharacterInfo? updatedInfo;

      await tester.pumpWidget(
        buildSubject(
          info: const CharacterInfo(name: 'Aveline', goals: 'Protect Ferelden'),
          onChanged: (info) {
            updatedInfo = info;
          },
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('character-relationships')),
        'Loyal to the party\nOwes a favour to the captain',
      );

      expect(updatedInfo, isNotNull);
      expect(
        updatedInfo!.relationships,
        'Loyal to the party\nOwes a favour to the captain',
      );
      expect(updatedInfo!.name, 'Aveline');
      expect(updatedInfo!.goals, 'Protect Ferelden');
    });

    testWidgets('allows both fields to remain empty', (tester) async {
      await tester.pumpWidget(
        buildSubject(info: const CharacterInfo(), onChanged: (_) {}),
      );

      final goalsField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('character-goals')),
      );

      final relationshipsField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('character-relationships')),
      );

      expect(goalsField.initialValue, '');
      expect(relationshipsField.initialValue, '');
      expect(goalsField.validator, isNull);
      expect(relationshipsField.validator, isNull);
    });
  });
}
