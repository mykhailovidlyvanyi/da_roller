//test/widgets/character/common/talent_chips_test.dart

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';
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

      if (first is TextSpan && first.text?.startsWith('\n\n') == true) {
        final rank = first.text!.trim().replaceAll(':', '');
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
