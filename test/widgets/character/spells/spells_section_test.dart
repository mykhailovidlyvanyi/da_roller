// test/widgets/character/spells/spells_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';
import 'package:da_roller/widgets/character/spells/spells_section.dart';

void main() {
  late List<String> casts;
  late List<String> effectRolls;
  late List<String?> opened;
  late CharacterCombat combat;

  setUp(() {
    casts = [];
    effectRolls = [];
    opened = [];
    combat = CharacterCombat(maxMana: 20, currentMana: 20);
  });

  Future<void> pumpSection(
    WidgetTester tester, {
    required List<String> spellIds,
    int armorStrain = 0,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final steps = <String, int>{};

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SpellsSection(
              spells: [for (final id in spellIds) findSpellById(id)!],
              casting: SpellCasting(
                attributes: [CharacterAttribute(name: 'MAGIC', baseValue: 3)],
                combat: combat,
                armorStrain: armorStrain,
                steps: steps,
                onStepChanged: (spell, step) =>
                    setState(() => steps[spell.id] = step),
                onCast: (
                  spell, {
                  target,
                  secondaries = const [],
                  mainTargetId,
                  place,
                }) => casts.add(spell.id),
                onRollEffect: (spell) => effectRolls.add(spell.id),
              ),
              onOpenGrimoire: opened.add,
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

  testWidgets('a spell without enough Mana cannot be cast', (tester) async {
    combat = CharacterCombat(maxMana: 20, currentMana: 7);
    await pumpSection(tester, spellIds: ['lightning', 'heal'], armorStrain: 2);

    // 6 Mana and 2 of the strain.
    expect(button(tester, 'spell-cast-lightning').onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('spell-cast-heal')));
    await tester.tap(find.byKey(const ValueKey('spell-effect-roll-lightning')));

    expect(casts, ['heal']);
    expect(effectRolls, ['lightning']);
  });

  testWidgets('a spell name opens the grimoire on the spell, the button on '
      'the first one', (tester) async {
    await pumpSection(tester, spellIds: ['lightning', 'heal']);

    await tester.tap(find.text('Heal'));
    await tester.tap(find.byKey(const ValueKey('open-grimoire')));

    expect(opened, ['heal', null]);
  });

  testWidgets('a spell longer than an action is cast in the grimoire', (
    tester,
  ) async {
    await pumpSection(tester, spellIds: ['regeneration', 'heal']);

    await tester.tap(
      find.byKey(const ValueKey('spell-open-grimoire-regeneration')),
    );
    await tester.tap(find.byKey(const ValueKey('spell-cast-heal')));

    expect(opened, ['regeneration']);
    expect(casts, ['heal']);
  });
}
