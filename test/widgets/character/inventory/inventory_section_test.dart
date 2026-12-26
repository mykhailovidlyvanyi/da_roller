//test/widgets/character/inventory/inventory_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/armor_type.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/widgets/character/inventory/inventory_section.dart';

void main() {
  final leather = Armor(
    id: 'leather',
    name: 'Test Leather',
    armorRating: 3,
    armorPenalty: 0,
    cost: 25,
    type: ArmorType.leather,
  );
  final mail = Armor(
    id: 'mail',
    name: 'Test Mail',
    armorRating: 5,
    armorPenalty: 2,
    cost: 10520,
  );
  final buckler = Shield(
    id: 'buckler',
    name: 'Test Buckler',
    defenseBonus: 1,
    cost: 10,
  );

  late CharacterInventory inventory;
  late CharacterEquipment equipment;
  late CharacterMoney money;

  setUp(() {
    inventory = CharacterInventory(
      meleeWeapons: const [],
      armors: [leather, mail],
      shields: [buckler],
    );
    equipment = const CharacterEquipment(
      equippedArmorId: 'mail',
      equippedShieldId: 'buckler',
    );
    money = CharacterMoney(totalCopperCoins: 1000);
  });

  Future<void> pumpSection(
    WidgetTester tester, {
    bool showMageWeapon = false,
    bool showArmorStrain = false,
    int strength = 1,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: InventorySection(
                  showMageWeapon: showMageWeapon,
                  showArmorStrain: showArmorStrain,
                  inventory: inventory,
                  equipment: equipment,
                  money: money,
                  onMoneyChanged: (updated) => setState(() => money = updated),
                  strength: strength,
                  onAddMeleeWeapon: (weapon) => setState(() {
                    inventory = inventory.copyWith(
                      meleeWeapons: [...inventory.meleeWeapons, weapon],
                    );
                  }),
                  onAddRangedWeapon: (_) {},
                  onUpdateMeleeWeapon: (updated) => setState(() {
                    inventory = inventory.copyWith(
                      meleeWeapons: inventory.meleeWeapons
                          .map(
                            (weapon) =>
                                weapon.id == updated.id ? updated : weapon,
                          )
                          .toList(),
                    );
                  }),
                  onUpdateRangedWeapon: (_) {},
                  onRemoveMeleeWeapon: (_) {},
                  onRemoveRangedWeapon: (_) {},
                  onAmmunitionStorageChanged: (storage) => setState(() {
                    inventory = inventory.copyWith(ammunitionStorage: storage);
                  }),
                  onAddMiscellaneousItem: (item) => setState(() {
                    inventory = inventory.copyWith(
                      miscellaneousItems: [
                        ...inventory.miscellaneousItems,
                        item,
                      ],
                    );
                  }),
                  onUpdateMiscellaneousItem: (_) {},
                  onRemoveMiscellaneousItem: (_) {},
                  onEquipMeleeWeapon: (_) {},
                  onEquipBow: (_) {},
                  onEquipThrownWeapon: (_) {},
                  onEquipAmmunition: (_) {},
                  onEquipArmor: (id) => setState(() {
                    equipment = equipment.copyWith(
                      equippedArmorId: id,
                      clearEquippedArmorId: id == null,
                    );
                  }),
                  onEquipShield: (id) => setState(() {
                    equipment = equipment.copyWith(
                      equippedShieldId: id,
                      clearEquippedShieldId: id == null,
                    );
                  }),
                  onAddArmor: (armor) => setState(() {
                    inventory = inventory.copyWith(
                      armors: [...inventory.armors, armor],
                    );
                  }),
                  onAddShield: (shield) => setState(() {
                    inventory = inventory.copyWith(
                      shields: [...inventory.shields, shield],
                    );
                  }),
                  onUpdateArmor: (updated) => setState(() {
                    inventory = inventory.copyWith(
                      armors: inventory.armors
                          .map(
                            (armor) => armor.id == updated.id ? updated : armor,
                          )
                          .toList(),
                    );
                  }),
                  onUpdateShield: (updated) => setState(() {
                    inventory = inventory.copyWith(
                      shields: inventory.shields
                          .map(
                            (shield) =>
                                shield.id == updated.id ? updated : shield,
                          )
                          .toList(),
                    );
                  }),
                  onRemoveArmor: (id) => setState(() {
                    inventory = inventory.copyWith(
                      armors: inventory.armors
                          .where((armor) => armor.id != id)
                          .toList(),
                    );
                  }),
                  onRemoveShield: (id) => setState(() {
                    inventory = inventory.copyWith(
                      shields: inventory.shields
                          .where((shield) => shield.id != id)
                          .toList(),
                    );
                  }),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder rowOf(String name) {
    return find.ancestor(of: find.text(name), matching: find.byType(Row)).first;
  }

  Finder buttonInRow(String name, String label) {
    return find.descendant(
      of: rowOf(name),
      matching: find.widgetWithText(TextButton, label),
    );
  }

  testWidgets('shows armour and shields with their type and cost', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(find.text('Test Leather'), findsOneWidget);
    expect(find.text('Test Mail'), findsOneWidget);
    expect(find.text('Test Buckler'), findsOneWidget);
    expect(
      find.descendant(
        of: rowOf('Test Leather'),
        matching: find.text('Armor (Leather)'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: rowOf('Test Mail'),
        matching: find.text('Armor (Mail)'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rowOf('Test Buckler'), matching: find.text('Shield')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: rowOf('Test Mail'),
        matching: find.text('1 GC 5 SC 20 CC'),
      ),
      findsOneWidget,
    );
    expect(find.text('No items in inventory'), findsNothing);
  });

  testWidgets(
    'lists equipped weapons, armour and shield first, then the rest',
    (tester) async {
      inventory = CharacterInventory(
        meleeWeapons: [
          MeleeWeapon(id: 'club', name: 'Test Club'),
          MeleeWeapon(id: 'sword', name: 'Test Sword'),
        ],
        rangedWeapons: [
          RangedWeapon(
            id: 'sling',
            name: 'Test Sling',
            shortRange: 10,
            longRange: 20,
            reload: ReloadAction.minorAction,
          ),
          RangedWeapon(
            id: 'bow',
            name: 'Test Bow',
            shortRange: 30,
            longRange: 60,
            reload: ReloadAction.minorAction,
          ),
        ],
        ammunitionStorage: AmmunitionStorage(
          stacks: [
            AmmunitionStack(
              id: 'stones',
              ammunition: const Ammunition(name: 'Test Stones'),
              quantity: 5,
            ),
            AmmunitionStack(
              id: 'arrows',
              ammunition: const Ammunition(name: 'Test Arrows'),
              quantity: 20,
            ),
          ],
        ),
        armors: [leather, mail],
        shields: [
          Shield(id: 'kite', name: 'Test Kite', defenseBonus: 2, cost: 20),
          buckler,
        ],
        miscellaneousItems: [MiscellaneousItem(name: 'Test Rope')],
      );
      equipment = const CharacterEquipment(
        equippedMeleeWeaponId: 'sword',
        equippedRangedWeaponId: 'bow',
        equippedAmmunitionId: 'arrows',
        equippedArmorId: 'mail',
        equippedShieldId: 'buckler',
      );

      await pumpSection(tester);

      const expectedOrder = [
        'Test Sword',
        'Test Bow',
        'Test Arrows',
        'Test Mail',
        'Test Buckler',
        'Test Club',
        'Test Sling',
        'Test Stones',
        'Test Leather',
        'Test Kite',
        'Test Rope',
      ];
      final tops = expectedOrder
          .map((name) => tester.getTopLeft(find.text(name)).dy)
          .toList();

      for (var i = 1; i < tops.length; i++) {
        expect(
          tops[i],
          greaterThan(tops[i - 1]),
          reason: '${expectedOrder[i]} should be below ${expectedOrder[i - 1]}',
        );
      }
    },
  );

  testWidgets('equipping another armour replaces the equipped one', (
    tester,
  ) async {
    await pumpSection(tester);

    await tester.tap(buttonInRow('Test Leather', 'Equip'));
    await tester.pumpAndSettle();

    expect(equipment.equippedArmorId, 'leather');
    expect(buttonInRow('Test Leather', 'Unequip'), findsOneWidget);
    expect(buttonInRow('Test Mail', 'Equip'), findsOneWidget);
  });

  testWidgets('unequips the shield', (tester) async {
    await pumpSection(tester);

    await tester.tap(buttonInRow('Test Buckler', 'Unequip'));
    await tester.pumpAndSettle();

    expect(equipment.equippedShieldId, isNull);
    expect(buttonInRow('Test Buckler', 'Equip'), findsOneWidget);
  });

  testWidgets('deletes armour and shields', (tester) async {
    await pumpSection(tester);

    await tester.tap(
      find.descendant(
        of: rowOf('Test Leather'),
        matching: find.byIcon(Icons.delete_outline),
      ),
    );
    await tester.tap(
      find.descendant(
        of: rowOf('Test Buckler'),
        matching: find.byIcon(Icons.delete_outline),
      ),
    );
    await tester.pumpAndSettle();

    expect(inventory.armors.map((armor) => armor.id), ['mail']);
    expect(inventory.shields, isEmpty);
  });

  Finder fieldLabelled(String label) {
    return find.widgetWithText(TextFormField, label);
  }

  testWidgets('edits armour from its name', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.text('Test Mail'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Armor'), findsOneWidget);

    await tester.enterText(fieldLabelled('Name'), 'Dented Mail');
    await tester.enterText(fieldLabelled('Armor rating'), '4');
    await tester.enterText(fieldLabelled('Armor penalty'), '-3');
    expect(find.widgetWithText(TextFormField, '1'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '5'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '20'), findsOneWidget);

    await tester.enterText(fieldLabelled('GC'), '');
    await tester.enterText(fieldLabelled('SC'), '1');
    await tester.enterText(fieldLabelled('CC'), '100');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final edited = inventory.armors.firstWhere((armor) => armor.id == 'mail');
    expect(edited.name, 'Dented Mail');
    expect(edited.armorRating, 4);
    expect(edited.armorPenalty, -3);
    expect(edited.cost, 200);
    expect(
      find.descendant(of: rowOf('Dented Mail'), matching: find.text('2 SC')),
      findsOneWidget,
    );
    expect(find.text('Dented Mail'), findsOneWidget);
    expect(equipment.equippedArmorId, 'mail');
  });

  Future<void> chooseArmorType(WidgetTester tester, String type) async {
    final dropdown = find.byKey(const ValueKey('armor_type'));
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(type).last);
    await tester.pumpAndSettle();
  }

  testWidgets('sets the armour type in the editor', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.text('Test Mail'));
    await tester.pumpAndSettle();
    await chooseArmorType(tester, 'Plate');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final edited = inventory.armors.firstWhere((armor) => armor.id == 'mail');
    expect(edited.type, ArmorType.plate);
  });

  testWidgets('marks a melee weapon as a Mage Weapon in the editor', (
    tester,
  ) async {
    inventory = inventory.copyWith(
      meleeWeapons: [MeleeWeapon(id: 'club', name: 'Test Club')],
    );
    await pumpSection(tester, showMageWeapon: true);

    await tester.tap(find.text('Test Club'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Mage Weapon'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final edited = inventory.meleeWeapons.firstWhere(
      (weapon) => weapon.id == 'club',
    );
    expect(edited.isMageWeapon, isTrue);
  });

  testWidgets('hides the Mage Weapon toggle from non-Mages and keeps the '
      'flag', (tester) async {
    inventory = inventory.copyWith(
      meleeWeapons: [
        MeleeWeapon(id: 'staff', name: 'Test Staff', isMageWeapon: true),
      ],
    );
    await pumpSection(tester);

    await tester.tap(find.text('Test Staff'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(CheckboxListTile, 'Two-handed'), findsOneWidget);
    expect(find.widgetWithText(CheckboxListTile, 'Mage Weapon'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final edited = inventory.meleeWeapons.firstWhere(
      (weapon) => weapon.id == 'staff',
    );
    expect(edited.isMageWeapon, isTrue);
  });

  testWidgets('edits a shield from its name', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.text('Test Buckler'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Shield'), findsOneWidget);

    await tester.enterText(fieldLabelled('Defense bonus'), '2');
    await tester.enterText(fieldLabelled('Details'), 'Painted blue');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final edited = inventory.shields.single;
    expect(edited.name, 'Test Buckler');
    expect(edited.defenseBonus, 2);
    expect(edited.details, 'Painted blue');
  });

  testWidgets('keeps armour unchanged when editing is cancelled', (
    tester,
  ) async {
    await pumpSection(tester);

    await tester.tap(find.text('Test Leather'));
    await tester.pumpAndSettle();
    await tester.enterText(fieldLabelled('Armor rating'), '9');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(inventory.armors.first.armorRating, 3);
  });

  Future<void> openCatalog(WidgetTester tester, String type) async {
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text(type)),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the editor of a new custom item of [type].
  Future<void> chooseItemType(WidgetTester tester, String type) async {
    await openCatalog(tester, type);
    await tester.tap(find.byKey(const ValueKey('catalog-create-custom')));
    await tester.pumpAndSettle();
  }

  Future<void> pickFromCatalog(WidgetTester tester, String name) async {
    final item = find
        .descendant(of: find.byType(ListView), matching: find.text(name))
        .first;
    await tester.scrollUntilVisible(
      item,
      100,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  Future<void> enterPayment(
    WidgetTester tester, {
    String? sc,
    String? cc,
  }) async {
    await tester.tap(find.byKey(const ValueKey('catalog-pay')));
    await tester.pumpAndSettle();
    if (sc != null) await tester.enterText(fieldLabelled('SC'), sc);
    if (cc != null) await tester.enterText(fieldLabelled('CC'), cc);
    await tester.pump();
  }

  final addButton = find.byKey(const ValueKey('catalog-add'));

  testWidgets('adds catalog armour for free without touching the purse', (
    tester,
  ) async {
    await pumpSection(tester);

    await openCatalog(tester, 'Armor');
    await pickFromCatalog(tester, 'Light Leather Armour');
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    final added = inventory.armors.last;
    expect(inventory.armors, hasLength(3));
    expect(added.catalogId, 'light_leather_armour');
    expect(added.armorRating, 3);
    expect(added.cost, 0);
    expect(money.totalCopperCoins, 1000);
  });

  testWidgets('the armour catalog shows strain only to Mages', (tester) async {
    await pumpSection(tester);
    await openCatalog(tester, 'Armor');

    expect(find.text('Leather • AR 3 • Penalty 0'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await pumpSection(tester, showArmorStrain: true);
    await openCatalog(tester, 'Armor');

    expect(find.text('Leather • AR 3 • Penalty 0 • Strain 1'), findsOneWidget);
    expect(find.text('Plate • AR 10 • Penalty -5 • Strain 6'), findsOneWidget);
  });

  testWidgets('pays the amount the player entered for a catalog item', (
    tester,
  ) async {
    await pumpSection(tester);

    await openCatalog(tester, 'Shield');
    await pickFromCatalog(tester, 'Medium Shield');
    await enterPayment(tester, sc: '2', cc: '50');

    expect(find.text('Left after payment: 7 SC 50 CC'), findsOneWidget);

    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(inventory.shields.last.catalogId, 'medium_shield');
    expect(inventory.shields.last.cost, 250);
    expect(money.totalCopperCoins, 750);
  });

  testWidgets('does not add a catalog item the purse cannot pay for', (
    tester,
  ) async {
    await pumpSection(tester);

    await openCatalog(tester, 'Shield');
    await pickFromCatalog(tester, 'Heavy Shield');
    await enterPayment(tester, sc: '11');

    expect(find.text('Insufficient funds.'), findsOneWidget);
    expect(tester.widget<TextButton>(addButton).onPressed, isNull);
  });

  testWidgets('finds catalog items by name', (tester) async {
    await pumpSection(tester);

    await openCatalog(tester, 'Shield');
    await tester.enterText(
      find.byKey(const ValueKey('catalog-search')),
      'heavy',
    );
    await tester.pump();

    expect(find.text('Heavy Shield'), findsOneWidget);
    expect(find.text('Light Shield'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('catalog-search')), 'zzz');
    await tester.pump();

    expect(find.text('Nothing found'), findsOneWidget);
  });

  testWidgets('warns about catalog weapons that need more Strength', (
    tester,
  ) async {
    await pumpSection(tester, strength: 0);

    await openCatalog(tester, 'Melee Weapon');
    await tester.enterText(
      find.byKey(const ValueKey('catalog-search')),
      'maul',
    );
    await tester.pump();

    expect(
      find.byTooltip('Not enough Strength for this weapon'),
      findsOneWidget,
    );
  });

  testWidgets('adds catalog arrows to the arrows already carried', (
    tester,
  ) async {
    inventory = inventory.copyWith(
      ammunitionStorage: AmmunitionStorage(
        stacks: [
          AmmunitionStack(
            id: 'quiver',
            ammunition: const Ammunition(catalogId: 'arrows', name: 'Arrows'),
            quantity: 5,
          ),
        ],
      ),
    );
    await pumpSection(tester);

    await openCatalog(tester, 'Ammunition');
    await pickFromCatalog(tester, 'Arrows');

    expect(find.byKey(const ValueKey('catalog-quantity')), findsOneWidget);
    expect(find.text('20'), findsOneWidget);

    await tester.tap(addButton);
    await tester.pumpAndSettle();

    final stacks = inventory.ammunitionStorage.stacks;
    expect(stacks, hasLength(1));
    expect(stacks.single.id, 'quiver');
    expect(stacks.single.quantity, 25);
  });

  testWidgets('an editor of ammunition leaves the shots made meanwhile', (
    tester,
  ) async {
    AmmunitionStack arrows(int quantity) => AmmunitionStack(
      id: 'quiver',
      ammunition: const Ammunition(name: 'Test Arrows'),
      quantity: quantity,
    );
    void carry(int quantity) => inventory = inventory.copyWith(
      ammunitionStorage: AmmunitionStorage(stacks: [arrows(quantity)]),
    );
    carry(5);
    await pumpSection(tester);

    await tester.tap(find.text('Test Arrows'));
    await tester.pumpAndSettle();
    // The turn is taken back, and its shot with it.
    carry(6);
    await pumpSection(tester);
    await tester.enterText(fieldLabelled('Name'), 'Fire Arrows');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final stack = inventory.ammunitionStorage.stacks.single;
    expect((stack.ammunition.name, stack.quantity), ('Fire Arrows', 6));
  });

  testWidgets('edits a catalog item before adding it', (tester) async {
    await pumpSection(tester);

    await openCatalog(tester, 'Armor');
    await pickFromCatalog(tester, 'Light Leather Armour');
    await tester.tap(find.byKey(const ValueKey('catalog-edit-first')));
    await tester.pumpAndSettle();

    await tester.enterText(fieldLabelled('Armor rating'), '4');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(inventory.armors, hasLength(3));
    expect(inventory.armors.last.armorRating, 4);
  });

  testWidgets('adds armour through Add Item', (tester) async {
    await pumpSection(tester, showArmorStrain: true);

    await chooseItemType(tester, 'Armor');

    expect(find.text('Add Armor'), findsOneWidget);

    await tester.enterText(fieldLabelled('Name'), 'Test Plate');
    await tester.enterText(fieldLabelled('Armor rating'), '7');
    await tester.enterText(fieldLabelled('Armor penalty'), '4');
    await tester.enterText(fieldLabelled('Armor strain'), '5');
    await tester.enterText(fieldLabelled('GC'), '2');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final added = inventory.armors.last;
    expect(inventory.armors, hasLength(3));
    expect(added.name, 'Test Plate');
    expect(added.armorRating, 7);
    expect(added.armorPenalty, 4);
    expect(added.strain, 5);
    expect(added.cost, 20000);
    expect(
      find.descendant(
        of: rowOf('Test Plate'),
        matching: find.text('Armor (Mail)'),
      ),
      findsOneWidget,
    );
    expect(equipment.equippedArmorId, 'mail');
  });

  testWidgets('armour strain is asked only of Mages', (tester) async {
    await pumpSection(tester);

    await chooseItemType(tester, 'Armor');

    expect(find.text('Add Armor'), findsOneWidget);
    expect(find.text('Armor strain'), findsNothing);
  });

  testWidgets('adds plate armour through Add Item', (tester) async {
    await pumpSection(tester);

    await chooseItemType(tester, 'Armor');

    await tester.enterText(fieldLabelled('Name'), 'Test Plate');
    await tester.enterText(fieldLabelled('Armor rating'), '8');
    await tester.enterText(fieldLabelled('Armor penalty'), '-4');
    await chooseArmorType(tester, 'Plate');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(inventory.armors.last.name, 'Test Plate');
    expect(inventory.armors.last.type, ArmorType.plate);
  });

  testWidgets('adds a shield through Add Item', (tester) async {
    await pumpSection(tester);

    await chooseItemType(tester, 'Shield');

    expect(find.text('Add Shield'), findsOneWidget);

    await tester.enterText(fieldLabelled('Name'), 'Test Kite Shield');
    await tester.enterText(fieldLabelled('Defense bonus'), '2');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final added = inventory.shields.last;
    expect(inventory.shields, hasLength(2));
    expect(added.name, 'Test Kite Shield');
    expect(added.defenseBonus, 2);
    expect(added.cost, 0);
    expect(
      find.descendant(
        of: rowOf('Test Kite Shield'),
        matching: find.text('Shield'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('requires armour rating and penalty for new armour', (
    tester,
  ) async {
    await pumpSection(tester);

    await chooseItemType(tester, 'Armor');
    await tester.enterText(fieldLabelled('Name'), 'Test Plate');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Add Armor'), findsOneWidget);
    expect(inventory.armors, hasLength(2));
  });

  final typeFilterButton = find.byKey(const ValueKey('inventory-type-filter'));

  Finder filterOption(String key) =>
      find.byKey(ValueKey('inventory-filter-$key'));

  Future<void> selectType(WidgetTester tester, String key) async {
    await tester.tap(typeFilterButton);
    await tester.pumpAndSettle();
    await tester.tap(filterOption(key));
    await tester.pumpAndSettle();
  }

  testWidgets('type header opens and closes the filter list', (tester) async {
    await pumpSection(tester);

    expect(find.text('Type: All'), findsOneWidget);
    expect(
      find.descendant(
        of: typeFilterButton,
        matching: find.byIcon(Icons.arrow_drop_down),
      ),
      findsOneWidget,
    );

    await tester.tap(typeFilterButton);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: typeFilterButton,
        matching: find.byIcon(Icons.arrow_drop_up),
      ),
      findsOneWidget,
    );
    expect(filterOption('all'), findsOneWidget);
    expect(filterOption('armor'), findsOneWidget);
    expect(filterOption('shield'), findsOneWidget);
    expect(filterOption('meleeWeapon'), findsNothing);
    expect(filterOption('miscellaneous'), findsNothing);

    await tester.tap(typeFilterButton);
    await tester.pumpAndSettle();

    expect(filterOption('all'), findsNothing);
    expect(
      find.descendant(
        of: typeFilterButton,
        matching: find.byIcon(Icons.arrow_drop_down),
      ),
      findsOneWidget,
    );
  });

  testWidgets('filters inventory items by type', (tester) async {
    inventory = inventory.copyWith(
      meleeWeapons: [MeleeWeapon(id: 'club', name: 'Test Club')],
      miscellaneousItems: [MiscellaneousItem(name: 'Test Rope')],
    );
    await pumpSection(tester);

    await selectType(tester, 'armor');

    expect(find.text('Type: Armor'), findsOneWidget);
    expect(find.text('Test Leather'), findsOneWidget);
    expect(find.text('Test Mail'), findsOneWidget);
    expect(find.text('Test Buckler'), findsNothing);
    expect(find.text('Test Club'), findsNothing);
    expect(find.text('Test Rope'), findsNothing);

    await selectType(tester, 'miscellaneous');

    expect(find.text('Type: Miscellaneous'), findsOneWidget);
    expect(find.text('Test Rope'), findsOneWidget);
    expect(find.text('Test Mail'), findsNothing);

    await selectType(tester, 'all');

    expect(find.text('Type: All'), findsOneWidget);
    for (final name in [
      'Test Leather',
      'Test Mail',
      'Test Buckler',
      'Test Club',
      'Test Rope',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('shows all items again when the filtered type runs out', (
    tester,
  ) async {
    inventory = inventory.copyWith(
      miscellaneousItems: [MiscellaneousItem(name: 'Test Rope')],
    );
    await pumpSection(tester);

    await selectType(tester, 'shield');
    expect(find.text('Test Mail'), findsNothing);

    await tester.tap(
      find.descendant(
        of: rowOf('Test Buckler'),
        matching: find.byIcon(Icons.delete_outline),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Type: All'), findsOneWidget);
    expect(find.text('Test Mail'), findsOneWidget);
    expect(find.text('Test Rope'), findsOneWidget);
  });
}
