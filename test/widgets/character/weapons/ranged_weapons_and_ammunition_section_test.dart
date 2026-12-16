//test/widgets/character/weapons/ranged_weapons_and_ammunition_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/widgets/character/common/fold_toggle.dart';
import 'package:da_roller/widgets/character/weapons/ammunition_storage_section.dart';
import 'package:da_roller/widgets/character/weapons/ranged_weapons_and_ammunition_section.dart';

void main() {
  Future<void> pumpSection(WidgetTester tester, {required double width}) async {
    tester.view.physicalSize = Size(width, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Foldable(
              builder: (context, expanded, toggle) =>
                  RangedWeaponsAndAmmunitionSection(
                    attributes: const [],
                    onRoll: (_) {},
                    storage: const AmmunitionStorage(),
                    onStorageChanged: (_) {},
                    weapons: const [],
                    onAddWeapon: (_) {},
                    onUpdateWeapon: (_) {},
                    onRemoveWeapon: (_) {},
                    equippedWeaponId: null,
                    onEquipWeapon: (_) {},
                    weaponInHandsId: null,
                    equippedAmmunitionId: null,
                    onEquipAmmunition: (_) {},
                    onRangedAttack: (_) {},
                    expanded: expanded,
                    onToggleExpanded: toggle,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  for (final width in [1200.0, 600.0]) {
    testWidgets('the arrow folds the weapons and the ammunition at $width', (
      tester,
    ) async {
      await pumpSection(tester, width: width);

      expect(find.text('No ranged weapons added'), findsOneWidget);
      expect(find.text('RELOAD'), findsOneWidget);
      expect(find.byType(AmmunitionStorageSection), findsOneWidget);

      await tester.tap(find.byIcon(Icons.keyboard_arrow_up));
      await tester.pump();
      expect(find.text('RANGED WEAPONS'), findsOneWidget);
      expect(find.text('No ranged weapons added'), findsNothing);
      expect(find.text('Add Weapon'), findsNothing);
      expect(find.text('RELOAD'), findsNothing);
      // Folded, the title moves to the left edge of the table.
      expect(
        tester.getTopLeft(find.text('RANGED WEAPONS')).dx,
        tester.getTopLeft(find.byType(FoldedTableHeader)).dx + 16,
      );
      expect(find.byType(AmmunitionStorageSection), findsNothing);

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
      await tester.pump();
      expect(find.text('No ranged weapons added'), findsOneWidget);
      expect(find.byType(AmmunitionStorageSection), findsOneWidget);
    });
  }
}
