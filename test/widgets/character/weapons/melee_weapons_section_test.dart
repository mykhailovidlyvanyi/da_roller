//test/widgets/character/weapons/melee_weapons_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/widgets/character/weapons/melee_weapons_section.dart';

void main() {
  final dagger = MeleeWeapon(id: 'dagger', name: 'Dagger');
  final sword = MeleeWeapon(id: 'sword', name: 'Sword');

  Future<List<String?>> pumpSection(
    WidgetTester tester, {
    String? equippedWeaponId,
    List<MeleeWeapon>? inventoryWeapons,
    MeleeWeapon? unarmedWeapon,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final weapons = [
      ...inventoryWeapons ?? [dagger],
    ];
    final equipCalls = <String?>[];
    var equippedId = equippedWeaponId;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return MeleeWeaponsSection(
                attributes: const [],
                weapons: weapons,
                onAddWeapon: (_) {},
                onUpdateWeapon: (_) {},
                onRemoveWeapon: (weaponId) {
                  setState(() {
                    weapons.removeWhere((weapon) => weapon.id == weaponId);
                    if (equippedId == weaponId) equippedId = null;
                  });
                },
                onRoll: (_) {},
                equippedWeaponId: equippedId,
                onEquipWeapon: (weaponId) {
                  equipCalls.add(weaponId);
                  setState(() => equippedId = weaponId);
                },
                unarmedWeapon: unarmedWeapon ?? EquipmentCatalog.fist,
              );
            },
          ),
        ),
      ),
    );

    return equipCalls;
  }

  RadioGroup<String> radioGroup(WidgetTester tester) =>
      tester.widget<RadioGroup<String>>(find.byType(RadioGroup<String>));

  testWidgets('shows the Fist first, equipped when nothing else is', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(find.text('Fist'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Fist')).dy,
      lessThan(tester.getTopLeft(find.text('Dagger')).dy),
    );
    expect(radioGroup(tester).groupValue, EquipmentCatalog.fistId);
  });

  testWidgets('shows the Fist last when another weapon is equipped', (
    tester,
  ) async {
    await pumpSection(tester, equippedWeaponId: 'dagger');

    expect(
      tester.getTopLeft(find.text('Fist')).dy,
      greaterThan(tester.getTopLeft(find.text('Dagger')).dy),
    );
  });

  testWidgets('the Fist cannot be removed', (tester) async {
    await pumpSection(tester);

    expect(find.byTooltip('Remove weapon'), findsOneWidget);
  });

  testWidgets('choosing the Fist unequips the other weapon', (tester) async {
    final equipCalls = await pumpSection(tester, equippedWeaponId: 'dagger');

    expect(radioGroup(tester).groupValue, 'dagger');

    await tester.tap(find.byType(Radio<String>).last);
    await tester.pump();

    expect(equipCalls, [null]);
    expect(radioGroup(tester).groupValue, EquipmentCatalog.fistId);
  });

  testWidgets('removing the equipped weapon equips the Fist', (tester) async {
    await pumpSection(tester, equippedWeaponId: 'dagger');

    await tester.tap(find.byTooltip('Remove weapon'));
    await tester.pump();

    expect(find.text('Dagger'), findsNothing);
    expect(radioGroup(tester).groupValue, EquipmentCatalog.fistId);
  });

  double topOf(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  IconButton attackButtonOf(WidgetTester tester, String name) {
    final row = find
        .ancestor(of: find.text(name), matching: find.byType(Row))
        .first;

    return tester.widget<IconButton>(
      find.descendant(
        of: row,
        matching: find.widgetWithIcon(IconButton, Icons.sports_martial_arts),
      ),
    );
  }

  testWidgets('shows the Improvised Weapon after the equipped weapon', (
    tester,
  ) async {
    await pumpSection(
      tester,
      equippedWeaponId: 'sword',
      inventoryWeapons: [dagger, sword],
    );

    expect(
      topOf(tester, 'Sword'),
      lessThan(topOf(tester, 'Improvised Weapon')),
    );
    expect(
      topOf(tester, 'Improvised Weapon'),
      lessThan(topOf(tester, 'Dagger')),
    );
  });

  testWidgets('shows the Improvised Weapon after the equipped Fist', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(topOf(tester, 'Fist'), lessThan(topOf(tester, 'Improvised Weapon')));
    expect(
      topOf(tester, 'Improvised Weapon'),
      lessThan(topOf(tester, 'Dagger')),
    );
  });

  testWidgets('the Improvised Weapon can always attack and is never equipped', (
    tester,
  ) async {
    await pumpSection(tester, equippedWeaponId: 'dagger');

    expect(attackButtonOf(tester, 'Improvised Weapon').onPressed, isNotNull);
    expect(attackButtonOf(tester, 'Dagger').onPressed, isNotNull);
    expect(attackButtonOf(tester, 'Fist').onPressed, isNull);
    expect(find.byType(Radio<String>), findsNWidgets(2));
  });

  testWidgets('shows the Gauntlet in place of the Fist', (tester) async {
    final equipCalls = await pumpSection(
      tester,
      equippedWeaponId: 'dagger',
      unarmedWeapon: EquipmentCatalog.plateGauntlet,
    );

    expect(find.text('Gauntlet'), findsOneWidget);
    expect(find.text('Fist'), findsNothing);

    await tester.tap(find.byType(Radio<String>).last);
    await tester.pump();

    expect(equipCalls, [null]);
    expect(radioGroup(tester).groupValue, EquipmentCatalog.plateGauntletId);
  });
}
