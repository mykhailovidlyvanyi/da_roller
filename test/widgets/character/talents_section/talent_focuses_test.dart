//test/widgets/character/talents_section/talent_focuses_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/widgets/character/character_controller.dart';

import '../../../helpers/talents.dart';

void main() {
  testWidgets('the sheet lets choose a missing focus and then shows it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Character? updated;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CharacterController(
            character: Character(
              level: 1,
              talents: talentUpTo('observation', TalentLevel.novice),
            ),
            onCharacterChanged: (character) => updated = character,
            onRoll: (_) async => null,
            attributesFolded: false,
            onAttributesFoldedChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final choose = find.text('Observation: choose a focus');
    await tester.ensureVisible(choose);
    await tester.tap(choose);
    await tester.pumpAndSettle();

    final save = find.byKey(const ValueKey('talent-focus-save'));
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);

    await tester.tap(
      find.byKey(const ValueKey('talent-focus-perception_empathy')),
    );
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(updated!.talentFocusIds, {
      'observation': ['perception_empathy'],
    });
    expect(find.text('Observation - rerolls failed tests: Empathy'), findsOne);
    expect(choose, findsNothing);
  });
}
