//test/widgets/character/weapons/melee_weapons_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/common/melee_weapon_editor.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/widgets/character/common/fold_toggle.dart';
import 'package:da_roller/widgets/character/weapons/melee_weapons_section.dart';

void main() {
  final dagger = MeleeWeapon(id: 'dagger', name: 'Dagger');
  final sword = MeleeWeapon(id: 'sword', name: 'Sword');

  Future<List<String?>> pumpSection(
    WidgetTester tester, {
    String? equippedWeaponId,
    List<MeleeWeapon>? inventoryWeapons,
    MeleeWeapon? unarmedWeapon,
    bool isMounted = false,
    RangedWeapon? rangedWeaponInHands,
    bool hasThrownWeapon = false,
    bool canAct = true,
    bool foldable = false,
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
          body: Foldable(
            builder: (context, expanded, toggle) => StatefulBuilder(
              builder: (context, setState) {
                return MeleeWeaponsSection(
                  expanded: expanded,
                  onToggleExpanded: foldable ? toggle : null,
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
                  isMounted: isMounted,
                  rangedWeaponInHands: rangedWeaponInHands,
                  hasThrownWeapon: hasThrownWeapon,
                  canAct: canAct,
                );
              },
            ),
          ),
        ),
      ),
    );

    return equipCalls;
  }

  RadioGroup<String> radioGroup(WidgetTester tester) =>
      tester.widget<RadioGroup<String>>(find.byType(RadioGroup<String>));

  testWidgets('the arrow folds and unfolds the weapon rows', (tester) async {
    await pumpSection(tester, foldable: true, equippedWeaponId: 'dagger');
    expect(find.text('ATTACK'), findsOneWidget);
    expect(find.text('Unequip'), findsOneWidget);

    expect(find.text('Dagger'), findsOneWidget);
    expect(find.text('MELEE WEAPONS'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_up));
    await tester.pump();
    expect(find.text('Dagger'), findsNothing);
    expect(find.text('Add Weapon'), findsNothing);
    expect(find.text('ATTACK'), findsNothing);
    expect(find.text('Unequip'), findsNothing);
    expect(find.text('MELEE WEAPONS'), findsOneWidget);
    // Folded, the title moves to the left edge of the table.
    expect(
      tester.getTopLeft(find.text('MELEE WEAPONS')).dx,
      tester.getTopLeft(find.byType(FoldedTableHeader)).dx + 16,
    );

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
    await tester.pump();
    expect(find.text('Dagger'), findsOneWidget);
  });

  testWidgets('shows no arrow without a fold callback', (tester) async {
    await pumpSection(tester);

    expect(find.byType(FoldToggle), findsNothing);
  });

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

  group('mounted', () {
    final greatsword = MeleeWeapon(
      id: 'greatsword',
      name: 'Greatsword',
      isTwoHanded: true,
    );
    final lance = MeleeWeapon(
      id: 'lance',
      name: 'Lance',
      weaponGroup: WeaponGroup.cavalryLances,
    );
    final longbow = RangedWeapon(
      id: 'longbow',
      name: 'Longbow',
      isTwoHanded: true,
      shortRange: 26,
      longRange: 52,
      reload: ReloadAction.minorAction,
    );

    double top(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text)).dy;

    testWidgets('mounted, a two-handed weapon becomes the first Improvised '
        'Weapon', (tester) async {
      await pumpSection(
        tester,
        inventoryWeapons: [greatsword, sword],
        equippedWeaponId: greatsword.id,
        isMounted: true,
      );

      expect(find.text('Greatsword'), findsNothing);
      expect(find.text('Improvised Weapon (Greatsword)'), findsOneWidget);
      expect(
        top(tester, 'Improvised Weapon (Greatsword)'),
        lessThan(top(tester, 'Sword')),
      );
    });

    testWidgets('getting off the mount shows the two-handed weapon again', (
      tester,
    ) async {
      await pumpSection(
        tester,
        inventoryWeapons: [greatsword, sword],
        equippedWeaponId: greatsword.id,
        isMounted: true,
      );
      await pumpSection(
        tester,
        inventoryWeapons: [greatsword, sword],
        equippedWeaponId: greatsword.id,
      );

      expect(find.text('Improvised Weapon'), findsOneWidget);
      expect(
        top(tester, 'Greatsword'),
        lessThan(top(tester, 'Improvised Weapon')),
      );
      expect(radioGroup(tester).groupValue, greatsword.id);
    });

    testWidgets('on foot, a cavalry lance becomes the first Improvised '
        'Weapon', (tester) async {
      await pumpSection(
        tester,
        inventoryWeapons: [lance, sword],
        equippedWeaponId: lance.id,
      );

      expect(find.text('Lance'), findsNothing);
      expect(
        top(tester, 'Improvised Weapon (Lance)'),
        lessThan(top(tester, 'Sword')),
      );
    });

    testWidgets('mounted, a cavalry lance is shown', (tester) async {
      await pumpSection(
        tester,
        inventoryWeapons: [lance],
        equippedWeaponId: lance.id,
        isMounted: true,
      );

      expect(top(tester, 'Lance'), lessThan(top(tester, 'Improvised Weapon')));
    });

    testWidgets('with a bow in the hands only the Improvised Weapon can be '
        'rolled', (tester) async {
      await pumpSection(
        tester,
        inventoryWeapons: [sword],
        equippedWeaponId: sword.id,
        rangedWeaponInHands: longbow,
      );

      expect(
        top(tester, 'Improvised Weapon (Longbow)'),
        lessThan(top(tester, 'Sword')),
      );
      expect(
        attackButtonOf(tester, 'Improvised Weapon (Longbow)').onPressed,
        isNotNull,
      );
      expect(attackButtonOf(tester, 'Sword').onPressed, isNull);
      expect(radioGroup(tester).groupValue, sword.id);
    });

    testWidgets('a thrown weapon takes the main hand from the Fist', (
      tester,
    ) async {
      final equipCalls = await pumpSection(
        tester,
        rangedWeaponInHands: longbow,
        hasThrownWeapon: true,
      );

      expect(radioGroup(tester).groupValue, isNull);
      expect(attackButtonOf(tester, 'Fist').onPressed, isNull);

      await tester.tap(find.byType(Radio<String>).last);
      await tester.pump();
      expect(equipCalls, [null]);
    });
  });

  testWidgets(
    'disables attack and damage rolls when the character cannot act',
    (tester) async {
      await pumpSection(tester, equippedWeaponId: 'dagger', canAct: false);

      final rollButtons = tester
          .widgetList<IconButton>(find.byType(IconButton))
          .where(
            (button) =>
                button.tooltip == 'Roll attack' ||
                button.tooltip == 'Roll damage',
          );

      expect(rollButtons, isNotEmpty);
      expect(rollButtons.every((button) => button.onPressed == null), isTrue);
    },
  );

  testWidgets('saves a light weapon, which needs Strength -1', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final weapon = EquipmentCatalog.meleeWeapons.firstWhere(
      (weapon) => weapon.minStrength == -1,
    );
    MeleeWeapon? saved;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => saved = await MeleeWeaponEditor.show(
              context,
              existingWeapon: weapon,
            ),
            child: const Text('Edit'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(saved?.minStrength, -1);
  });
}
