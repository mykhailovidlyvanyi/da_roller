//test/widgets/character/creation/steps/equipment_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/widgets/character/creation/steps/equipment_step.dart';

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

void main() {
  group('EquipmentStep', () {
    testWidgets('displays common starting equipment', (tester) async {
      final character = CharacterEquipmentService.addMandatoryStartingEquipment(
        Character(info: const CharacterInfo(characterClass: 'Warrior')),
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
        info: const CharacterInfo(characterClass: 'Rogue'),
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
        info: const CharacterInfo(characterClass: 'Rogue'),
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

    testWidgets('buys armour, equips it and deducts money', (tester) async {
      Character? updatedCharacter;

      final character = Character(
        info: const CharacterInfo(characterClass: 'Warrior'),
        money: CharacterMoney(totalCopperCoins: 10000),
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
        info: const CharacterInfo(characterClass: 'Warrior'),
        money: CharacterMoney(totalCopperCoins: 10000),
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
        info: const CharacterInfo(characterClass: 'Warrior'),
        money: CharacterMoney(totalCopperCoins: 1000),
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
        info: const CharacterInfo(characterClass: 'Rogue'),
        money: CharacterMoney(totalCopperCoins: 1000),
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

      expect(arrows.quantity, 20);
      expect(updatedCharacter!.equipment.equippedAmmunitionId, arrows.id);
      expect(updatedCharacter!.money.totalCopperCoins, 800);
    });
  });
}
