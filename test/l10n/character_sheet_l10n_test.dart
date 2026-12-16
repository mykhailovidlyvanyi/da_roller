//test/l10n/character_sheet_l10n_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/widgets/character/combat/combat_section.dart';
import 'package:da_roller/widgets/character/inventory/inventory_section.dart';
import 'package:da_roller/widgets/character/weapon_proficiencies_section/weapon_proficiencies_section.dart';
import 'package:da_roller/widgets/character/weapons/ranged_weapons_section.dart';

void main() {
  Widget localized(Widget child) {
    return MaterialApp(
      locale: const Locale('uk'),
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  testWidgets('shows the combat section in Ukrainian', (tester) async {
    await tester.pumpWidget(
      localized(
        CombatSection(
          combat: CharacterCombat(),
          dexterity: 0,
          constitution: 0,
          level: 1,
          magic: 0,
          race: 'Human',
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ЗАХИСТ'), findsOneWidget);
    expect(find.text('ПЕРЕСУВАННЯ'), findsOneWidget);
    expect(find.text('Швидкість'), findsOneWidget);
  });

  testWidgets('shows weapon groups in Ukrainian', (tester) async {
    await tester.pumpWidget(
      localized(
        const WeaponProficienciesSection(
          proficiencies: [WeaponGroup.bows, WeaponGroup.axes],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Луки'), findsOneWidget);
    expect(find.text('Сокири'), findsOneWidget);
  });

  testWidgets('shows the ranged weapon reload action in Ukrainian', (
    tester,
  ) async {
    await tester.pumpWidget(
      localized(
        RangedWeaponsSection(
          attributes: const [],
          weapons: [
            RangedWeapon(
              name: 'Test Bow',
              attackBonus: 0,
              damageDice: 1,
              damageModifier: 0,
              shortRange: 10,
              longRange: 20,
              reload: ReloadAction.minorAction,
            ),
          ],
          onAddWeapon: (_) {},
          onUpdateWeapon: (_) {},
          onRemoveWeapon: (_) {},
          onRoll: (_) {},
          onRangedAttack: (_) {},
          equippedWeaponId: null,
          onEquipWeapon: (_) {},
          weaponInHandsId: null,
          equippedAmmunition: null,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Другорядна дія'), findsOneWidget);
    expect(find.text('ПЕРЕЗАРЯДЖАННЯ'), findsOneWidget);
  });

  testWidgets('shows the inventory in Ukrainian', (tester) async {
    await tester.pumpWidget(
      localized(
        InventorySection(
          inventory: CharacterInventory(),
          equipment: CharacterEquipment(),
          money: CharacterMoney(),
          onMoneyChanged: (_) {},
          strength: 0,
          onAddMeleeWeapon: (_) {},
          onAddRangedWeapon: (_) {},
          onRemoveMeleeWeapon: (_) {},
          onRemoveRangedWeapon: (_) {},
          onAmmunitionStorageChanged: (_) {},
          onEquipMeleeWeapon: (_) {},
          onEquipBow: (_) {},
          onEquipThrownWeapon: (_) {},
          onEquipAmmunition: (_) {},
          onEquipArmor: (_) {},
          onEquipShield: (_) {},
          onAddArmor: (_) {},
          onAddShield: (_) {},
          onUpdateArmor: (_) {},
          onUpdateShield: (_) {},
          onRemoveArmor: (_) {},
          onRemoveShield: (_) {},
          onUpdateMeleeWeapon: (_) {},
          onUpdateRangedWeapon: (_) {},
          onAddMiscellaneousItem: (_) {},
          onUpdateMiscellaneousItem: (_) {},
          onRemoveMiscellaneousItem: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Додати предмет'), findsOneWidget);
    expect(find.text('Тип: Усі'), findsOneWidget);
  });
}
