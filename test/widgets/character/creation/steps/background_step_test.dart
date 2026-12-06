//test/widgets/character/creation/steps/background_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/data/l10n/character_background/background_description_translations.dart';
import 'package:da_roller/data/l10n/character_background/background_name_translations.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/language/language_name_translations.dart';

import 'package:da_roller/models/character/character_focus.dart';

import 'package:da_roller/widgets/character/creation/steps/background_step.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/data/l10n/home_county_translations/home_county_translations.dart';
import 'package:da_roller/models/character/home_county.dart';

void main() {
  Widget createTestWidget({
    String race = 'dwarf',
    String gender = 'male',
    String backgroundId = '',
    String focus = '',
    List<CharacterRollBackgroundBonus> rollBackgroundBonuses = const [],
    bool isRollingBackgroundBonus = false,
    bool isDuplicateBackgroundBonus = false,
    VoidCallback? onRollBackgroundBonus,
    ValueChanged<String>? onSelectBackground,
    ValueChanged<String>? onSelectFocus,
    HomeCounty? selectedHomeCounty,
    ValueChanged<HomeCounty?>? onSelectHomeCounty,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 600,
          child: BackgroundStep(
            selectedRace: race,
            selectedGender: gender,
            selectedBackgroundId: backgroundId,
            selectedFocus: focus,
            rollBackgroundBonuses: rollBackgroundBonuses,
            isRollingBackgroundBonus: isRollingBackgroundBonus,
            isDuplicateBackgroundBonus: isDuplicateBackgroundBonus,
            onRollBackgroundBonus: onRollBackgroundBonus ?? () {},
            onSelectBackground: onSelectBackground ?? (_) {},
            onSelectFocus: onSelectFocus ?? (_) {},
            selectedHomeCounty: selectedHomeCounty,
            onSelectHomeCounty: onSelectHomeCounty ?? (_) {},
          ),
        ),
      ),
    );
  }

  CharacterFocus getFocus(String id) {
    return focuses.firstWhere((focus) => focus.id == id);
  }

  String getFocusName(CharacterFocus focus) {
    final name = getCharacterFocusName(focus.id, 'en');
    return '${focus.attribute} ($name)';
  }

  List<CharacterFocus> getAvailableFocuses(List<String> focusIds, String race) {
    return focusIds
        .map(getFocus)
        .where(
          (focus) => focus.isAvailableFor(
            race: race,
            isGreyWarden: false,
            isTranquil: false,
          ),
        )
        .toList();
  }

  group('BackgroundStep - Background list', () {
    testWidgets('displays backgrounds available for selected race', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(race: 'dwarf'));

      expect(
        find.text(getBackgroundName('surface_dwarf', 'en')),
        findsOneWidget,
      );
      expect(
        find.text(getBackgroundName('high_born_dwarf', 'en')),
        findsOneWidget,
      );
      expect(
        find.text(getBackgroundName('low_born_dwarf', 'en')),
        findsOneWidget,
      );

      expect(
        find.text(getBackgroundName('antivan_wanderer', 'en')),
        findsNothing,
      );
    });

    testWidgets('shows the background name for the selected gender', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(race: 'human', gender: 'non_binary'),
      );

      expect(find.text('Fereldan Freeborn'), findsOneWidget);
      expect(find.text('Fereldan Freeman (Freewoman)'), findsNothing);
    });

    testWidgets('filters backgrounds by selected gender', (tester) async {
      await tester.pumpWidget(createTestWidget(race: 'qunari', gender: 'male'));

      expect(
        find.text(getBackgroundName('beresaad_qunari', 'en')),
        findsOneWidget,
      );
      expect(find.text(getBackgroundName('tal_vashoth', 'en')), findsOneWidget);

      await tester.pumpWidget(
        createTestWidget(race: 'qunari', gender: 'female'),
      );

      expect(
        find.text(getBackgroundName('beresaad_qunari', 'en')),
        findsNothing,
      );
      expect(find.text(getBackgroundName('tal_vashoth', 'en')), findsOneWidget);
      await tester.pumpWidget(
        createTestWidget(race: 'qunari', gender: 'non_binary'),
      );

      expect(
        find.text(getBackgroundName('beresaad_qunari', 'en')),
        findsNothing,
      );
      expect(find.text(getBackgroundName('tal_vashoth', 'en')), findsOneWidget);
    });

    testWidgets('marks selected background', (tester) async {
      await tester.pumpWidget(createTestWidget(backgroundId: 'surface_dwarf'));

      final selectedTile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text(getBackgroundName('surface_dwarf', 'en')),
          matching: find.byType(ListTile),
        ),
      );

      expect(selectedTile.selected, isTrue);
      expect(selectedTile.trailing, isA<Icon>());
    });

    testWidgets('calls callback when background is selected', (tester) async {
      String? selectedBackground;

      await tester.pumpWidget(
        createTestWidget(
          onSelectBackground: (value) {
            selectedBackground = value;
          },
        ),
      );

      await tester.tap(find.text(getBackgroundName('surface_dwarf', 'en')));

      expect(selectedBackground, 'surface_dwarf');
    });

    testWidgets('displays empty state when no backgrounds are available', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(race: 'unknown'));

      expect(
        find.text('No backgrounds available for this race and gender.'),
        findsOneWidget,
      );
    });
  });

  group('BackgroundStep - Background details', () {
    testWidgets('displays placeholder when no background is selected', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Choose a background'), findsOneWidget);
      expect(
        find.text(
          'Select a background from the list to see '
          'its description and benefits.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('displays selected background name and description', (
      tester,
    ) async {
      const backgroundId = 'surface_dwarf';

      await tester.pumpWidget(createTestWidget(backgroundId: backgroundId));

      expect(find.text(getBackgroundName(backgroundId, 'en')), findsWidgets);
      expect(
        find.text(getBackgroundDescription(backgroundId, 'en')),
        findsOneWidget,
      );
      expect(find.text('Description'), findsOneWidget);
    });

    testWidgets('displays Background Benefits for background with benefits', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(backgroundId: 'surface_dwarf'));

      expect(find.text('Background Benefits'), findsOneWidget);
      expect(find.text('Attribute'), findsOneWidget);
      expect(find.text('Focus'), findsOneWidget);
      expect(find.text('Languages'), findsOneWidget);
    });
  });

  group('BackgroundStep - Attribute benefit', () {
    testWidgets('displays available attribute options', (tester) async {
      const backgroundId = 'surface_dwarf';

      await tester.pumpWidget(createTestWidget(backgroundId: backgroundId));

      final background = backgrounds.firstWhere(
        (background) => background.id == backgroundId,
      );

      final attributes = background.getBackgroundBonusAttributeChooseOneForRace(
        'dwarf',
      );

      for (final attribute in attributes) {
        expect(find.text(attribute), findsOneWidget);
      }
    });

    testWidgets('shows the attribute as granted, not selectable', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(backgroundId: 'surface_dwarf'));

      final attributeChip = find.ancestor(
        of: find.text('Constitution +1'),
        matching: find.byType(Chip),
      );

      expect(attributeChip, findsOneWidget);
      expect(
        find.ancestor(
          of: find.text('Constitution +1'),
          matching: find.byType(FilterChip),
        ),
        findsNothing,
      );
      expect(find.text('Granted automatically:'), findsNWidgets(2));
    });
  });

  group('BackgroundStep - Focus benefit', () {
    testWidgets('displays available focus options', (tester) async {
      const backgroundId = 'surface_dwarf';

      await tester.pumpWidget(createTestWidget(backgroundId: backgroundId));

      final background = backgrounds.firstWhere(
        (background) => background.id == backgroundId,
      );

      final focusIds = background.getBackgroundBonusFocusChooseOneForRace(
        'dwarf',
      );

      final availableFocuses = getAvailableFocuses(focusIds, 'dwarf');

      for (final focus in availableFocuses) {
        expect(find.text(getFocusName(focus)), findsOneWidget);
      }
    });

    testWidgets('starts with no focus selected', (tester) async {
      await tester.pumpWidget(createTestWidget(backgroundId: 'surface_dwarf'));

      expect(find.text('Choose one, required (0/1 selected):'), findsOneWidget);
      expect(find.text('Select a Focus to continue.'), findsOneWidget);

      final selectedChips = tester
          .widgetList<FilterChip>(find.byType(FilterChip))
          .where((chip) => chip.selected)
          .toList();

      expect(selectedChips, isEmpty);
    });

    testWidgets('calls callback when focus is selected', (tester) async {
      const backgroundId = 'surface_dwarf';
      String? selectedFocus;

      final background = backgrounds.firstWhere(
        (background) => background.id == backgroundId,
      );

      final availableFocuses = getAvailableFocuses(
        background.getBackgroundBonusFocusChooseOneForRace('dwarf'),
        'dwarf',
      );

      final firstFocus = availableFocuses.first;

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: backgroundId,
          onSelectFocus: (value) {
            selectedFocus = value;
          },
        ),
      );

      final focusFinder = find.text(getFocusName(firstFocus));

      await tester.ensureVisible(focusFinder);
      await tester.pumpAndSettle();
      await tester.tap(focusFinder);
      await tester.pumpAndSettle();

      expect(selectedFocus, firstFocus.id);
    });

    testWidgets(
      'calls callback with empty value when selected focus is tapped again',
      (tester) async {
        const backgroundId = 'surface_dwarf';
        String? selectedFocus;

        final background = backgrounds.firstWhere(
          (background) => background.id == backgroundId,
        );

        final firstFocus = getAvailableFocuses(
          background.getBackgroundBonusFocusChooseOneForRace('dwarf'),
          'dwarf',
        ).first;

        await tester.pumpWidget(
          createTestWidget(
            backgroundId: backgroundId,
            focus: firstFocus.id,
            onSelectFocus: (value) {
              selectedFocus = value;
            },
          ),
        );

        final focusFinder = find.text(getFocusName(firstFocus));

        await tester.ensureVisible(focusFinder);
        await tester.pumpAndSettle();
        await tester.tap(focusFinder);
        await tester.pumpAndSettle();

        expect(selectedFocus, '');
      },
    );

    testWidgets(
      'calls callback with another focus when a different one is selected',
      (tester) async {
        const backgroundId = 'surface_dwarf';
        String? selectedFocus;

        final background = backgrounds.firstWhere(
          (background) => background.id == backgroundId,
        );

        final availableFocuses = getAvailableFocuses(
          background.getBackgroundBonusFocusChooseOneForRace('dwarf'),
          'dwarf',
        );

        expect(availableFocuses.length, greaterThan(1));

        final firstFocus = availableFocuses[0];
        final secondFocus = availableFocuses[1];

        await tester.pumpWidget(
          createTestWidget(
            backgroundId: backgroundId,
            focus: firstFocus.id,
            onSelectFocus: (value) {
              selectedFocus = value;
            },
          ),
        );

        final focusFinder = find.text(getFocusName(secondFocus));

        await tester.ensureVisible(focusFinder);
        await tester.pumpAndSettle();
        await tester.tap(focusFinder);
        await tester.pumpAndSettle();

        expect(selectedFocus, secondFocus.id);
      },
    );
  });

  group('BackgroundStep - Focus required hint', () {
    testWidgets('hides the hint once a focus is selected', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          focus: 'constitution_stamina',
        ),
      );

      expect(find.text('Choose one, required (1/1 selected):'), findsOneWidget);
      expect(find.text('Select a Focus to continue.'), findsNothing);
    });
  });

  group('BackgroundStep - Languages benefit', () {
    testWidgets('displays all available languages', (tester) async {
      const backgroundId = 'surface_dwarf';

      await tester.pumpWidget(createTestWidget(backgroundId: backgroundId));

      final background = backgrounds.firstWhere(
        (background) => background.id == backgroundId,
      );

      final languages = background.getBackgroundBonusLanguageChooseAllForRace(
        'dwarf',
      );

      for (final language in languages) {
        expect(
          find.text(getLanguageName(language.languageId, 'en')),
          findsOneWidget,
        );
      }
    });

    testWidgets('shows languages as granted, not selectable', (tester) async {
      await tester.pumpWidget(createTestWidget(backgroundId: 'surface_dwarf'));

      for (final languageName in ['Dwarven', 'Trade Tongue']) {
        expect(
          find.ancestor(
            of: find.text(languageName),
            matching: find.byType(Chip),
          ),
          findsOneWidget,
        );
        expect(
          find.ancestor(
            of: find.text(languageName),
            matching: find.byType(FilterChip),
          ),
          findsNothing,
        );
      }
    });
  });

  group('BackgroundStep - Random Background Bonuses', () {
    testWidgets('displays random bonuses section for selected background', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(backgroundId: 'surface_dwarf'));

      expect(find.text('Random Background Bonuses'), findsOneWidget);
      expect(
        find.text(
          'Roll 2d6 twice to receive two different bonuses '
          'from your Race and Background combination.',
        ),
        findsOneWidget,
      );
      expect(find.text('No random bonuses rolled yet.'), findsOneWidget);
      expect(find.text('0/2 bonuses received'), findsOneWidget);
      expect(find.byTooltip('Roll bonus 1'), findsOneWidget);
    });

    testWidgets('calls callback when roll button is tapped', (tester) async {
      var rollRequested = false;

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          onRollBackgroundBonus: () {
            rollRequested = true;
          },
        ),
      );

      final rollButtonFinder = find.byTooltip('Roll bonus 1');

      await tester.ensureVisible(rollButtonFinder);
      await tester.pumpAndSettle();
      await tester.tap(rollButtonFinder);
      await tester.pumpAndSettle();

      expect(rollRequested, isTrue);
    });

    testWidgets('disables roll button while bonus is rolling', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          isRollingBackgroundBonus: true,
        ),
      );

      expect(find.byTooltip('Rolling bonus 1'), findsOneWidget);

      final button = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('🎲 🎲'),
          matching: find.byType(ElevatedButton),
        ),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('displays duplicate message and reroll button', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          isDuplicateBackgroundBonus: true,
        ),
      );

      expect(
        find.text(
          'This bonus duplicates an existing one. '
          'Roll again to receive a different bonus.',
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Reroll bonus 1'), findsOneWidget);
    });

    testWidgets('displays rolled attribute bonus and dice results', (
      tester,
    ) async {
      final bonus = CharacterRollBackgroundBonus.attribute(
        attribute: 'Strength',
        bonus: 1,
        diceResults: [1, 1],
      );

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          rollBackgroundBonuses: [bonus],
        ),
      );

      expect(find.text('Roll 1'), findsOneWidget);
      expect(find.text('Dice: 1 + 1 = 2'), findsOneWidget);
      expect(find.text('Strength +1'), findsOneWidget);
      expect(find.text('1/2 bonuses received'), findsOneWidget);
      expect(find.byTooltip('Roll bonus 2'), findsOneWidget);
    });

    testWidgets('displays rolled focus bonus', (tester) async {
      final bonus = CharacterRollBackgroundBonus.focus(
        focusId: 'strength_axes',
        diceResults: [1, 2],
      );

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          rollBackgroundBonuses: [bonus],
        ),
      );

      expect(find.text('Strength (Axes)'), findsOneWidget);
      expect(find.text('Dice: 1 + 2 = 3'), findsOneWidget);
    });

    testWidgets('displays both bonuses and completion state', (tester) async {
      final bonuses = [
        CharacterRollBackgroundBonus.attribute(
          attribute: 'Strength',
          bonus: 1,
          diceResults: [1, 1],
        ),
        CharacterRollBackgroundBonus.focus(
          focusId: 'strength_axes',
          diceResults: [1, 2],
        ),
      ];

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          rollBackgroundBonuses: bonuses,
        ),
      );

      expect(find.text('Roll 1'), findsOneWidget);
      expect(find.text('Roll 2'), findsOneWidget);
      expect(find.text('Strength +1'), findsOneWidget);
      expect(find.text('Strength (Axes)'), findsOneWidget);
      expect(find.text('2/2 bonuses received'), findsOneWidget);
      expect(
        find.text('Both random bonuses have been received.'),
        findsOneWidget,
      );
      expect(find.text('🎲 🎲'), findsNothing);
    });

    testWidgets('displays language bonus', (tester) async {
      final bonus = CharacterRollBackgroundBonus.language(
        language: 'Dwarven',
        diceResults: [2, 2],
      );

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          rollBackgroundBonuses: [bonus],
        ),
      );

      expect(find.text('Language: Dwarven'), findsOneWidget);
    });

    testWidgets('displays weapon proficiency bonus', (tester) async {
      final bonus = CharacterRollBackgroundBonus.weaponProficiency(
        weaponGroup: WeaponGroup.axes,
        diceResults: [3, 3],
      );

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          rollBackgroundBonuses: [bonus],
        ),
      );

      expect(find.text('Weapon Proficiency: Axes'), findsOneWidget);
    });

    testWidgets('explains the fallback Focus of a weapon proficiency bonus', (
      tester,
    ) async {
      final bonus = CharacterRollBackgroundBonus.weaponProficiency(
        weaponGroup: WeaponGroup.lightBlades,
        fallbackFocusId: 'dexterity_light_blades',
        diceResults: [4, 6],
      );

      await tester.pumpWidget(
        createTestWidget(
          race: 'human',
          backgroundId: 'orlesian_exile',
          rollBackgroundBonuses: [bonus],
        ),
      );

      expect(find.text('Weapon Proficiency: Light Blades'), findsOneWidget);
      expect(
        find.text(
          'If your class already grants Light Blades, '
          'you gain the Dexterity (Light Blades) Focus instead.',
        ),
        findsOneWidget,
      );
    });
  });
  group('BackgroundStep - Home County', () {
    testWidgets('displays dropdown for selected background', (tester) async {
      await tester.pumpWidget(
        createTestWidget(backgroundId: 'surface_dwarf', race: 'dwarf'),
      );

      expect(find.text('Home County'), findsOneWidget);
      expect(find.text('Select Home County'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<HomeCounty>), findsOneWidget);
    });

    testWidgets('displays only available Home Counties', (tester) async {
      await tester.pumpWidget(
        createTestWidget(backgroundId: 'city_elf', race: 'elf'),
      );

      final dropdown = find.byType(DropdownButtonFormField<HomeCounty>);

      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      final dalesName =
          homeCountyTranslations['en']![HomeCounty.dales.translationKey];
      final orzammarName =
          homeCountyTranslations['en']![HomeCounty.orzammar.translationKey];

      expect(find.text(dalesName!), findsOneWidget);
      expect(find.text(orzammarName!), findsNothing);
    });

    testWidgets('shows required hint until a Home County is selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(backgroundId: 'surface_dwarf', race: 'dwarf'),
      );

      expect(find.text('Select a Home County to continue.'), findsOneWidget);

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          race: 'dwarf',
          selectedHomeCounty: HomeCounty.orzammar,
        ),
      );

      expect(find.text('Select a Home County to continue.'), findsNothing);
    });

    testWidgets('displays currently selected Home County', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          race: 'dwarf',
          selectedHomeCounty: HomeCounty.orzammar,
        ),
      );

      expect(find.text('Orzammar'), findsOneWidget);
    });

    testWidgets('shows a single Home County as granted, without dropdown', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'high_born_dwarf',
          race: 'dwarf',
          selectedHomeCounty: HomeCounty.orzammar,
        ),
      );

      expect(find.byType(DropdownButtonFormField<HomeCounty>), findsNothing);
      expect(
        find.ancestor(of: find.text('Orzammar'), matching: find.byType(Chip)),
        findsOneWidget,
      );
      expect(find.text('Home County'), findsOneWidget);
      expect(find.text('Select a Home County to continue.'), findsNothing);
    });

    testWidgets('calls callback when another Home County is selected', (
      tester,
    ) async {
      HomeCounty? selectedHomeCounty;

      await tester.pumpWidget(
        createTestWidget(
          backgroundId: 'surface_dwarf',
          race: 'dwarf',
          selectedHomeCounty: HomeCounty.orzammar,
          onSelectHomeCounty: (value) {
            selectedHomeCounty = value;
          },
        ),
      );

      final dropdown = find.byType(DropdownButtonFormField<HomeCounty>);

      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Antiva').last);
      await tester.pumpAndSettle();

      expect(selectedHomeCounty, HomeCounty.antiva);
    });

    testWidgets('does not display dropdown when no background is selected', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(DropdownButtonFormField<HomeCounty>), findsNothing);
    });
  });
}
