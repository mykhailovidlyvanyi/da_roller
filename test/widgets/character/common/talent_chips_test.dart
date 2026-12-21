//test/widgets/character/common/talent_chips_test.dart

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/common/talent_chips.dart';
import 'package:da_roller/widgets/character/talents_section/talents_section.dart';

void main() {
  const source = CharacterTalentSource(
    type: CharacterTalentSourceType.classPower,
    id: 'test',
  );

  CharacterTalent talent(String id, TalentLevel level) {
    return CharacterTalent(talentId: id, level: level, source: source);
  }

  Future<void> pump(WidgetTester tester, Widget child, {String locale = 'en'}) {
    return tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  Future<void> hover(WidgetTester tester, Finder finder) async {
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(gesture.removePointer);
    await gesture.addPointer(location: Offset.zero);
    await gesture.moveTo(tester.getCenter(finder));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows a talent once with its highest rank', (tester) async {
    await pump(
      tester,
      TalentChips(
        talents: [
          talent('scouting', TalentLevel.novice),
          talent('scouting', TalentLevel.expert),
          talent('surgery', TalentLevel.novice),
        ],
      ),
    );

    expect(find.text('Scouting: Expert'), findsOne);
    expect(find.text('Surgery: Novice'), findsOne);
  });

  // The rank lines of the tooltip with their colors, by rank name.
  Map<String, Color?> rankColors(InlineSpan tooltip) {
    final colors = <String, Color?>{};

    // visitChildren skips spans without text, so the walk is by hand.
    void visit(InlineSpan span) {
      if (span is! TextSpan) return;

      final first = span.children?.firstOrNull;

      if (first is TextSpan && first.text == '\n\n') {
        final rank = first.toPlainText().replaceAll(RegExp('[!: \\n]'), '');
        colors[rank] = span.style?.color;
      }

      span.children?.forEach(visit);
    }

    visit(tooltip);

    return colors;
  }

  testWidgets('a hover shows the description and all three ranks', (
    tester,
  ) async {
    await pump(
      tester,
      TalentChips(talents: [talent('scouting', TalentLevel.novice)]),
    );

    await hover(tester, find.byKey(const ValueKey('talent-scouting')));

    final tooltip = find
        .byType(RichText)
        .evaluate()
        .map((element) {
          return (element.widget as RichText).text.toPlainText();
        })
        .firstWhere((text) => text.contains('reconnaissance'));

    expect(
      tooltip,
      startsWith(
        'Scouting\nYou are skilled in the art of advanced reconnaissance.\n',
      ),
    );
    expect(tooltip, contains('Novice: You can use the local terrain'));
    expect(tooltip, contains('Expert: You know how to catch your enemies'));
    expect(tooltip, contains('Master: You are a skilled observer'));
    expect(
      tooltip.indexOf('Novice:') < tooltip.indexOf('Expert:') &&
          tooltip.indexOf('Expert:') < tooltip.indexOf('Master:'),
      isTrue,
    );
  });

  testWidgets('gained ranks are white and the others grey', (tester) async {
    await pump(
      tester,
      TalentChips(talents: [talent('scouting', TalentLevel.expert)]),
    );

    final tooltip = tester.widget<Tooltip>(
      find.byKey(const ValueKey('talent-scouting')),
    );

    expect(rankColors(tooltip.richMessage!), {
      'Novice': TalentChips.gainedColor,
      'Expert': TalentChips.gainedColor,
      'Master': TalentChips.unavailableColor,
    });
  });

  testWidgets('the rank a level up can gain is green', (tester) async {
    await pump(
      tester,
      TalentChips(
        talents: [talent('scouting', TalentLevel.novice)],
        gainableLevels: const {'scouting': TalentLevel.expert},
      ),
    );

    final tooltip = tester.widget<Tooltip>(
      find.byKey(const ValueKey('talent-scouting')),
    );

    expect(rankColors(tooltip.richMessage!), {
      'Novice': TalentChips.gainedColor,
      'Expert': TalentChips.gainableColor,
      'Master': TalentChips.unavailableColor,
    });
  });

  testWidgets('an offered talent shows the rank it gains and taps', (
    tester,
  ) async {
    String? tapped;

    await pump(
      tester,
      TalentChips(
        talents: const [],
        talentIds: const ['surgery'],
        gainableLevels: const {'surgery': TalentLevel.novice},
        onSelected: (talentId) => tapped = talentId,
      ),
    );

    final tooltip = tester.widget<Tooltip>(
      find.byKey(const ValueKey('talent-surgery')),
    );

    expect(rankColors(tooltip.richMessage!), {
      'Novice': TalentChips.gainableColor,
      'Expert': TalentChips.unavailableColor,
      'Master': TalentChips.unavailableColor,
    });

    await tester.tap(find.widgetWithText(ActionChip, 'Surgery: Novice'));

    expect(tapped, 'surgery');
  });

  testWidgets('a chosen talent is checked and a tap toggles it', (
    tester,
  ) async {
    String? tapped;

    await pump(
      tester,
      TalentChips(
        talents: const [],
        talentIds: const ['scouting', 'surgery'],
        gainableLevels: const {
          'scouting': TalentLevel.novice,
          'surgery': TalentLevel.novice,
        },
        selectedIds: const {'surgery'},
        onSelected: (talentId) => tapped = talentId,
      ),
    );

    FilterChip chip(String label) =>
        tester.widget(find.widgetWithText(FilterChip, label));

    expect(chip('Scouting: Novice').selected, isFalse);
    expect(chip('Surgery: Novice').selected, isTrue);

    await tester.tap(find.text('Surgery: Novice'));

    expect(tapped, 'surgery');
  });

  testWidgets('the delete button removes the talent', (tester) async {
    String? deleted;

    await pump(
      tester,
      TalentChips(
        talents: [talent('scouting', TalentLevel.expert)],
        deleteTooltip: 'Remove talent',
        onDeleted: (talentId) => deleted = talentId,
      ),
    );

    expect(find.text('Scouting: Expert'), findsOne);

    await tester.tap(find.byTooltip('Remove talent'));

    expect(deleted, 'scouting');
  });

  Finder mark(String id) => find.descendant(
    of: find.byKey(ValueKey('talent-$id')),
    matching: find.byIcon(Icons.priority_high),
  );

  group('for a character who chooses', () {
    final character = Character(
      attributes: const [
        CharacterAttribute(name: 'DEXTERITY', baseValue: 2),
        CharacterAttribute(name: 'STRENGTH', baseValue: 3),
      ],
    );
    final axeman = character.addWeaponProficiency(
      WeaponGroup.axes,
      const CharacterWeaponProficiencySource(
        type: CharacterWeaponProficiencySourceType.characterClass,
        id: 'warrior',
      ),
    );

    InlineSpan tooltip(WidgetTester tester, String id) =>
        tester.widget<Tooltip>(find.byKey(ValueKey('talent-$id'))).richMessage!;

    // The color the text of the tooltip is painted with.
    Color? colorOf(InlineSpan tooltip, String text) {
      Color? result;

      void visit(InlineSpan span, Color? inherited) {
        if (span is! TextSpan) return;

        final color = span.style?.color ?? inherited;
        if (span.text == text) result = color;
        for (final child in span.children ?? const <InlineSpan>[]) {
          visit(child, color);
        }
      }

      visit(tooltip, null);

      return result;
    }

    testWidgets('the unavailable talents stand apart and are off', (
      tester,
    ) async {
      await pump(
        tester,
        TalentChips(
          character: character,
          talents: const [],
          talentIds: const ['thievery', 'scouting'],
          unavailableIds: const {'thievery'},
          selectedIds: const {},
          onSelected: (_) {},
        ),
      );

      double top(Finder finder) => tester.getTopLeft(finder).dy;
      final scouting = find.widgetWithText(FilterChip, 'Scouting');
      final thievery = find.widgetWithText(FilterChip, 'Thievery');

      expect(top(find.text('Available')), lessThan(top(scouting)));
      expect(top(scouting), lessThan(top(find.text('Unavailable'))));
      expect(top(find.text('Unavailable')), lessThan(top(thievery)));
      expect(tester.widget<FilterChip>(scouting).onSelected, isNotNull);
      expect(tester.widget<FilterChip>(thievery).onSelected, isNull);
    });

    testWidgets('a group without talents has no title', (tester) async {
      await pump(
        tester,
        TalentChips(
          character: character,
          talents: const [],
          talentIds: const ['scouting'],
          onSelected: (_) {},
        ),
      );

      expect(find.text('Available'), findsOne);
      expect(find.text('Unavailable'), findsNothing);
    });

    testWidgets('met requirements are green and the others red', (
      tester,
    ) async {
      await pump(
        tester,
        TalentChips(
          character: character,
          talents: const [],
          talentIds: const ['scouting', 'two_handed_style', 'linguistics'],
          unavailableIds: const {'two_handed_style'},
          onSelected: (_) {},
        ),
      );

      final twoHanded = tooltip(tester, 'two_handed_style');

      expect(
        twoHanded.toPlainText(),
        contains(
          '\n\nRequirements:\nStrength 3\n'
          'Bludgeoning Weapons or Heavy Blades or Spears or Axes\n',
        ),
      );
      expect(colorOf(twoHanded, 'Strength 3'), AppColors.requirementMet);
      expect(colorOf(twoHanded, 'Axes'), AppColors.requirementMissing);
      expect(
        colorOf(tooltip(tester, 'scouting'), 'Dexterity 2'),
        AppColors.requirementMet,
      );
      expect(
        tooltip(tester, 'linguistics').toPlainText(),
        isNot(contains('Requirements:')),
      );
    });

    testWidgets('one met option of an "or" turns the others grey', (
      tester,
    ) async {
      await pump(
        tester,
        TalentChips(
          character: axeman,
          talents: const [],
          talentIds: const ['two_handed_style'],
          onSelected: (_) {},
        ),
      );

      final twoHanded = tooltip(tester, 'two_handed_style');

      expect(colorOf(twoHanded, 'Axes'), AppColors.requirementMet);
      expect(colorOf(twoHanded, 'Spears'), AppColors.faint);
    });
  });

  testWidgets('the chip has an "!" when its rank or one below is not applied', (
    tester,
  ) async {
    await pump(
      tester,
      TalentChips(
        talents: [
          // Master is applied, Expert is not.
          talent('riding', TalentLevel.master),
          // Novice and Expert are applied, Master is not.
          talent('unarmed_style', TalentLevel.expert),
          talent('armor_training', TalentLevel.master),
          // Novice is applied only in part.
          talent('command', TalentLevel.novice),
        ],
      ),
    );

    expect(mark('riding'), findsOne);
    expect(mark('unarmed_style'), findsNothing);
    expect(mark('armor_training'), findsNothing);
    expect(mark('command'), findsOne);
    expect(
      tester.getCenter(mark('riding')).dx,
      lessThan(tester.getTopLeft(find.text('Riding: Master')).dx),
    );
  });

  testWidgets('the chip has an "!" for the rank it can gain', (tester) async {
    await pump(
      tester,
      TalentChips(
        talents: [talent('unarmed_style', TalentLevel.expert)],
        gainableLevels: const {'unarmed_style': TalentLevel.master},
      ),
    );

    expect(mark('unarmed_style'), findsOne);
  });

  testWidgets('the tooltip marks the ranks that are not applied', (
    tester,
  ) async {
    await pump(
      tester,
      TalentChips(
        talents: [
          talent('unarmed_style', TalentLevel.novice),
          talent('armor_training', TalentLevel.novice),
        ],
      ),
    );

    String tooltip(String id) => tester
        .widget<Tooltip>(find.byKey(ValueKey('talent-$id')))
        .richMessage!
        .toPlainText();

    expect(tooltip('unarmed_style'), contains('\n\nNovice: '));
    expect(tooltip('unarmed_style'), contains('\n\nExpert: '));
    expect(tooltip('unarmed_style'), contains('\n\n! Master: '));
    expect(
      tooltip('unarmed_style'),
      endsWith('! - the app does not apply this rank yet, or only in part'),
    );
    expect(tooltip('armor_training'), isNot(contains('! ')));
  });

  testWidgets('a chip grows for a long label, so the rank stays visible', (
    tester,
  ) async {
    const names = ['weapon_and_shield_style', 'mounted_combat_style'];
    final talents = [for (final id in names) talent(id, TalentLevel.novice)];
    final gainable = {for (final id in names) id: TalentLevel.novice};

    for (final chips in [
      TalentChips(talents: talents),
      TalentChips(talents: talents, onDeleted: (_) {}),
      TalentChips(talents: talents, onSelected: (_) {}),
      TalentChips(
        talents: const [],
        talentIds: names,
        gainableLevels: gainable,
        selectedIds: names.toSet(),
        onSelected: (_) {},
      ),
    ]) {
      await pump(tester, SizedBox(width: 360, child: chips));
      await tester.pumpAndSettle();

      for (final (id, label) in [
        (names[0], 'Weapon and Shield Style: Novice'),
        (names[1], 'Mounted Combat Style: Novice'),
      ]) {
        final text = tester.renderObject<RenderParagraph>(find.text(label));
        final chip = tester.getRect(find.byKey(ValueKey('talent-$id')));
        final rect = tester.getRect(find.text(label));

        expect(text.didExceedMaxLines, isFalse);
        expect(rect.top, greaterThanOrEqualTo(chip.top));
        expect(rect.bottom, lessThanOrEqualTo(chip.bottom));
        expect(rect.right, lessThanOrEqualTo(chip.right));
      }
    }
  });

  testWidgets('the tooltip follows the language', (tester) async {
    await pump(
      tester,
      TalentChips(talents: [talent('scouting', TalentLevel.novice)]),
      locale: 'uk',
    );

    await hover(tester, find.byKey(const ValueKey('talent-scouting')));

    final texts = find
        .byType(RichText)
        .evaluate()
        .map((element) => (element.widget as RichText).text.toPlainText());

    expect(texts, contains(startsWith('Розвідка\n')));
    expect(texts, contains(contains('Новачок: ')));
  });

  testWidgets('the talents section shows the talents as chips', (tester) async {
    await pump(
      tester,
      TalentsSection(talents: [talent('surgery', TalentLevel.novice)]),
    );

    expect(find.byKey(const ValueKey('talent-surgery')), findsOne);
    expect(find.text('Surgery: Novice'), findsOne);
  });
}
