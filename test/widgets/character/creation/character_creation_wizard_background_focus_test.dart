//test/widgets/character/creation/character_creation_wizard_background_focus_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';

void main() {
  Widget createTestWidget({
    required Character character,
    ValueChanged<Character>? onCharacterChanged,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: CharacterCreationWizard(
          character: character,
          onCompleted: (_) {},
          onCharacterChanged: onCharacterChanged ?? (_) {},
        ),
      ),
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> selectRaceAndGender(
    WidgetTester tester, {
    required String race,
    required String gender,
  }) async {
    await tapVisible(tester, find.text(race));
    await tapVisible(tester, find.text('NEXT'));

    await tapVisible(tester, find.text(gender));
    await tapVisible(tester, find.text('NEXT'));
  }

  List<(String, CharacterFocusAssignment)> getBackgroundFocuses(
    Character character,
  ) {
    return [
      for (final attribute in character.attributes)
        for (final focus in attribute.focuses)
          if (focus.source.type == CharacterFocusSourceType.background)
            (attribute.name, focus),
    ];
  }

  group('CharacterCreationWizard - Background Focus', () {
    testWidgets('assigns selected Background Focus to its attribute', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: Character(creationStep: CharacterCreationStep.race),
          onCharacterChanged: (value) => updatedCharacter = value,
        ),
      );

      await selectRaceAndGender(tester, race: 'Dwarf', gender: 'Male');

      await tapVisible(tester, find.text('Surface Dwarf'));
      await tapVisible(tester, find.text('Constitution (Stamina)'));

      final assignedFocuses = getBackgroundFocuses(updatedCharacter!);

      expect(assignedFocuses, hasLength(1));
      expect(assignedFocuses.first.$1, 'CONSTITUTION');
      expect(assignedFocuses.first.$2.focusId, 'constitution_stamina');
      expect(
        assignedFocuses.first.$2.source.type,
        CharacterFocusSourceType.background,
      );
    });

    testWidgets('replaces previously selected Background Focus', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: Character(creationStep: CharacterCreationStep.race),
          onCharacterChanged: (value) => updatedCharacter = value,
        ),
      );

      await selectRaceAndGender(tester, race: 'Dwarf', gender: 'Male');

      await tapVisible(tester, find.text('Surface Dwarf'));
      await tapVisible(tester, find.text('Constitution (Stamina)'));
      await tapVisible(tester, find.text('Communication (Bargaining)'));

      final assignedFocuses = getBackgroundFocuses(updatedCharacter!);

      expect(assignedFocuses, hasLength(1));
      expect(assignedFocuses.first.$1, 'COMMUNICATION');
      expect(assignedFocuses.first.$2.focusId, 'communication_bargaining');
    });

    testWidgets('removes Background Focus when Background changes', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: Character(creationStep: CharacterCreationStep.race),
          onCharacterChanged: (value) => updatedCharacter = value,
        ),
      );

      await selectRaceAndGender(tester, race: 'Dwarf', gender: 'Male');

      await tapVisible(tester, find.text('Surface Dwarf'));
      await tapVisible(tester, find.text('Constitution (Stamina)'));

      expect(getBackgroundFocuses(updatedCharacter!), hasLength(1));

      await tapVisible(tester, find.text('High-Born Dwarf'));

      expect(getBackgroundFocuses(updatedCharacter!), isEmpty);
    });

    testWidgets('removes Background Focus when Race makes Background '
        'unavailable', (tester) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: Character(creationStep: CharacterCreationStep.race),
          onCharacterChanged: (value) => updatedCharacter = value,
        ),
      );

      await selectRaceAndGender(tester, race: 'Dwarf', gender: 'Male');

      await tapVisible(tester, find.text('Surface Dwarf'));
      await tapVisible(tester, find.text('Constitution (Stamina)'));

      expect(getBackgroundFocuses(updatedCharacter!), hasLength(1));

      await tapVisible(tester, find.text('BACK'));
      await tapVisible(tester, find.text('BACK'));
      await tapVisible(tester, find.text('Human'));

      expect(getBackgroundFocuses(updatedCharacter!), isEmpty);
    });

    testWidgets('removes Background Focus when Gender makes Background '
        'unavailable', (tester) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: Character(creationStep: CharacterCreationStep.race),
          onCharacterChanged: (value) => updatedCharacter = value,
        ),
      );

      await selectRaceAndGender(tester, race: 'Qunari', gender: 'Male');

      await tapVisible(tester, find.text('Beresaad Qunari'));

      await tapVisible(tester, find.text('Cunning (Qun)'));

      expect(getBackgroundFocuses(updatedCharacter!), hasLength(1));

      await tapVisible(tester, find.text('BACK'));
      await tapVisible(tester, find.text('Female'));

      expect(getBackgroundFocuses(updatedCharacter!), isEmpty);
    });

    testWidgets('does not duplicate Focus already granted by another source', (
      tester,
    ) async {
      Character? updatedCharacter;

      final baseCharacter = Character(creationStep: CharacterCreationStep.race);

      final attributes = baseCharacter.attributes.map((attribute) {
        if (attribute.name != 'CONSTITUTION') {
          return attribute;
        }

        return attribute.copyWith(
          focuses: [
            const CharacterFocusAssignment(
              focusId: 'constitution_stamina',
              source: CharacterFocusSource(
                type: CharacterFocusSourceType.characterClass,
                id: 'warrior_level_2',
              ),
            ),
          ],
        );
      }).toList();

      final character = Character(
        creationStep: CharacterCreationStep.race,
        attributes: attributes,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onCharacterChanged: (value) => updatedCharacter = value,
        ),
      );

      await selectRaceAndGender(tester, race: 'Dwarf', gender: 'Male');

      await tapVisible(tester, find.text('Surface Dwarf'));
      await tapVisible(tester, find.text('Constitution (Stamina)'));

      final constitution = updatedCharacter!.attributes.firstWhere(
        (attribute) => attribute.name == 'CONSTITUTION',
      );

      expect(constitution.focuses, hasLength(1));
      expect(constitution.focuses.first.focusId, 'constitution_stamina');
      expect(
        constitution.focuses.first.source.type,
        CharacterFocusSourceType.characterClass,
      );
      expect(constitution.focuses.first.source.id, 'warrior_level_2');
    });
  });
}
