// test/widgets/character/spells/spells_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/widgets/character/common/fold_toggle.dart';
import 'package:da_roller/widgets/character/spells/spells_section.dart';

void main() {
  late List<DiceRoll> rolls;
  late List<(DiceRoll, int)> casts;
  late CharacterCombat combat;

  setUp(() {
    rolls = [];
    casts = [];
    combat = CharacterCombat(maxMana: 20, currentMana: 20);
  });

  Future<void> pumpSection(
    WidgetTester tester, {
    required List<String> spellIds,
    int armorStrain = 0,
    bool foldable = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Foldable(
            builder: (context, expanded, toggle) => SpellsSection(
              expanded: expanded,
              onToggleExpanded: foldable ? toggle : null,
              spells: [for (final id in spellIds) findSpellById(id)!],
              attributes: [CharacterAttribute(name: 'MAGIC', baseValue: 3)],
              combat: combat,
              armorStrain: armorStrain,
              onRoll: rolls.add,
              onCast: (roll, manaCost) => casts.add((roll, manaCost)),
            ),
          ),
        ),
      ),
    );
  }

  String textOf(WidgetTester tester, String key) {
    return tester.widget<Text>(find.byKey(ValueKey(key))).data!;
  }

  IconButton button(WidgetTester tester, String key) {
    return tester.widget<IconButton>(find.byKey(ValueKey(key)));
  }

  testWidgets('the arrow folds and unfolds the spell rows', (tester) async {
    await pumpSection(tester, spellIds: ['lightning'], foldable: true);

    // The title shares one row with the column labels, as in the weapons.
    expect(
      tester.getCenter(find.text('SPELLS')).dy,
      tester.getCenter(find.text('MANA')).dy,
    );

    await tester.tap(find.byIcon(Icons.keyboard_arrow_up));
    await tester.pump();
    expect(find.text('Lightning'), findsNothing);
    expect(find.text('MANA'), findsNothing);
    expect(find.text('Grimoire'), findsNothing);
    expect(find.text('SPELLS'), findsOneWidget);
    // Folded, the title moves to the left edge of the table.
    expect(
      tester.getTopLeft(find.text('SPELLS')).dx,
      tester.getTopLeft(find.byType(FoldedTableHeader)).dx + 16,
    );

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
    await tester.pump();
    expect(find.text('Lightning'), findsOne);
  });

  testWidgets('shows the short stats of every spell', (tester) async {
    await pumpSection(tester, spellIds: ['lightning', 'heal']);

    expect(find.text('Lightning'), findsOne);
    expect(textOf(tester, 'spell-cost-lightning'), '6');
    expect(textOf(tester, 'spell-effect-lightning'), '2d6 + 3');
    expect(find.text('Con (Stamina) vs 13'), findsOne);
    expect(textOf(tester, 'spell-effect-heal'), '1d6');
  });

  testWidgets('starts at the weakest version with - disabled', (tester) async {
    await pumpSection(tester, spellIds: ['rock_armor']);

    expect(textOf(tester, 'spell-step-rock_armor'), '1 hour');
    expect(button(tester, 'spell-weaken-rock_armor').onPressed, isNull);
    expect(button(tester, 'spell-strengthen-rock_armor').onPressed, isNotNull);
  });

  testWidgets('+ makes the spell stronger and costlier', (tester) async {
    await pumpSection(tester, spellIds: ['rock_armor']);

    await tester.tap(find.byKey(const ValueKey('spell-strengthen-rock_armor')));
    await tester.pump();

    expect(textOf(tester, 'spell-step-rock_armor'), '2 hours');
    expect(textOf(tester, 'spell-cost-rock_armor'), '4');
    expect(button(tester, 'spell-weaken-rock_armor').onPressed, isNotNull);
  });

  testWidgets('+ stops at the strongest version', (tester) async {
    await pumpSection(tester, spellIds: ['heal']);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('spell-strengthen-heal')));
      await tester.pump();
    }

    expect(textOf(tester, 'spell-effect-heal'), '3d6');
    expect(button(tester, 'spell-strengthen-heal').onPressed, isNull);
  });

  testWidgets('+ stops where the Mana runs out', (tester) async {
    combat = CharacterCombat(maxMana: 20, currentMana: 9);
    await pumpSection(tester, spellIds: ['frost_weapons']);

    // 6 MP, then 3 MP more per minute: 9 Mana pays for one step.
    await tester.tap(
      find.byKey(const ValueKey('spell-strengthen-frost_weapons')),
    );
    await tester.pump();

    expect(button(tester, 'spell-strengthen-frost_weapons').onPressed, isNull);
  });

  testWidgets('casting rolls for the Mana of the spell and the strain', (
    tester,
  ) async {
    await pumpSection(tester, spellIds: ['lightning'], armorStrain: 2);

    await tester.tap(find.byKey(const ValueKey('spell-cast-lightning')));
    await tester.pump();

    final (roll, manaCost) = casts.single;
    expect(manaCost, 8);
    expect(roll.type, DiceRollType.spellcasting);
    expect(roll.modifier, 3);
  });

  testWidgets('casting without enough Mana rolls nothing', (tester) async {
    combat = CharacterCombat(maxMana: 20, currentMana: 5);
    await pumpSection(tester, spellIds: ['lightning']);

    await tester.tap(find.byKey(const ValueKey('spell-cast-lightning')));
    await tester.pump();

    expect(casts, isEmpty);
    expect(find.byType(SnackBar), findsOne);
  });

  testWidgets('rolls the damage of the step', (tester) async {
    await pumpSection(tester, spellIds: ['heal']);

    await tester.tap(find.byKey(const ValueKey('spell-strengthen-heal')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('spell-effect-roll-heal')));
    await tester.pump();

    expect(rolls.single.type, DiceRollType.damage);
    expect(rolls.single.diceCount, 2);
    expect(combat.currentMana, 20);
  });

  testWidgets('the grimoire opens on the tapped spell', (tester) async {
    await pumpSection(tester, spellIds: ['lightning', 'heal']);

    await tester.tap(find.text('Heal'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('grimoire-dialog')), findsOne);
    // In the list and as the title of the details.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('grimoire-dialog')),
        matching: find.text('Heal'),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('the grimoire shows the known spells unfolded as a tree', (
    tester,
  ) async {
    await pumpSection(tester, spellIds: ['rejuvenate', 'shock', 'heal']);

    await tester.tap(find.text('Heal'));
    await tester.pumpAndSettle();

    final dialog = find.byKey(const ValueKey('grimoire-dialog'));
    double top(String spellId) => tester
        .getTopLeft(
          find.descendant(
            of: dialog,
            matching: find.byKey(ValueKey('spell_option_$spellId')),
          ),
        )
        .dy;

    // Rejuvenate sits right under Heal, the spell it needs.
    expect(top('heal'), lessThan(top('rejuvenate')));
    expect(top('rejuvenate'), lessThan(top('shock')));
    // Only the known spells, so not Mass Rejuvenation under Rejuvenate.
    expect(
      find.byKey(const ValueKey('spell_option_mass_rejuvenation')),
      findsNothing,
    );
  });
}
