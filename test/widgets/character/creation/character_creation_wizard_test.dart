//test/widgets/character/creation/character_creation_wizard_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_money.dart';

import 'package:da_roller/models/character/character_focus_source.dart';

import 'package:da_roller/models/character/character_language_source.dart';

import 'package:da_roller/widgets/character/attributes/attribute_card.dart';

import 'package:da_roller/widgets/character/creation/character_creation_stepper.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';

import '../../../helpers/weapon_proficiencies.dart';

void main() {
  Widget createTestWidget({
    required Character character,
    ValueChanged<Character>? onCompleted,
    ValueChanged<Character>? onCharacterChanged,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: CharacterCreationWizard(
          character: character,
          onCompleted: onCompleted ?? (_) {},
          onCharacterChanged: onCharacterChanged ?? (_) {},
        ),
      ),
    );
  }

  group('CharacterCreationWizard - continued draft', () {
    testWidgets('marks the steps before the current one as completed', (
      tester,
    ) async {
      final character = Character(
        creationStep: CharacterCreationStep.background,
      );

      await tester.pumpWidget(createTestWidget(character: character));

      final stepper = tester.widget<CharacterCreationStepper>(
        find.byType(CharacterCreationStepper),
      );

      expect(stepper.isStepCompleted(CharacterCreationStep.attributes), isTrue);
      expect(stepper.isStepCompleted(CharacterCreationStep.race), isTrue);
      expect(stepper.isStepCompleted(CharacterCreationStep.gender), isTrue);
      expect(
        stepper.isStepCompleted(CharacterCreationStep.background),
        isFalse,
      );
    });
  });

  group('CharacterCreationWizard - Race step', () {
    testWidgets('displays race step when character creation step is race', (
      tester,
    ) async {
      final character = Character(creationStep: CharacterCreationStep.race);

      await tester.pumpWidget(createTestWidget(character: character));

      expect(find.text('Race'), findsOneWidget);
      expect(find.text('Dwarf'), findsOneWidget);
      expect(find.text('Human'), findsOneWidget);
      expect(find.text('Qunari'), findsOneWidget);
      expect(find.text('Elf'), findsOneWidget);
    });

    testWidgets('disables NEXT when race is not selected', (tester) async {
      final character = Character(creationStep: CharacterCreationStep.race);

      await tester.pumpWidget(createTestWidget(character: character));

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);
    });

    testWidgets('enables NEXT after selecting a race', (tester) async {
      final character = Character(creationStep: CharacterCreationStep.race);

      await tester.pumpWidget(createTestWidget(character: character));

      await tester.tap(find.text('Human'));
      await tester.pump();

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNotNull);
    });

    testWidgets('moves to next step after selecting a race', (tester) async {
      final character = Character(creationStep: CharacterCreationStep.race);

      await tester.pumpWidget(createTestWidget(character: character));

      await tester.tap(find.text('Elf'));
      await tester.pump();

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(find.text('Gender'), findsOneWidget);
    });

    testWidgets('preserves selected race when returning to race step', (
      tester,
    ) async {
      final character = Character(creationStep: CharacterCreationStep.race);

      await tester.pumpWidget(createTestWidget(character: character));

      await tester.tap(find.text('Qunari'));
      await tester.pump();

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      await tester.tap(find.text('BACK'));
      await tester.pump();

      expect(find.text('Race'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets(
      'clears all Background bonuses and their effects when changing Race',
      (tester) async {
        Character? updatedCharacter;

        final initialCharacter = Character(
          creationStep: CharacterCreationStep.race,
          info: const CharacterInfo(
            race: 'dwarf',
            gender: 'male',
            backgroundId: 'surface_dwarf',
            additionalBenefit: 'Some benefit',
            backgroundBonusAttribute: 'Constitution',
            backgroundBonusFocus: 'constitution_stamina',
            backgroundBonusLanguages: ['Orlesian', 'Tevene'],
          ),
          attributes: [
            CharacterAttribute(
              name: 'STRENGTH',
              baseValue: 2,
              bonuses: const {'background_roll_1': 1, 'manual': 2},
              focuses: const [
                CharacterFocusAssignment(
                  focusId: 'strength_axes',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.background,
                    id: 'background_roll_2',
                  ),
                ),
                CharacterFocusAssignment(
                  focusId: 'strength_might',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.custom,
                    id: 'manual',
                  ),
                ),
              ],
            ),
            CharacterAttribute(
              name: 'CONSTITUTION',
              baseValue: 3,
              bonuses: const {'background': 1},
              focuses: const [
                CharacterFocusAssignment(
                  focusId: 'constitution_stamina',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.background,
                    id: 'surface_dwarf',
                  ),
                ),
              ],
            ),
          ],
          rollBackgroundBonuses: [
            CharacterRollBackgroundBonus.attribute(
              attribute: 'STRENGTH',
              bonus: 1,
              diceResults: [1, 1],
            ),
            CharacterRollBackgroundBonus.focus(
              focusId: 'strength_axes',
              diceResults: [1, 2],
            ),
          ],
        );

        await tester.pumpWidget(
          createTestWidget(
            character: initialCharacter,
            onCharacterChanged: (character) {
              updatedCharacter = character;
            },
          ),
        );

        expect(find.text('Race'), findsOneWidget);

        await tester.tap(find.text('Elf'));
        await tester.pump();

        expect(updatedCharacter, isNotNull);

        final characterAfterRaceChange = updatedCharacter!;
        final strength = characterAfterRaceChange.attributes.firstWhere(
          (attribute) => attribute.name == 'STRENGTH',
        );
        final constitution = characterAfterRaceChange.attributes.firstWhere(
          (attribute) => attribute.name == 'CONSTITUTION',
        );

        // Race must be updated and the previous Background deselected.
        expect(characterAfterRaceChange.info.race, 'elf');
        expect(characterAfterRaceChange.info.backgroundId, isEmpty);
        expect(characterAfterRaceChange.info.additionalBenefit, isEmpty);
        expect(characterAfterRaceChange.info.backgroundBonusAttribute, isEmpty);
        expect(characterAfterRaceChange.info.backgroundBonusFocus, isEmpty);
        expect(characterAfterRaceChange.info.backgroundBonusLanguages, isEmpty);

        // All random Background bonus records and effects must be removed.
        expect(characterAfterRaceChange.rollBackgroundBonuses, isEmpty);
        expect(strength.bonuses.containsKey('background_roll_1'), isFalse);
        expect(
          strength.focuses.any(
            (focus) => focus.source.id.startsWith('background_roll_'),
          ),
          isFalse,
        );

        // Regular Background Attribute and Focus bonuses must be removed.
        expect(constitution.bonuses.containsKey('background'), isFalse);
        expect(
          constitution.focuses.any(
            (focus) => focus.source.id == 'surface_dwarf',
          ),
          isFalse,
        );

        // Independent bonuses and base values must remain.
        expect(strength.bonuses['manual'], 2);
        expect(strength.baseValue, 2);
        expect(
          strength.focuses.any((focus) => focus.source.id == 'manual'),
          isTrue,
        );
        expect(constitution.baseValue, 3);
      },
    );
  });

  group('CharacterCreationWizard - Background navigation', () {
    testWidgets(
      'removes Background Attribute bonus and Focus with visible animations when navigating back',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1000);
        tester.view.devicePixelRatio = 1;

        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Character? updatedCharacter;

        final character = Character(creationStep: CharacterCreationStep.race);

        await tester.pumpWidget(
          createTestWidget(
            character: character,
            onCharacterChanged: (character) {
              updatedCharacter = character;
            },
          ),
        );

        // Race: select Dwarf.
        expect(find.text('Race'), findsOneWidget);
        expect(find.text('Dwarf'), findsOneWidget);

        await tester.tap(find.text('Dwarf'));
        await tester.pump();

        expect(updatedCharacter, isNotNull);
        expect(updatedCharacter!.info.race, 'dwarf');

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        // Gender: select Male.
        expect(find.text('Gender'), findsOneWidget);
        expect(find.text('Male'), findsOneWidget);

        await tester.tap(find.text('Male'));
        await tester.pump();

        expect(updatedCharacter!.info.gender, 'male');

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        // Background: verify that Surface Dwarf is available.
        expect(find.text('Background'), findsOneWidget);
        expect(updatedCharacter!.info.race, 'dwarf');
        expect(updatedCharacter!.info.gender, 'male');
        expect(find.text('Surface Dwarf'), findsOneWidget);

        await tester.tap(find.text('Surface Dwarf'));
        await tester.pumpAndSettle();

        // Select the Stamina Focus.
        await tester.ensureVisible(find.text('Constitution (Stamina)'));
        await tester.tap(find.text('Constitution (Stamina)'));
        await tester.pumpAndSettle();

        // Verify that both benefits have been applied.
        expect(updatedCharacter, isNotNull);

        final selectedCharacter = updatedCharacter!;
        final constitution = selectedCharacter.attributes.firstWhere(
          (attribute) => attribute.name == 'CONSTITUTION',
        );

        expect(selectedCharacter.info.backgroundId, 'surface_dwarf');
        expect(
          selectedCharacter.info.backgroundBonusAttribute,
          'Constitution +1',
        );
        expect(
          selectedCharacter.info.backgroundBonusFocus,
          'constitution_stamina',
        );

        expect(constitution.bonuses['background'], 1);
        expect(constitution.value, 1);

        expect(
          constitution.focuses.any(
            (focus) =>
                focus.focusId == 'constitution_stamina' &&
                focus.source.type == CharacterFocusSourceType.background,
          ),
          isTrue,
        );

        // Find the Constitution card in the Attributes preview.
        final constitutionCard = find.byWidgetPredicate(
          (widget) =>
              widget is AttributeCard &&
              widget.attribute.name == 'CONSTITUTION',
        );

        expect(constitutionCard, findsOneWidget);

        // Both benefits must be visible before navigating back.
        expect(
          find.descendant(of: constitutionCard, matching: find.text('1')),
          findsOneWidget,
        );

        expect(
          find.descendant(of: constitutionCard, matching: find.text('Stamina')),
          findsOneWidget,
        );

        // Navigate back from Background to Gender.
        await tester.tap(find.text('BACK'));
        await tester.pump();

        expect(find.text('Gender'), findsOneWidget);
        expect(updatedCharacter, isNotNull);

        final characterAfterBack = updatedCharacter!;
        final constitutionAfterBack = characterAfterBack.attributes.firstWhere(
          (attribute) => attribute.name == 'CONSTITUTION',
        );

        // Verify that the Background data has been removed.
        expect(characterAfterBack.info.backgroundId, '');
        expect(characterAfterBack.info.backgroundBonusAttribute, '');
        expect(characterAfterBack.info.backgroundBonusFocus, '');
        expect(characterAfterBack.info.backgroundBonusLanguages, isEmpty);

        expect(
          constitutionAfterBack.bonuses.containsKey('background'),
          isFalse,
        );
        expect(constitutionAfterBack.value, 0);

        expect(
          constitutionAfterBack.focuses.any(
            (focus) => focus.source.type == CharacterFocusSourceType.background,
          ),
          isFalse,
        );

        // The removed value and Focus remain visible during their animations.
        expect(
          find.descendant(of: constitutionCard, matching: find.text('1')),
          findsOneWidget,
        );

        expect(
          find.descendant(of: constitutionCard, matching: find.text('Stamina')),
          findsOneWidget,
        );

        // Wait for the removal animations to finish.
        await tester.pump(const Duration(milliseconds: 1300));

        // The old value and Focus should now be gone from the UI.
        expect(
          find.descendant(of: constitutionCard, matching: find.text('1')),
          findsNothing,
        );

        expect(
          find.descendant(of: constitutionCard, matching: find.text('Stamina')),
          findsNothing,
        );

        expect(
          find.descendant(of: constitutionCard, matching: find.text('0')),
          findsOneWidget,
        );
      },
    );

    testWidgets('clears all regular Background bonuses when navigating back', (
      tester,
    ) async {
      Character? updatedCharacter;

      final initialCharacter = Character(
        creationStep: CharacterCreationStep.background,
        info: const CharacterInfo(
          race: 'dwarf',
          gender: 'male',
          backgroundId: 'surface_dwarf',
          additionalBenefit: 'Constitution +1',
          backgroundBonusAttribute: 'Constitution +1',
          backgroundBonusFocus: 'constitution_stamina',
          backgroundBonusLanguages: ['Orlesian', 'Tevene'],
        ),
        attributes: [
          CharacterAttribute(
            name: 'CONSTITUTION',
            bonuses: const {'background': 1, 'manual': 2},
            focuses: const [
              CharacterFocusAssignment(
                focusId: 'constitution_stamina',
                source: CharacterFocusSource(
                  type: CharacterFocusSourceType.background,
                  id: 'surface_dwarf',
                ),
              ),
              CharacterFocusAssignment(
                focusId: 'constitution_running',
                source: CharacterFocusSource(
                  type: CharacterFocusSourceType.custom,
                  id: 'manual',
                ),
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        createTestWidget(
          character: initialCharacter,
          onCharacterChanged: (character) {
            updatedCharacter = character;
          },
        ),
      );

      expect(find.text('Background'), findsOneWidget);

      await tester.tap(find.text('BACK'));
      await tester.pump();

      expect(find.text('Gender'), findsOneWidget);
      expect(updatedCharacter, isNotNull);

      final characterAfterBack = updatedCharacter!;
      final constitution = characterAfterBack.attributes.firstWhere(
        (attribute) => attribute.name == 'CONSTITUTION',
      );

      // Background information must be cleared.
      expect(characterAfterBack.info.backgroundId, '');
      expect(characterAfterBack.info.additionalBenefit, '');
      expect(characterAfterBack.info.backgroundBonusAttribute, '');
      expect(characterAfterBack.info.backgroundBonusFocus, '');
      expect(characterAfterBack.info.backgroundBonusLanguages, isEmpty);

      // The regular Background Attribute bonus must be removed.
      expect(constitution.bonuses.containsKey('background'), isFalse);

      // Bonuses from other sources must remain.
      expect(constitution.bonuses['manual'], 2);
      expect(constitution.value, 2);

      // The regular Background Focus must be removed.
      expect(
        constitution.focuses.any(
          (focus) =>
              focus.source.type == CharacterFocusSourceType.background &&
              focus.source.id == 'surface_dwarf',
        ),
        isFalse,
      );

      // Focus assignments from other sources must remain.
      expect(
        constitution.focuses.any(
          (focus) => focus.focusId == 'constitution_running',
        ),
        isTrue,
      );
    });

    testWidgets(
      'clears all random Background bonuses and their effects when navigating back',
      (tester) async {
        Character? updatedCharacter;

        final initialCharacter = Character(
          creationStep: CharacterCreationStep.background,
          info: const CharacterInfo(
            race: 'dwarf',
            gender: 'male',
            backgroundId: 'surface_dwarf',
          ),
          attributes: [
            CharacterAttribute(
              name: 'STRENGTH',
              baseValue: 2,
              bonuses: const {
                'background': 1,
                'background_roll_1': 1,
                'manual': 2,
              },
              focuses: const [
                CharacterFocusAssignment(
                  focusId: 'strength_axes',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.background,
                    id: 'background_roll_1',
                  ),
                ),
                CharacterFocusAssignment(
                  focusId: 'strength_driving',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.background,
                    id: 'background_roll_2',
                  ),
                ),
                CharacterFocusAssignment(
                  focusId: 'strength_might',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.custom,
                    id: 'manual',
                  ),
                ),
              ],
            ),
          ],
          rollBackgroundBonuses: [
            CharacterRollBackgroundBonus.attribute(
              attribute: 'STRENGTH',
              bonus: 1,
              diceResults: [1, 1],
            ),
            CharacterRollBackgroundBonus.focus(
              focusId: 'strength_driving',
              diceResults: [1, 2],
            ),
            CharacterRollBackgroundBonus.weaponProficiency(
              weaponGroup: WeaponGroup.axes,
              diceResults: [1, 3],
            ),
          ],
          weaponProficiencies: [
            // The third Background roll.
            const CharacterWeaponProficiency(
              group: WeaponGroup.axes,
              source: CharacterWeaponProficiencySource(
                type: CharacterWeaponProficiencySourceType.backgroundRoll,
                id: 'background_roll_3',
              ),
            ),
            ...proficienciesOf([WeaponGroup.bows]),
          ],
        );

        await tester.pumpWidget(
          createTestWidget(
            character: initialCharacter,
            onCharacterChanged: (character) {
              updatedCharacter = character;
            },
          ),
        );

        expect(find.text('Background'), findsOneWidget);

        await tester.tap(find.text('BACK'));
        await tester.pump();

        expect(find.text('Gender'), findsOneWidget);
        expect(updatedCharacter, isNotNull);

        final characterAfterBack = updatedCharacter!;
        final strength = characterAfterBack.attributes.firstWhere(
          (attribute) => attribute.name == 'STRENGTH',
        );

        // All random Background bonus records must be removed.
        expect(characterAfterBack.rollBackgroundBonuses, isEmpty);

        // All Background Attribute bonuses must be removed.
        expect(strength.bonuses.containsKey('background'), isFalse);
        expect(strength.bonuses.containsKey('background_roll_1'), isFalse);

        // Bonuses from independent sources must remain.
        expect(strength.bonuses['manual'], 2);
        expect(strength.baseValue, 2);
        expect(strength.value, 4);

        // All random and regular Background Focus assignments must be removed.
        expect(
          strength.focuses.any(
            (focus) =>
                focus.source.id == 'background_roll_1' ||
                focus.source.id == 'background_roll_2' ||
                focus.source.id == 'surface_dwarf',
          ),
          isFalse,
        );

        // Independent Focus assignments must remain.
        expect(
          strength.focuses.any((focus) => focus.source.id == 'manual'),
          isTrue,
        );

        // The random Weapon Proficiency must be removed.
        expect(
          characterAfterBack.weaponGroups.contains(WeaponGroup.axes),
          isFalse,
        );
      },
    );

    testWidgets(
      'requires new Background rolls after returning and selecting the Background again',
      (tester) async {
        Character? updatedCharacter;

        final initialCharacter = Character(
          creationStep: CharacterCreationStep.background,
          info: const CharacterInfo(
            race: 'dwarf',
            gender: 'male',
            backgroundId: 'surface_dwarf',
            backgroundBonusAttribute: 'Constitution',
            backgroundBonusFocus: 'constitution_stamina',
            backgroundBonusLanguages: ['Orlesian', 'Tevene'],
          ),
          attributes: [
            CharacterAttribute(
              name: 'STRENGTH',
              baseValue: 2,
              bonuses: const {'background': 1, 'background_roll_1': 1},
              focuses: const [
                CharacterFocusAssignment(
                  focusId: 'strength_axes',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.background,
                    id: 'background_roll_1',
                  ),
                ),
              ],
            ),
            CharacterAttribute(
              name: 'CONSTITUTION',
              baseValue: 3,
              bonuses: const {'background': 1},
              focuses: const [
                CharacterFocusAssignment(
                  focusId: 'constitution_stamina',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.background,
                    id: 'surface_dwarf',
                  ),
                ),
              ],
            ),
          ],
          rollBackgroundBonuses: [
            CharacterRollBackgroundBonus.attribute(
              attribute: 'STRENGTH',
              bonus: 1,
              diceResults: [1, 1],
            ),
            CharacterRollBackgroundBonus.focus(
              focusId: 'strength_axes',
              diceResults: [1, 2],
            ),
          ],
        );

        await tester.pumpWidget(
          createTestWidget(
            character: initialCharacter,
            onCharacterChanged: (character) {
              updatedCharacter = character;
            },
          ),
        );

        // Return to Gender. All previous Background data must be cleared.
        await tester.tap(find.text('BACK'));
        await tester.pump();

        expect(find.text('Gender'), findsOneWidget);
        expect(updatedCharacter, isNotNull);
        expect(updatedCharacter!.rollBackgroundBonuses, isEmpty);

        // Continue to Background again.
        await tester.tap(find.text('NEXT'));
        await tester.pump();

        expect(find.text('Background'), findsOneWidget);

        // Select the same Background again.
        await tester.tap(find.text('Surface Dwarf'));
        await tester.pump();

        expect(updatedCharacter, isNotNull);

        final characterAfterReselection = updatedCharacter!;
        final strength = characterAfterReselection.attributes.firstWhere(
          (attribute) => attribute.name == 'STRENGTH',
        );

        // Previous random bonuses must not be restored.
        expect(characterAfterReselection.rollBackgroundBonuses, isEmpty);
        expect(strength.bonuses.containsKey('background_roll_1'), isFalse);
        expect(
          strength.focuses.any(
            (focus) => focus.source.id.startsWith('background_roll_'),
          ),
          isFalse,
        );

        // Two new rolls are required before continuing.
        await tester.tap(find.text('NEXT'));
        await tester.pump();

        expect(find.text('Background'), findsOneWidget);
      },
    );
  });

  group('CharacterCreationWizard - Goals and Relationships step', () {
    Character createGoalsCharacter({
      CharacterInfo? info,
      List<CharacterRollBackgroundBonus> rollBackgroundBonuses = const [],
    }) {
      return Character(
        creationStep: CharacterCreationStep.goalsAndRelationships,
        info: info,
        money: CharacterMoney(totalCopperCoins: 1),
        startingMoneyRoll: 10,
        rollBackgroundBonuses: rollBackgroundBonuses,
      );
    }

    testWidgets('allows completing creation with empty fields', (tester) async {
      Character? completedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createGoalsCharacter(),
          onCompleted: (character) {
            completedCharacter = character;
          },
        ),
      );

      expect(find.text('Goals and Relationships'), findsOneWidget);

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNotNull);

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(completedCharacter, isNotNull);
      expect(completedCharacter!.status, CharacterStatus.completed);
      expect(completedCharacter!.creationStep, isNull);
      expect(completedCharacter!.level, 1);
      expect(completedCharacter!.info.goals, '');
      expect(completedCharacter!.info.relationships, '');
    });

    testWidgets('completes creation with populated fields', (tester) async {
      Character? completedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createGoalsCharacter(
            info: const CharacterInfo(
              goals: 'Become a Grey Warden',
              relationships: 'Trusts the party leader',
            ),
          ),
          onCompleted: (character) {
            completedCharacter = character;
          },
        ),
      );

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(completedCharacter, isNotNull);
      expect(completedCharacter!.status, CharacterStatus.completed);
      expect(completedCharacter!.info.goals, 'Become a Grey Warden');
      expect(completedCharacter!.info.relationships, 'Trusts the party leader');
    });

    testWidgets('adds Background languages when completing creation', (
      tester,
    ) async {
      Character? completedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createGoalsCharacter(
            info: const CharacterInfo(
              race: 'human',
              gender: 'male',
              backgroundId: 'apostate',
            ),
          ),
          onCompleted: (character) {
            completedCharacter = character;
          },
        ),
      );

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(completedCharacter, isNotNull);

      final language = completedCharacter!.languages.single;

      expect(language.languageId, 'trade_tongue');
      expect(language.canSpeak, isTrue);
      expect(language.canRead, isTrue);
      expect(language.sources, hasLength(1));
      expect(
        language.sources.single.type,
        CharacterLanguageSourceType.background,
      );
      expect(language.sources.single.id, 'apostate');
    });

    testWidgets('adds languages from Background roll bonuses', (tester) async {
      Character? completedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createGoalsCharacter(
            info: const CharacterInfo(
              race: 'human',
              gender: 'male',
              backgroundId: 'apostate',
            ),
            rollBackgroundBonuses: [
              CharacterRollBackgroundBonus.language(
                language: 'antivan',
                diceResults: [1, 2],
              ),
              CharacterRollBackgroundBonus.language(
                language: 'rivaini',
                diceResults: [1, 3],
              ),
            ],
          ),
          onCompleted: (character) {
            completedCharacter = character;
          },
        ),
      );

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(completedCharacter, isNotNull);

      final antivan = completedCharacter!.languages.firstWhere(
        (language) => language.languageId == 'antivan',
      );
      final rivaini = completedCharacter!.languages.firstWhere(
        (language) => language.languageId == 'rivaini',
      );

      expect(
        antivan.sources.single.type,
        CharacterLanguageSourceType.randomBackgroundBonus,
      );
      expect(antivan.sources.single.id, 'background_roll_1');

      expect(
        rivaini.sources.single.type,
        CharacterLanguageSourceType.randomBackgroundBonus,
      );
      expect(rivaini.sources.single.id, 'background_roll_2');

      expect(antivan.canSpeak, isTrue);
      expect(antivan.canRead, isTrue);
      expect(rivaini.canSpeak, isTrue);
      expect(rivaini.canRead, isTrue);
    });

    testWidgets('merges Background and roll sources for the same language', (
      tester,
    ) async {
      Character? completedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createGoalsCharacter(
            info: const CharacterInfo(
              race: 'human',
              gender: 'male',
              backgroundId: 'apostate',
            ),
            rollBackgroundBonuses: [
              CharacterRollBackgroundBonus.language(
                language: 'trade_tongue',
                diceResults: [1, 2],
              ),
              CharacterRollBackgroundBonus.language(
                language: 'antivan',
                diceResults: [1, 3],
              ),
            ],
          ),
          onCompleted: (character) {
            completedCharacter = character;
          },
        ),
      );

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(completedCharacter, isNotNull);

      final tradeTongue = completedCharacter!.languages.where(
        (language) => language.languageId == 'trade_tongue',
      );

      expect(tradeTongue, hasLength(1));

      final language = tradeTongue.single;

      expect(language.sources, hasLength(2));
      expect(
        language.sources.map((source) => source.type),
        containsAll([
          CharacterLanguageSourceType.background,
          CharacterLanguageSourceType.randomBackgroundBonus,
        ]),
      );

      expect(
        language.sources.map((source) => source.id),
        containsAll(['apostate', 'background_roll_1']),
      );

      expect(language.canSpeak, isTrue);
      expect(language.canRead, isTrue);
    });

    testWidgets('resets values when navigating back and forward', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createGoalsCharacter(),
          onCharacterChanged: (character) {
            updatedCharacter = character;
          },
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('character-goals')),
        'Protect Ferelden',
      );

      await tester.enterText(
        find.byKey(const ValueKey('character-relationships')),
        'Loyal to the party',
      );

      expect(updatedCharacter, isNotNull);
      expect(updatedCharacter!.info.goals, 'Protect Ferelden');
      expect(updatedCharacter!.info.relationships, 'Loyal to the party');

      await tester.tap(find.text('BACK'));
      await tester.pump();

      expect(find.text('Equipment'), findsOneWidget);

      // Return to Goals and Relationships.
      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(find.text('Goals and Relationships'), findsOneWidget);

      final goalsField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('character-goals')),
      );

      final relationshipsField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('character-relationships')),
      );

      expect(goalsField.initialValue, '');
      expect(relationshipsField.initialValue, '');

      expect(updatedCharacter!.info.goals, '');
      expect(updatedCharacter!.info.relationships, '');
    });
  });

  group('CharacterCreationWizard - Equipment step', () {
    testWidgets('allows continuing after spending all starting money', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: Character(
            creationStep: CharacterCreationStep.equipment,
            money: CharacterMoney(),
            startingMoneyRoll: 10,
          ),
        ),
      );

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNotNull);
      expect(find.byTooltip('Starting money already rolled'), findsOneWidget);
    });

    testWidgets('requires choosing all free class weapons', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          character: Character(
            creationStep: CharacterCreationStep.equipment,
            info: CharacterInfo(characterClassId: 'rogue'),
            weaponProficiencies: proficienciesOf([WeaponGroup.lightBlades]),
            money: CharacterMoney(),
            startingMoneyRoll: 10,
          ),
        ),
      );

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);
    });

    testWidgets('requires rolling starting money before continuing', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: Character(creationStep: CharacterCreationStep.equipment),
        ),
      );

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);
      expect(find.byTooltip('Roll starting money'), findsOneWidget);
    });

    testWidgets('going back discards the starting money roll', (tester) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: Character(
            creationStep: CharacterCreationStep.equipment,
            money: CharacterMoney(totalCopperCoins: 6000),
            startingMoneyRoll: 10,
          ),
          onCharacterChanged: (character) => updatedCharacter = character,
        ),
      );

      await tester.tap(find.text('BACK'));
      await tester.pump();

      expect(updatedCharacter, isNotNull);
      expect(updatedCharacter!.startingMoneyRoll, isNull);
      expect(updatedCharacter!.money.totalCopperCoins, 0);
    });

    testWidgets('continuing equips the best gear', (tester) async {
      Character? updatedCharacter;

      final lightMail = EquipmentCatalog.armors.firstWhere(
        (armor) => armor.catalogId == 'light_mail_armour',
      );
      final heavyMail = EquipmentCatalog.armors.firstWhere(
        (armor) => armor.catalogId == 'heavy_mail_armour',
      );

      await tester.pumpWidget(
        createTestWidget(
          character: Character(
            creationStep: CharacterCreationStep.equipment,
            money: CharacterMoney(),
            startingMoneyRoll: 10,
            inventory: CharacterInventory(armors: [lightMail, heavyMail]),
          ),
          onCharacterChanged: (character) => updatedCharacter = character,
        ),
      );

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(updatedCharacter, isNotNull);
      expect(
        updatedCharacter!.creationStep,
        CharacterCreationStep.goalsAndRelationships,
      );
      expect(updatedCharacter!.equipment.equippedArmorId, heavyMail.id);
    });
  });
}
