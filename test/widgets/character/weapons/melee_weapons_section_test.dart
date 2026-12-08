//test/widgets/character/weapons/melee_weapons_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/widgets/character/weapons/melee_weapons_section.dart';

void main() {
  final dagger = MeleeWeapon(id: 'dagger', name: 'Dagger');

  Future<List<String?>> pumpSection(
    WidgetTester tester, {
    String? equippedWeaponId,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final weapons = [dagger];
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
}
