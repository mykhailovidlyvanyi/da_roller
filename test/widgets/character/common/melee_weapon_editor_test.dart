//test/widgets/character/common/melee_weapon_editor_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/strike_type.dart';
import 'package:da_roller/widgets/character/common/melee_weapon_editor.dart';

void main() {
  MeleeWeapon melee(String id) =>
      EquipmentCatalog.meleeWeapons.firstWhere((w) => w.catalogId == id);

  // Opens the editor of [weapon]; the result holds the saved weapon.
  Future<List<MeleeWeapon?>> open(
    WidgetTester tester,
    MeleeWeapon weapon,
  ) async {
    final saved = <MeleeWeapon?>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => saved.add(
              await MeleeWeaponEditor.show(context, existingWeapon: weapon),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    return saved;
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('a renamed halberd stays slashing', (tester) async {
    final saved = await open(tester, melee('halberd'));

    await tester.enterText(find.byType(TextFormField).first, 'Old Reaper');
    await save(tester);

    expect(saved.single!.catalogId, isNull);
    expect(saved.single!.name, 'Old Reaper');
    expect(saved.single!.strikeType, StrikeType.slashing);
  });

  testWidgets('the strike type of a polearm can be changed', (tester) async {
    final saved = await open(tester, melee('halberd'));

    await tester.ensureVisible(find.text('Slashing'));
    await tester.tap(find.text('Slashing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Piercing').last);
    await tester.pumpAndSettle();
    await save(tester);

    expect(saved.single!.strikeType, StrikeType.piercing);
  });

  testWidgets('only two-handed weapons have a strike type', (tester) async {
    final saved = await open(tester, melee('pike'));
    expect(find.text('Strike Type'), findsOneWidget);

    await tester.ensureVisible(find.text('Two-handed'));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Strike Type'), findsNothing);
    await save(tester);

    expect(saved.single!.strikeType, isNull);
  });
}
