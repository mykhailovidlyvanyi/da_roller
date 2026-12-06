//test/widgets/character/creation/steps/equipment_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/widgets/character/creation/steps/equipment_step.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';

Widget createTestWidget({
  required Character character,
  required ValueChanged<Character> onChanged,
}) {
  return MaterialApp(
    home: Scaffold(
      body: EquipmentStep(
        character: character,
        onChanged: onChanged,
        onRollStartingMoney: () {},
        isRolling: false,
      ),
    ),
  );
}

Future<Finder> findButtonInRow(
  WidgetTester tester, {
  required String rowTitle,
  required String buttonLabel,
}) async {
  final title = find.text(rowTitle);

  await tester.scrollUntilVisible(
    title,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();

  final row = find.ancestor(of: title, matching: find.byType(ListTile)).first;

  final button = find.descendant(
    of: row,
    matching: find.widgetWithText(TextButton, buttonLabel),
  );

  await tester.ensureVisible(button);
  await tester.pumpAndSettle();

  return button;
}

Future<void> tapButtonInRow(
  WidgetTester tester, {
  required String rowTitle,
  required String buttonLabel,
}) async {
  final title = find.text(rowTitle);

  await tester.scrollUntilVisible(
    title,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();

  final listTile = find.ancestor(of: title, matching: find.byType(ListTile));
  final card = find.ancestor(of: title, matching: find.byType(Card));

  final row = listTile.evaluate().isNotEmpty ? listTile.first : card.first;

  final button = find.descendant(
    of: row,
    matching: find.widgetWithText(TextButton, buttonLabel),
  );

  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> tapAmmunitionAddButton(
  WidgetTester tester, {
  required String name,
}) async {
  final scrollable = find.byType(Scrollable).first;

  await tester.scrollUntilVisible(
    find.text('Ammunition'),
    300,
    scrollable: scrollable,
  );
  await tester.pumpAndSettle();

  await tester.scrollUntilVisible(
    find.text('Available for purchase'),
    200,
    scrollable: scrollable,
  );
  await tester.pumpAndSettle();

  final ammunitionRow = find
      .ancestor(of: find.text(name).last, matching: find.byType(ListTile))
      .first;

  final addButton = find.descendant(
    of: ammunitionRow,
    matching: find.byIcon(Icons.add),
  );

  await tester.ensureVisible(addButton);
  await tester.pumpAndSettle();
  await tester.tap(addButton);
  await tester.pumpAndSettle();
}

Future<void> tapOtherEquipmentButton(
  WidgetTester tester, {
  required String categoryName,
  required String itemName,
}) async {
  final categoryTitle = find.text(categoryName);

  await tester.scrollUntilVisible(
    categoryTitle,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();

  final expansionTile = find
      .ancestor(of: categoryTitle, matching: find.byType(ExpansionTile))
      .first;

  var itemTitle = find.descendant(
    of: expansionTile,
    matching: find.text(itemName),
  );

  if (itemTitle.evaluate().isEmpty) {
    await tester.ensureVisible(categoryTitle);
    await tester.pumpAndSettle();
    await tester.tap(categoryTitle);
    await tester.pumpAndSettle();

    itemTitle = find.descendant(
      of: expansionTile,
      matching: find.text(itemName),
    );
  }

  await tester.scrollUntilVisible(
    itemTitle,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();

  final row = find
      .ancestor(of: itemTitle, matching: find.byType(ListTile))
      .first;

  final buyButton = find.descendant(
    of: row,
    matching: find.widgetWithText(TextButton, 'Buy'),
  );

  Finder button;

  if (buyButton.evaluate().isNotEmpty) {
    button = buyButton;
  } else {
    final addIcon = find.descendant(of: row, matching: find.byIcon(Icons.add));

    button = find
        .ancestor(of: addIcon, matching: find.byType(IconButton))
        .first;
  }

  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  group('EquipmentStep', () {
    testWidgets('displays common starting equipment', (tester) async {
      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(info: const CharacterInfo(characterClassId: 'warrior')),
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      for (final itemName in ['Backpack', "Traveller's Clothes", 'Waterskin']) {
        await tester.scrollUntilVisible(
          find.text(itemName),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        expect(find.text(itemName), findsOneWidget);
      }
    });

    testWidgets('adds and equips a free melee weapon', (tester) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'rogue'),
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapButtonInRow(tester, rowTitle: 'Dagger', buttonLabel: 'Add free');

      expect(updatedCharacter, isNotNull);

      final addedWeapon = updatedCharacter!.inventory.meleeWeapons.firstWhere(
        (weapon) => weapon.name == 'Dagger',
      );

      expect(updatedCharacter!.equipment.equippedMeleeWeaponId, addedWeapon.id);
    });

    testWidgets('adds 20 arrows and equips them with Shortbow', (tester) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'rogue'),
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapButtonInRow(
        tester,
        rowTitle: 'Shortbow',
        buttonLabel: 'Add free',
      );

      expect(updatedCharacter, isNotNull);

      final addedWeapon = updatedCharacter!.inventory.rangedWeapons.firstWhere(
        (weapon) => weapon.name == 'Shortbow',
      );

      final arrows = updatedCharacter!.inventory.ammunitionStorage.stacks
          .firstWhere((stack) => stack.ammunition.name == 'Arrows');

      expect(
        updatedCharacter!.equipment.equippedRangedWeaponId,
        addedWeapon.id,
      );
      expect(arrows.quantity, 20);
      expect(updatedCharacter!.equipment.equippedAmmunitionId, arrows.id);
    });

    testWidgets('starting money roll button is enabled before the roll', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(character: Character(), onChanged: (_) {}),
      );

      expect(find.byTooltip('Roll starting money'), findsOneWidget);
    });

    testWidgets(
      'keeps the starting money roll button disabled after the roll',
      (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            character: Character(
              money: CharacterMoney(totalCopperCoins: 1000),
              startingMoneyRoll: 10,
            ),
            onChanged: (_) {},
          ),
        );

        final button = tester.widget<DiceRollButton>(
          find.byType(DiceRollButton),
        );

        expect(button.isRolled, isTrue);
        expect(find.byTooltip('Starting money already rolled'), findsOneWidget);
      },
    );

    testWidgets('keeps the roll button disabled when money runs out', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: Character(money: CharacterMoney(), startingMoneyRoll: 10),
          onChanged: (_) {},
        ),
      );

      final button = tester.widget<DiceRollButton>(find.byType(DiceRollButton));

      expect(button.isRolled, isTrue);
    });

    testWidgets('buys armour, equips it and deducts money', (tester) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'warrior'),
        money: CharacterMoney(totalCopperCoins: 10000),
        startingMoneyRoll: 10,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapButtonInRow(
        tester,
        rowTitle: 'Light Mail Armour',
        buttonLabel: 'Buy',
      );

      expect(updatedCharacter, isNotNull);

      final purchasedArmor = updatedCharacter!.inventory.armors.firstWhere(
        (armor) => armor.name == 'Light Mail Armour',
      );

      expect(updatedCharacter!.equipment.equippedArmorId, purchasedArmor.id);
      expect(updatedCharacter!.money.totalCopperCoins, 5000);
    });

    testWidgets('buys shield, equips it and deducts money', (tester) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'warrior'),
        money: CharacterMoney(totalCopperCoins: 10000),
        startingMoneyRoll: 10,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapButtonInRow(
        tester,
        rowTitle: 'Medium Shield',
        buttonLabel: 'Buy',
      );

      expect(updatedCharacter, isNotNull);

      final purchasedShield = updatedCharacter!.inventory.shields.firstWhere(
        (shield) => shield.name == 'Medium Shield',
      );

      expect(updatedCharacter!.equipment.equippedShieldId, purchasedShield.id);
      expect(updatedCharacter!.money.totalCopperCoins, 7000);
    });

    testWidgets('does not allow purchasing armour without enough money', (
      tester,
    ) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'warrior'),
        money: CharacterMoney(totalCopperCoins: 1000),
        startingMoneyRoll: 10,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      final buyButton = await findButtonInRow(
        tester,
        rowTitle: 'Light Mail Armour',
        buttonLabel: 'Buy',
      );

      expect(tester.widget<TextButton>(buyButton).onPressed, isNull);

      expect(updatedCharacter, isNull);
      expect(character.money.totalCopperCoins, 1000);
      expect(character.inventory.armors, isEmpty);
    });

    testWidgets('buys 20 arrows and deducts money', (tester) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'rogue'),
        money: CharacterMoney(totalCopperCoins: 1000),
        startingMoneyRoll: 10,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapButtonInRow(tester, rowTitle: 'Arrows', buttonLabel: 'Buy 20');

      expect(updatedCharacter, isNotNull);

      final arrows = updatedCharacter!.inventory.ammunitionStorage.stacks
          .firstWhere((stack) => stack.ammunition.name == 'Arrows');

      final packCost = EquipmentCatalog.ammunitionCosts['Arrows']!;
      final unitCost = (packCost + 19) ~/ 20;
      final firstPurchaseCost = unitCost * 20;

      expect(arrows.quantity, 20);
      expect(arrows.purchasedQuantity, 20);
      expect(updatedCharacter!.equipment.equippedAmmunitionId, arrows.id);
      expect(
        updatedCharacter!.money.totalCopperCoins,
        1000 - firstPurchaseCost,
      );
    });

    testWidgets('buys additional arrows one at a time', (tester) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'rogue'),
        money: CharacterMoney(totalCopperCoins: 1000),
        startingMoneyRoll: 10,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      // First purchase: 20 arrows.
      await tapButtonInRow(tester, rowTitle: 'Arrows', buttonLabel: 'Buy 20');

      expect(updatedCharacter, isNotNull);

      final firstPurchase = updatedCharacter!;
      final packCost = EquipmentCatalog.ammunitionCosts['Arrows']!;
      final unitCost = (packCost + 19) ~/ 20;

      final firstStack = firstPurchase.inventory.ammunitionStorage.stacks
          .firstWhere((stack) => stack.ammunition.name == 'Arrows');

      expect(firstStack.quantity, 20);
      expect(firstStack.purchasedQuantity, 20);
      expect(firstPurchase.money.totalCopperCoins, 1000 - unitCost * 20);

      // Rebuild using the updated character.
      updatedCharacter = null;

      await tester.pumpWidget(
        createTestWidget(
          character: firstPurchase,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      // Second purchase: one additional arrow.
      await tapAmmunitionAddButton(tester, name: 'Arrows');

      expect(updatedCharacter, isNotNull);

      final secondStack = updatedCharacter!.inventory.ammunitionStorage.stacks
          .firstWhere((stack) => stack.ammunition.name == 'Arrows');

      expect(secondStack.quantity, 21);
      expect(secondStack.purchasedQuantity, 21);
      expect(updatedCharacter!.money.totalCopperCoins, 1000 - unitCost * 21);
    });

    testWidgets('buys a new miscellaneous item and deducts money', (
      tester,
    ) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'warrior'),
        money: CharacterMoney(totalCopperCoins: 3000),
        startingMoneyRoll: 10,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapOtherEquipmentButton(
        tester,
        categoryName: 'Travel & Adventure',
        itemName: 'Whistle',
      );

      expect(updatedCharacter, isNotNull);

      final purchasedItem = updatedCharacter!.inventory.miscellaneousItems
          .firstWhere((item) => item.name == 'Whistle');

      expect(purchasedItem.quantity, 1);
      expect(purchasedItem.cost, 2200);
      expect(updatedCharacter!.money.totalCopperCoins, 800);
    });

    testWidgets(
      'increases quantity when buying an existing miscellaneous item',
      (tester) async {
        Character? updatedCharacter;

        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          money: CharacterMoney(totalCopperCoins: 5000),
          startingMoneyRoll: 10,
        );

        await tester.pumpWidget(
          createTestWidget(
            character: character,
            onChanged: (updated) => updatedCharacter = updated,
          ),
        );

        await tapOtherEquipmentButton(
          tester,
          categoryName: 'Travel & Adventure',
          itemName: 'Whistle',
        );

        final firstPurchase = updatedCharacter!;
        updatedCharacter = null;

        await tester.pumpWidget(
          createTestWidget(
            character: firstPurchase,
            onChanged: (updated) => updatedCharacter = updated,
          ),
        );

        await tapOtherEquipmentButton(
          tester,
          categoryName: 'Travel & Adventure',
          itemName: 'Whistle',
        );

        expect(updatedCharacter, isNotNull);

        final whistles = updatedCharacter!.inventory.miscellaneousItems
            .where((item) => item.name == 'Whistle')
            .toList();

        expect(whistles, hasLength(1));
        expect(whistles.single.quantity, 2);
        expect(updatedCharacter!.money.totalCopperCoins, 600);
      },
    );

    testWidgets('does not buy miscellaneous item without enough money', (
      tester,
    ) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'warrior'),
        money: CharacterMoney(totalCopperCoins: 2199),
        startingMoneyRoll: 10,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tester.scrollUntilVisible(
        find.text('Travel & Adventure'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Travel & Adventure'));
      await tester.pumpAndSettle();

      final whistleTitle = find.text('Whistle');

      await tester.scrollUntilVisible(
        whistleTitle,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final row = find
          .ancestor(of: whistleTitle, matching: find.byType(ListTile))
          .first;

      final buyButton = find.descendant(
        of: row,
        matching: find.widgetWithText(TextButton, 'Buy'),
      );

      expect(tester.widget<TextButton>(buyButton).onPressed, isNull);
      expect(updatedCharacter, isNull);
      expect(character.money.totalCopperCoins, 2199);
      expect(character.inventory.miscellaneousItems, isEmpty);
    });

    testWidgets('allows buying miscellaneous item with exact amount', (
      tester,
    ) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'warrior'),
        money: CharacterMoney(totalCopperCoins: 50000),
        startingMoneyRoll: 10,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapOtherEquipmentButton(
        tester,
        categoryName: 'Travel & Adventure',
        itemName: 'Compass',
      );

      expect(updatedCharacter, isNotNull);

      final compass = updatedCharacter!.inventory.miscellaneousItems.firstWhere(
        (item) => item.name == 'Compass',
      );

      expect(compass.quantity, 1);
      expect(updatedCharacter!.money.totalCopperCoins, 0);
    });

    testWidgets('increases quantity of starting Backpack when buying one', (
      tester,
    ) async {
      Character? updatedCharacter;

      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          money: CharacterMoney(totalCopperCoins: 900),
          startingMoneyRoll: 10,
        ),
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapOtherEquipmentButton(
        tester,
        categoryName: 'Transport & Storage',
        itemName: 'Backpack',
      );

      expect(updatedCharacter, isNotNull);

      final backpacks = updatedCharacter!.inventory.miscellaneousItems
          .where((item) => item.name == 'Backpack')
          .toList();

      expect(backpacks, hasLength(1));
      expect(backpacks.single.quantity, 2);
      expect(updatedCharacter!.money.totalCopperCoins, 0);
    });

    test(
      'all miscellaneous equipment has a price and unique category names',
      () {
        for (final category in EquipmentCatalog.otherEquipment.entries) {
          final items = category.value;
          final names = items.map((item) => item.name).toList();

          expect(
            items.every((item) => item.cost != null),
            isTrue,
            reason: '${category.key} contains an item without a price.',
          );

          expect(
            names.toSet().length,
            names.length,
            reason: '${category.key} contains duplicate item names.',
          );
        }
      },
    );
  });
}
