//test/widgets/character/character_info/character_info_section_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/home_county.dart';
import 'package:da_roller/widgets/character/character_info/character_info_section.dart';

void main() {
  // The section with a parent that keeps its changes, as on the sheet.
  // Returns a reader of the current info.
  Future<CharacterInfo Function()> pumpSection(
    WidgetTester tester,
    CharacterInfo info, {
    int? level,
    double width = 1200,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var current = info;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => CharacterInfoSection(
                info: current,
                level: level,
                onChanged: (info) => setState(() => current = info),
              ),
            ),
          ),
        ),
      ),
    );

    return () => current;
  }

  Finder byKey(String key) => find.byKey(ValueKey(key));

  Finder inside(String key, Finder finder) =>
      find.descendant(of: byKey(key), matching: finder);

  String originOf(WidgetTester tester) => tester
      .widgetList<Text>(inside('character-origin', find.byType(Text)))
      .map((text) => text.data)
      .join();

  group('CharacterInfoSection', () {
    testWidgets('shows the name as the title', (tester) async {
      await pumpSection(tester, const CharacterInfo(name: 'Elias'));

      expect(find.text('ELIAS'), findsOneWidget);
    });

    testWidgets('is titled Hero without a name', (tester) async {
      await pumpSection(tester, const CharacterInfo());

      expect(find.text('HERO'), findsOneWidget);
    });

    testWidgets('edits the name with the pencil', (tester) async {
      final info = await pumpSection(
        tester,
        const CharacterInfo(name: 'Elias'),
      );

      await tester.tap(byKey('character-name-edit'));
      await tester.pumpAndSettle();
      await tester.enterText(byKey('character-name-field'), 'Morrigan');
      await tester.tap(byKey('character-name-done'));
      await tester.pumpAndSettle();

      expect(info().name, 'Morrigan');
      expect(byKey('character-name-field'), findsNothing);
      expect(find.text('MORRIGAN'), findsOneWidget);
    });

    testWidgets('lists the origin under the name', (tester) async {
      await pumpSection(
        tester,
        const CharacterInfo(
          race: 'dwarf',
          backgroundId: 'surface_dwarf',
          backgroundCaste: 'miner',
          homeCounty: HomeCounty.orzammar,
          gender: 'female',
        ),
      );

      expect(
        originOf(tester),
        'Dwarf • Surface Dwarf • Caste: Miner • Orzammar • Female',
      );
    });

    testWidgets('leaves out the origin the character does not have', (
      tester,
    ) async {
      await pumpSection(
        tester,
        const CharacterInfo(
          race: 'human',
          backgroundId: 'fereldan_freeman',
          gender: 'non_binary',
        ),
      );

      expect(originOf(tester), 'Human • Fereldan Freeborn • Non-binary');
    });

    testWidgets('shows the class and level, and edits the experience', (
      tester,
    ) async {
      final info = await pumpSection(
        tester,
        const CharacterInfo(characterClassId: 'warrior'),
        level: 4,
      );

      expect(inside('character-class', find.text('Warrior')), findsOneWidget);
      expect(inside('character-level', find.text('4')), findsOneWidget);

      await tester.enterText(
        inside('character-experience', find.byType(TextField)),
        '5200',
      );

      expect(info().experience, '5200');
    });

    testWidgets('puts the name, class, experience and level in one line', (
      tester,
    ) async {
      await pumpSection(
        tester,
        const CharacterInfo(
          name: 'Elias',
          characterClassId: 'warrior',
          isGreyWarden: true,
          isTranquil: true,
        ),
        level: 4,
        width: 1600,
      );

      final centers = [
        tester.getCenter(find.text('ELIAS')),
        for (final key in [
          'character-class',
          'character-grey-warden-mark',
          'character-tranquil-mark',
          'character-experience',
          'character-level',
          'level-up-button',
        ])
          tester.getCenter(byKey(key)),
      ];

      for (final (index, center) in centers.indexed.skip(1)) {
        expect(center.dx, greaterThan(centers[index - 1].dx));
        expect(center.dy, moreOrLessEquals(centers.first.dy, epsilon: 2));
      }
    });

    testWidgets('fits a narrow sheet with long values', (tester) async {
      await pumpSection(
        tester,
        const CharacterInfo(
          name: 'Bartholomew Maximilian Trevelyan of Ostwick the Third',
          race: 'human',
          backgroundId: 'free_marcher_burgher',
          homeCounty: HomeCounty.freeMarchesStarkhaven,
          gender: 'non_binary',
          characterClassId: 'warrior',
          isGreyWarden: true,
          isTranquil: true,
        ),
        level: 20,
        width: 420,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
