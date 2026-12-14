// test/widgets/character/creation/steps/grimoire_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';

void main() {
  late Character? changedCharacter;

  Character mage({List<String> spellIds = const []}) {
    return Character(
      creationStep: CharacterCreationStep.grimoire,
      info: const CharacterInfo(
        race: 'human',
        gender: 'male',
        characterClassId: 'mage',
      ),
      spellIds: spellIds,
    );
  }

  Future<void> pumpWizard(WidgetTester tester, Character character) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    changedCharacter = null;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CharacterCreationWizard(
            character: character,
            onCompleted: (_) {},
            onCharacterChanged: (character) => changedCharacter = character,
          ),
        ),
      ),
    );
  }

  Future<void> viewSpell(WidgetTester tester, String spellId) async {
    final option = find.byKey(ValueKey('spell_option_$spellId'));

    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pump();
  }

  Future<void> expand(WidgetTester tester, String spellId) async {
    final arrow = find.byKey(ValueKey('spell_expand_$spellId'));

    await tester.ensureVisible(arrow);
    await tester.tap(arrow);
    await tester.pump();
  }

  Future<void> tapAdd(WidgetTester tester) async {
    await tester.tap(find.text('Add to Grimoire'));
    await tester.pump();
  }

  ElevatedButton nextButton(WidgetTester tester) {
    return tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'NEXT'),
    );
  }

  group('Grimoire step', () {
    testWidgets('adds the viewed spell to the grimoire', (tester) async {
      await pumpWizard(tester, mage());

      await viewSpell(tester, 'heal');
      await tapAdd(tester);

      expect(changedCharacter?.spellIds, ['heal']);
      expect(find.byKey(const ValueKey('grimoire_spell_heal')), findsOneWidget);
    });

    testWidgets('shows the spells under a spell once it is unfolded', (
      tester,
    ) async {
      await pumpWizard(tester, mage());

      final rejuvenate = find.byKey(const ValueKey('spell_option_rejuvenate'));

      expect(rejuvenate, findsNothing);

      await expand(tester, 'heal');

      expect(rejuvenate, findsOneWidget);
      expect(
        find.byKey(const ValueKey('spell_option_mass_rejuvenation')),
        findsNothing,
      );

      await expand(tester, 'heal');

      expect(rejuvenate, findsNothing);
    });

    testWidgets('unfolds the branch of a spell added to the grimoire', (
      tester,
    ) async {
      await pumpWizard(tester, mage());

      await viewSpell(tester, 'heal');
      await tapAdd(tester);

      expect(
        find.byKey(const ValueKey('spell_option_rejuvenate')),
        findsOneWidget,
      );
      // Only the next level unfolds.
      expect(
        find.byKey(const ValueKey('spell_option_mass_rejuvenation')),
        findsNothing,
      );
    });

    testWidgets('leaves the other branches as they were', (tester) async {
      await pumpWizard(tester, mage(spellIds: ['heal']));

      await viewSpell(tester, 'shock');
      await tapAdd(tester);

      expect(
        find.byKey(const ValueKey('spell_option_lightning')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('spell_option_rejuvenate')),
        findsNothing,
      );
    });

    testWidgets('unlocks a spell in place once its prerequisite is added', (
      tester,
    ) async {
      await pumpWizard(tester, mage());
      await expand(tester, 'heal');

      final heal = find.byKey(const ValueKey('spell_option_heal'));
      final rejuvenate = find.byKey(const ValueKey('spell_option_rejuvenate'));

      // How far below Heal the spell it unlocks sits.
      double offset() =>
          tester.getTopLeft(rejuvenate).dy - tester.getTopLeft(heal).dy;

      final offsetBefore = offset();

      expect(
        find.descendant(of: rejuvenate, matching: find.text('Requires: Heal')),
        findsOneWidget,
      );

      await viewSpell(tester, 'heal');
      await tapAdd(tester);

      expect(
        find.descendant(of: rejuvenate, matching: find.text('Requires: Heal')),
        findsNothing,
      );
      expect(offset(), offsetBefore);
    });

    testWidgets('shows what a locked spell needs in place of Add', (
      tester,
    ) async {
      await pumpWizard(tester, mage());
      await expand(tester, 'heal');
      await viewSpell(tester, 'rejuvenate');

      expect(find.text('Add to Grimoire'), findsNothing);
      expect(find.text('Requires: Heal'), findsNWidgets(2));
    });

    testWidgets('removes a spell from the grimoire', (tester) async {
      await pumpWizard(tester, mage(spellIds: ['heal', 'shock']));

      final healChip = find.byKey(const ValueKey('grimoire_spell_heal'));

      await tester.tap(
        find.descendant(
          of: healChip,
          matching: find.byTooltip('Remove from Grimoire'),
        ),
      );
      await tester.pump();

      expect(changedCharacter?.spellIds, ['shock']);
      expect(healChip, findsNothing);
    });

    testWidgets('allows Next only with three spells', (tester) async {
      await pumpWizard(tester, mage(spellIds: ['heal', 'shock']));

      expect(nextButton(tester).onPressed, isNull);

      await viewSpell(tester, 'arcane_bolt');
      await tapAdd(tester);

      expect(nextButton(tester).onPressed, isNotNull);
    });

    testWidgets('does not add a fourth spell', (tester) async {
      await pumpWizard(
        tester,
        mage(spellIds: ['heal', 'shock', 'arcane_bolt']),
      );

      await viewSpell(tester, 'flame_blast');

      final addButton = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Add to Grimoire'),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );

      expect(addButton.onPressed, isNull);
      expect(
        find.text('The grimoire is full. Remove a spell to add another one.'),
        findsOneWidget,
      );
    });

    testWidgets('Back clears the grimoire', (tester) async {
      await pumpWizard(tester, mage(spellIds: ['heal']));

      await tester.tap(find.text('BACK'));
      await tester.pump();

      expect(changedCharacter?.spellIds, isEmpty);
      expect(
        changedCharacter?.creationStep,
        CharacterCreationStep.characterClass,
      );
    });

    testWidgets('keeps the grimoire height when the first spell is added', (
      tester,
    ) async {
      await pumpWizard(tester, mage());

      final grimoire = find.ancestor(
        of: find.text('Grimoire').last,
        matching: find.byType(Card),
      );
      final emptyHeight = tester.getSize(grimoire.first).height;

      await viewSpell(tester, 'heal');
      await tapAdd(tester);

      expect(tester.getSize(grimoire.first).height, emptyHeight);
    });
  });
}
