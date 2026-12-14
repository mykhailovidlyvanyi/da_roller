//test/widgets/character/notes_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/widgets/character/notes_section/notes_section.dart';

void main() {
  Future<void> pumpNotes(
    WidgetTester tester,
    String notes, {
    ValueChanged<String>? onChanged,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NotesSection(notes: notes, onChanged: onChanged ?? (_) {}),
        ),
      ),
    );
  }

  EditableText field(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText));

  group('NotesSection', () {
    testWidgets('shows the notes and a hint when empty', (tester) async {
      await pumpNotes(tester, '');

      expect(
        find.text('What to remember: events, names, debts, promises'),
        findsOneWidget,
      );

      await pumpNotes(tester, 'Owes Varric 5 silver');

      expect(field(tester).controller.text, 'Owes Varric 5 silver');
    });

    testWidgets('gives back what the player writes', (tester) async {
      String? changed;

      await pumpNotes(tester, '', onChanged: (notes) => changed = notes);
      await tester.enterText(find.byType(TextField), 'Met Isabela\nin Lowtown');

      expect(changed, 'Met Isabela\nin Lowtown');
    });

    testWidgets('grows with the text from four lines', (tester) async {
      await pumpNotes(tester, '');

      expect(field(tester).minLines, 4);
      expect(field(tester).maxLines, isNull);
    });
  });
}
