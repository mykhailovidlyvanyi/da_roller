//test/widgets/character/creation/steps/equipment_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/weapon_groups.dart';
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

  await tester.scrollUntilVisible(find.text(name), 200, scrollable: scrollable);
  await tester.pumpAndSettle();

  final ammunitionRow = find
      .ancestor(of: find.text(name), matching: find.byType(ListTile))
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
    testWidgets('shows the given Mage Staff and keeps it', (tester) async {
      Character? updatedCharacter;

      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(
          info: const CharacterInfo(characterClassId: 'mage'),
          weaponProficiencies: const [WeaponGroup.brawling, WeaponGroup.staves],
        ),
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      final staffCard = find.ancestor(
        of: find.text('Staff'),
        matching: find.byType(Card),
      );

      await tester.scrollUntilVisible(
        staffCard,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final minus = find.descendant(
        of: staffCard,
        matching: find.widgetWithIcon(IconButton, Icons.remove),
      );
      final plus = find.descendant(
        of: staffCard,
        matching: find.widgetWithIcon(IconButton, Icons.add),
      );

      expect(
        find.descendant(of: staffCard, matching: find.text('1')),
        findsOneWidget,
      );
      expect(tester.widget<IconButton>(minus).onPressed, isNull);
      expect(tester.widget<IconButton>(plus).onPressed, isNotNull);

      await tester.tap(plus);

      expect(
        updatedCharacter!.inventory.meleeWeapons.where(
          (weapon) => weapon.catalogId == 'staff',
        ),
        hasLength(2),
      );
    });

    testWidgets('adds and equips a free melee weapon', (tester) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClassId: 'rogue'),
        weaponProficiencies: const [
          WeaponGroup.bows,
          WeaponGroup.brawling,
          WeaponGroup.lightBlades,
          WeaponGroup.staves,
        ],
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapButtonInRow(tester, rowTitle: 'Dagger', buttonLabel: 'Choose');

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
        weaponProficiencies: const [
          WeaponGroup.bows,
          WeaponGroup.brawling,
          WeaponGroup.lightBlades,
          WeaponGroup.staves,
        ],
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapButtonInRow(tester, rowTitle: 'Shortbow', buttonLabel: 'Choose');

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

    testWidgets('sells bought armour with the minus button', (tester) async {
      Character? updatedCharacter;

      final character = CharacterEquipmentService.buyArmor(
        Character(
          info: const CharacterInfo(characterClassId: 'mage'),
          money: CharacterMoney(totalCopperCoins: 10000),
          startingMoneyRoll: 10,
        ),
        EquipmentCatalog.armors.firstWhere(
          (armor) => armor.name == 'Light Mail Armour',
        ),
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      // The only counter on the screen: the bought armour.
      final sellButton = find.widgetWithIcon(IconButton, Icons.remove);

      await tester.scrollUntilVisible(
        sellButton,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(sellButton);

      expect(updatedCharacter, isNotNull);
      expect(updatedCharacter!.inventory.armors, isEmpty);
      expect(updatedCharacter!.equipment.equippedArmorId, isNull);
      expect(updatedCharacter!.money.totalCopperCoins, 10000);
    });

    testWidgets('buys an extra copy of the starting armour', (tester) async {
      Character? updatedCharacter;

      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          money: CharacterMoney(totalCopperCoins: 10000),
          startingMoneyRoll: 10,
        ),
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      // The only counter on the screen: the starting armour.
      final minus = find.widgetWithIcon(IconButton, Icons.remove);
      final plus = find.widgetWithIcon(IconButton, Icons.add);

      await tester.scrollUntilVisible(
        minus,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // One copy is always kept.
      expect(tester.widget<IconButton>(minus).onPressed, isNull);
      expect(tester.widget<IconButton>(plus).onPressed, isNotNull);

      await tester.tap(plus);

      expect(
        updatedCharacter!.inventory.armors.where(
          (armor) => armor.catalogId == 'heavy_leather_armour',
        ),
        hasLength(2),
      );
    });

    testWidgets('cannot buy an extra starting armour without money', (
      tester,
    ) async {
      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          startingMoneyRoll: 10,
        ),
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      final plus = find.widgetWithIcon(IconButton, Icons.add);

      await tester.scrollUntilVisible(
        plus,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(tester.widget<IconButton>(plus).onPressed, isNull);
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

    testWidgets('buys a pack of 20 arrows and deducts money', (tester) async {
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

      await tapButtonInRow(
        tester,
        rowTitle: 'Arrows (pack of 20)',
        buttonLabel: 'Buy',
      );

      expect(updatedCharacter, isNotNull);

      final arrows = updatedCharacter!.inventory.ammunitionStorage.stacks
          .firstWhere((stack) => stack.ammunition.name == 'Arrows');

      expect(arrows.quantity, 20);
      expect(arrows.purchasedQuantity, 20);
      expect(updatedCharacter!.equipment.equippedAmmunitionId, arrows.id);
      expect(
        updatedCharacter!.money.totalCopperCoins,
        1000 - EquipmentCatalog.ammunitionCosts['arrows']!,
      );
    });

    testWidgets('the plus button buys one more pack', (tester) async {
      Character? updatedCharacter;

      final character = CharacterEquipmentService.changeAmmunitionPacks(
        Character(
          info: const CharacterInfo(characterClassId: 'rogue'),
          money: CharacterMoney(totalCopperCoins: 1000),
          startingMoneyRoll: 10,
        ),
        'arrows',
        1,
      );

      await tester.pumpWidget(
        createTestWidget(
          character: character,
          onChanged: (updated) => updatedCharacter = updated,
        ),
      );

      await tapAmmunitionAddButton(tester, name: 'Arrows (pack of 20)');

      final stack = updatedCharacter!.inventory.ammunitionStorage.stacks
          .firstWhere((stack) => stack.ammunition.name == 'Arrows');
      final packCost = EquipmentCatalog.ammunitionCosts['arrows']!;

      expect(stack.quantity, 40);
      expect(stack.purchasedQuantity, 40);
      expect(updatedCharacter!.money.totalCopperCoins, 1000 - 2 * packCost);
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
        money: CharacterMoney(totalCopperCoins: 500),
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
        itemName: 'Lantern',
      );

      expect(updatedCharacter, isNotNull);

      final lantern = updatedCharacter!.inventory.miscellaneousItems.firstWhere(
        (item) => item.name == 'Lantern',
      );

      expect(lantern.quantity, 1);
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
        categoryName: 'Containers & Storage',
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

  group('EquipmentStep tooltips', () {
    // Scrolls to [tooltip] and checks it is on a button with the given
    // enabled state.
    Future<void> expectTooltip(
      WidgetTester tester,
      String tooltip, {
      required bool enabled,
    }) async {
      // Lazily built: the button may not exist before scrolling, and the
      // same tooltip can be on several buttons.
      for (
        var i = 0;
        i < 60 && find.byTooltip(tooltip).evaluate().isEmpty;
        i++
      ) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pumpAndSettle();
      }

      final finder = find.byTooltip(tooltip).first;

      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();

      final button = find
          .descendant(
            of: finder,
            matching: find.byWidgetPredicate(
              (widget) => widget is TextButton || widget is IconButton,
            ),
          )
          .first;
      final onPressed = switch (tester.widget(button)) {
        TextButton(:final onPressed) => onPressed,
        IconButton(:final onPressed) => onPressed,
        _ => null,
      };

      expect(onPressed != null, enabled, reason: tooltip);
    }

    Character rogue({int chosenDaggers = 0}) {
      var character = Character(
        info: const CharacterInfo(characterClassId: 'rogue'),
        weaponProficiencies: const [
          WeaponGroup.bows,
          WeaponGroup.brawling,
          WeaponGroup.lightBlades,
          WeaponGroup.staves,
        ],
      );

      for (var i = 0; i < chosenDaggers; i++) {
        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          EquipmentCatalog.meleeWeapons.firstWhere(
            (weapon) => weapon.catalogId == 'dagger',
          ),
        );
      }

      return character;
    }

    testWidgets('free weapon buttons explain what they do', (tester) async {
      await tester.pumpWidget(
        createTestWidget(character: rogue(chosenDaggers: 1), onChanged: (_) {}),
      );

      await expectTooltip(tester, 'Choose free weapon', enabled: true);
      await expectTooltip(
        tester,
        'Add one more free Dagger as a class weapon',
        enabled: true,
      );
      await expectTooltip(tester, 'Remove free Dagger', enabled: true);
    });

    testWidgets('free weapon buttons say when the limit is reached', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(character: rogue(chosenDaggers: 2), onChanged: (_) {}),
      );

      await expectTooltip(
        tester,
        'Free class weapon limit reached',
        enabled: false,
      );
    });

    testWidgets('a weapon that is too heavy says why', (tester) async {
      final character = Character(
        info: const CharacterInfo(characterClassId: 'warrior'),
        weaponProficiencies: const [WeaponGroup.heavyBlades],
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      await expectTooltip(
        tester,
        'Not enough Strength for this weapon',
        enabled: false,
      );
    });

    testWidgets('the given Mage Staff cannot be removed', (tester) async {
      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(
          info: const CharacterInfo(characterClassId: 'mage'),
          weaponProficiencies: const [WeaponGroup.brawling, WeaponGroup.staves],
        ),
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      await expectTooltip(
        tester,
        'This free class weapon cannot be removed',
        enabled: false,
      );
    });

    testWidgets('purchases ask to roll starting money first', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          character: Character(money: CharacterMoney(totalCopperCoins: 10000)),
          onChanged: (_) {},
        ),
      );

      await expectTooltip(tester, 'Roll starting money first', enabled: false);
    });

    testWidgets('buy, buy more and sell explain what they do', (tester) async {
      final character = CharacterEquipmentService.buyArmor(
        Character(
          money: CharacterMoney(totalCopperCoins: 10000),
          startingMoneyRoll: 10,
        ),
        EquipmentCatalog.armors.firstWhere(
          (armor) => armor.catalogId == 'light_leather_armour',
        ),
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      await expectTooltip(
        tester,
        'Buy one more Light Leather Armour',
        enabled: true,
      );
      await expectTooltip(
        tester,
        'Sell one Light Leather Armour',
        enabled: true,
      );
      await expectTooltip(tester, 'Buy Light Mail Armour', enabled: true);
      await expectTooltip(tester, 'Buy Arrows (pack of 20)', enabled: true);
    });

    testWidgets('pack counter explains buying and selling packs', (
      tester,
    ) async {
      final character = CharacterEquipmentService.changeAmmunitionPacks(
        Character(
          money: CharacterMoney(totalCopperCoins: 1000),
          startingMoneyRoll: 10,
        ),
        'bolts',
        1,
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      await expectTooltip(
        tester,
        'Buy one more pack of 20 Bolts',
        enabled: true,
      );
      await expectTooltip(tester, 'Sell one pack of 20 Bolts', enabled: true);
    });

    testWidgets('the free Backpack cannot be sold', (tester) async {
      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(
          money: CharacterMoney(totalCopperCoins: 5000),
          startingMoneyRoll: 10,
        ),
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      final category = find.text('Containers & Storage');

      await tester.scrollUntilVisible(
        category,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(category);
      await tester.pumpAndSettle();

      await expectTooltip(
        tester,
        'Starting equipment cannot be sold',
        enabled: false,
      );
      await expectTooltip(tester, 'Buy one more Backpack', enabled: true);
    });

    testWidgets('starting items are owned in the list and cannot be sold', (
      tester,
    ) async {
      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(
          money: CharacterMoney(totalCopperCoins: 5000),
          startingMoneyRoll: 10,
        ),
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      for (final category in ['Containers & Storage', 'Clothing']) {
        await tester.scrollUntilVisible(
          find.text(category),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(category));
        await tester.pumpAndSettle();
      }

      for (final item in ['Backpack', 'Waterskin', "Traveller's Clothes"]) {
        await expectTooltip(tester, 'Buy one more $item', enabled: true);
        expect(find.byTooltip('Sell one $item'), findsNothing);
      }
    });

    testWidgets('services and unaffordable items are not offered', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: Character(
            money: CharacterMoney(totalCopperCoins: 5000),
            startingMoneyRoll: 10,
          ),
          onChanged: (_) {},
        ),
      );

      for (final title in ['Travel & Adventure', 'Food & Drink']) {
        final category = find.text(title);

        await tester.scrollUntilVisible(
          category,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(category);
        await tester.pumpAndSettle();
      }

      // The categories are open: their other items are shown.
      expect(find.text('Whistle'), findsOneWidget);
      expect(find.text('Rations (1 week)'), findsOneWidget);
      expect(find.text('Compass'), findsNothing);
      expect(find.text('Bath'), findsNothing);
    });

    testWidgets('purchases say when funds run out', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          character: Character(money: CharacterMoney(), startingMoneyRoll: 10),
          onChanged: (_) {},
        ),
      );

      await expectTooltip(tester, 'Not enough funds', enabled: false);
    });

    testWidgets('starting armour cannot be sold', (tester) async {
      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          startingMoneyRoll: 10,
        ),
      );

      await tester.pumpWidget(
        createTestWidget(character: character, onChanged: (_) {}),
      );

      await expectTooltip(
        tester,
        'This item cannot be sold due to class rules',
        enabled: false,
      );
    });
  });
}
