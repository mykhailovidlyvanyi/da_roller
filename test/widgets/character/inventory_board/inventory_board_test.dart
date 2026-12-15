import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/services/equipment_slot_service.dart';
import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/widgets/character/inventory_board/equipment_slot_tile.dart';
import 'package:da_roller/widgets/character/inventory_board/inventory_board.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  MeleeWeapon melee(String name) =>
      EquipmentCatalog.meleeWeapons.firstWhere((w) => w.name == name);
  RangedWeapon ranged(String name) =>
      EquipmentCatalog.rangedWeapons.firstWhere((w) => w.name == name);

  final sword = melee('Longsword');
  final dagger = melee('Dagger');
  final crossbow = ranged('Crossbow');

  final hero = Character(
    level: 1,
    info: const CharacterInfo(characterClassId: 'warrior'),
    inventory: CharacterInventory(
      meleeWeapons: [sword, dagger],
      rangedWeapons: [crossbow],
    ),
  );
  final armed = EquipmentSlotService.equip(hero, EquipmentSlot.mainHand, sword);

  final table = find.byKey(const ValueKey('inventory-board-table'));
  Finder slot(EquipmentSlot slot) =>
      find.byKey(ValueKey('equipment-slot-${slot.name}'));
  Finder inTable(String text) =>
      find.descendant(of: table, matching: find.text(text));
  EquipmentSlotTile tile(WidgetTester tester, EquipmentSlot of) =>
      tester.widget(
        find.descendant(of: slot(of), matching: find.byType(EquipmentSlotTile)),
      );

  // Shows the sheet of [initial]. Returns the character as last changed.
  Future<Character Function()> pump(
    WidgetTester tester,
    Character initial, {
    TargetPlatform platform = TargetPlatform.macOS,
    double width = 1600,
    double height = 5000,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var latest = initial;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CharacterController(
              character: latest,
              onCharacterChanged: (changed) => setState(() => latest = changed),
              onRoll: (_) async => null,
            ),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.byType(InventoryBoard));
    await tester.pumpAndSettle();

    return () => latest;
  }

  // Picks up [from] and holds it over [to].
  Future<TestGesture> drag(
    WidgetTester tester,
    Finder from,
    Finder to, {
    Duration hold = Duration.zero,
  }) async {
    final gesture = await tester.startGesture(tester.getCenter(from));
    if (hold > Duration.zero) await tester.pump(hold);
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveTo(tester.getCenter(to));
    await tester.pump();
    return gesture;
  }

  Future<void> drop(WidgetTester tester, TestGesture gesture) async {
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('an equipped item is on the hero and not in the table', (
    tester,
  ) async {
    await pump(tester, armed);

    expect(tile(tester, EquipmentSlot.mainHand).itemName, 'Longsword');
    expect(inTable('Longsword'), findsNothing);
    expect(inTable('Dagger'), findsOne);
  });

  testWidgets('dragging from the table equips, in place of the old item', (
    tester,
  ) async {
    final current = await pump(tester, armed);

    await drop(
      tester,
      await drag(tester, inTable('Dagger'), slot(EquipmentSlot.mainHand)),
    );

    expect(current().equipment.equippedMeleeWeaponId, dagger.id);
    expect(inTable('Longsword'), findsOne);
    expect(tile(tester, EquipmentSlot.mainHand).drop, SlotDrop.none);
  });

  testWidgets('dragging back to the table takes the item off', (tester) async {
    final current = await pump(tester, armed);

    await drop(tester, await drag(tester, slot(EquipmentSlot.mainHand), table));

    expect(current().equipment.equippedMeleeWeaponId, isNull);
    expect(inTable('Longsword'), findsOne);
  });

  testWidgets('slots show where the item goes, and why not', (tester) async {
    final current = await pump(tester, armed);

    final gesture = await drag(
      tester,
      inTable('Dagger'),
      slot(EquipmentSlot.offHand),
    );

    expect(tile(tester, EquipmentSlot.mainHand).drop, SlotDrop.accepts);
    expect(tile(tester, EquipmentSlot.armor).drop, SlotDrop.refuses);
    expect(tile(tester, EquipmentSlot.offHand).drop, SlotDrop.refuses);
    expect(
      tile(tester, EquipmentSlot.offHand).warning,
      'Needs Dual Weapon Style',
    );

    await drop(tester, gesture);

    expect(current().equipment.equippedOffHandWeaponId, isNull);
    expect(tile(tester, EquipmentSlot.offHand).drop, SlotDrop.none);
  });

  testWidgets('on a touch screen a drag starts after a long press', (
    tester,
  ) async {
    final current = await pump(tester, armed, platform: TargetPlatform.android);

    await drop(
      tester,
      await drag(
        tester,
        inTable('Dagger'),
        slot(EquipmentSlot.mainHand),
        hold: const Duration(milliseconds: 600),
      ),
    );

    expect(current().equipment.equippedMeleeWeaponId, dagger.id);
  });

  testWidgets('the button of a slot takes the item off', (tester) async {
    final current = await pump(tester, armed);

    await tester.tap(
      find.descendant(
        of: slot(EquipmentSlot.mainHand),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();

    expect(current().equipment.equippedMeleeWeaponId, isNull);
  });

  testWidgets('a tap on the set put away takes it in the hands', (
    tester,
  ) async {
    final current = await pump(
      tester,
      EquipmentSlotService.equip(armed, EquipmentSlot.bow, crossbow),
    );
    expect(tile(tester, EquipmentSlot.bow).isActive, isFalse);

    await tester.tap(slot(EquipmentSlot.bow));
    await tester.pumpAndSettle();

    expect(current().isBowInHands, isTrue);
    expect(tile(tester, EquipmentSlot.mainHand).isActive, isFalse);

    await tester.tap(slot(EquipmentSlot.mainHand));
    await tester.pumpAndSettle();

    expect(current().isBowInHands, isFalse);
  });

  testWidgets('the round arrows switch the sets back and forth', (
    tester,
  ) async {
    final current = await pump(
      tester,
      EquipmentSlotService.equip(armed, EquipmentSlot.bow, crossbow),
    );
    final button = find.byKey(const ValueKey('switch-weapon-set'));

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(current().isBowInHands, isTrue);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(current().isBowInHands, isFalse);
  });

  testWidgets('without a bow there is nothing to switch', (tester) async {
    await pump(tester, armed);

    expect(find.byKey(const ValueKey('switch-weapon-set')), findsNothing);
  });

  testWidgets('the sets change places, and a slot still takes items behind '
      'the shoulders', (tester) async {
    final current = await pump(
      tester,
      EquipmentSlotService.equip(armed, EquipmentSlot.bow, crossbow),
    );
    // On the board, which the actions above it may move.
    Offset place(EquipmentSlot of) =>
        tester.getTopLeft(slot(of)) -
        tester.getTopLeft(find.byType(InventoryBoard));
    final mainHand = place(EquipmentSlot.mainHand);
    final offHand = place(EquipmentSlot.offHand);
    final bow = place(EquipmentSlot.bow);
    final ammunition = place(EquipmentSlot.ammunition);

    await tester.tap(slot(EquipmentSlot.bow));
    await tester.pumpAndSettle();

    expect(place(EquipmentSlot.bow), mainHand);
    expect(place(EquipmentSlot.ammunition), offHand);
    expect(place(EquipmentSlot.mainHand), bow);
    expect(place(EquipmentSlot.offHand), ammunition);

    await drop(
      tester,
      await drag(tester, inTable('Dagger'), slot(EquipmentSlot.mainHand)),
    );

    expect(current().equipment.equippedMeleeWeaponId, dagger.id);
    expect(current().isBowInHands, isTrue);
  });

  testWidgets('the board stays in place when the actions above it change', (
    tester,
  ) async {
    await pump(
      tester,
      EquipmentSlotService.equip(armed, EquipmentSlot.bow, crossbow),
      height: 700,
    );
    final board = find.byType(InventoryBoard);
    final actions = find.byKey(const ValueKey('section_actions'));
    final top = tester.getTopLeft(board).dy;
    final actionsHeight = tester.getSize(actions).height;

    await tester.tap(slot(EquipmentSlot.bow));
    await tester.pumpAndSettle();

    expect(tester.getSize(actions).height, isNot(actionsHeight));
    expect(tester.getTopLeft(board).dy, moreOrLessEquals(top));
  });

  testWidgets('a two-handed weapon fills both hands', (tester) async {
    final twoHanded = EquipmentCatalog.meleeWeapons.firstWhere(
      (w) => w.isTwoHanded,
    );
    await pump(
      tester,
      EquipmentSlotService.equip(
        hero.copyWith(
          inventory: hero.inventory.copyWith(meleeWeapons: [twoHanded]),
        ),
        EquipmentSlot.mainHand,
        twoHanded,
      ),
    );

    expect(
      tile(tester, EquipmentSlot.offHand).itemName,
      tile(tester, EquipmentSlot.mainHand).itemName,
    );
    expect(tile(tester, EquipmentSlot.mainHand).label, 'Both hands');
    expect(tile(tester, EquipmentSlot.offHand).label, 'Both hands');
  });

  testWidgets('the table is beside the hero, or under on a narrow sheet', (
    tester,
  ) async {
    await pump(tester, armed);
    final hand = slot(EquipmentSlot.offHand);
    expect(tester.getRect(table).left, greaterThan(tester.getRect(hand).right));

    await pump(tester, armed, width: 900);
    expect(tester.getRect(table).top, greaterThan(tester.getRect(hand).bottom));
  });
}
