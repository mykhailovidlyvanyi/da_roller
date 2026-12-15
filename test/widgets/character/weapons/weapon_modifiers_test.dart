//test/widgets/character/weapons/weapon_modifiers_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';
import 'package:da_roller/widgets/character/weapons/melee_weapons_section.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

void main() {
  const attributes = [
    CharacterAttribute(
      name: 'STRENGTH',
      baseValue: 3,
      focuses: [
        CharacterFocusAssignment(
          focusId: 'strength_axes',
          source: CharacterFocusSource(
            type: CharacterFocusSourceType.custom,
            id: 'manual',
          ),
        ),
      ],
    ),
    CharacterAttribute(name: 'DEXTERITY', baseValue: 1),
  ];

  final axe = MeleeWeapon(
    id: 'axe',
    name: 'Axe',
    attackBonus: 1,
    damageDice: 2,
    damageModifier: -1,
    weaponGroup: WeaponGroup.axes,
    mainAttribute: WeaponAttribute.strength,
  );

  group('WeaponModifiers', () {
    test('sums the attribute, focus and weapon bonus of the attack', () {
      final modifiers = WeaponModifiers(weapon: axe, attributes: attributes);

      expect(modifiers.attackAttributeName, 'STRENGTH');
      expect(modifiers.attackAttribute, 3);
      expect(modifiers.focus, 2);
      expect(modifiers.attackBonus, 1);
      expect(modifiers.attackTotal, 6);
    });

    test('sums the attribute and weapon bonus of the damage', () {
      final modifiers = WeaponModifiers(weapon: axe, attributes: attributes);

      expect(modifiers.damageDice, 2);
      expect(modifiers.damageAttributeName, 'STRENGTH');
      expect(modifiers.damageModifierTotal, 2);
    });

    test('adds the talent bonus to the damage', () {
      final modifiers = WeaponModifiers(
        weapon: axe,
        attributes: attributes,
        talentDamageBonus: 1,
      );

      expect(modifiers.damageModifierTotal, 3);
    });
  });

  test('formats modifiers and damage', () {
    expect(formatSignedModifier(0), '+0');
    expect(formatSignedModifier(-2), '-2');
    expect(formatDamage(2, 0), '2d6');
    expect(formatDamage(1, 3), '1d6 + 3');
    expect(formatDamage(1, -1), '1d6 - 1');
    expect(formatDamage(1, 0, sides: 3), '1d3');
    expect(formatDamage(1, 2, sides: 3), '1d3 + 2');
  });

  Future<void> pumpMeleeSection(WidgetTester tester, Locale locale) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MeleeWeaponsSection(
            attributes: attributes,
            weapons: [axe],
            onAddWeapon: (_) {},
            onUpdateWeapon: (_) {},
            onRemoveWeapon: (_) {},
            onRoll: (_) {},
            equippedWeaponId: axe.id,
            onEquipWeapon: (_) {},
            unarmedWeapon: EquipmentCatalog.fist,
          ),
        ),
      ),
    );
  }

  // Plain texts of every rich text, such as "+6 (+3Str +2F +1W)".
  List<String> richTexts(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((text) => text.text.toPlainText())
      .toList();

  testWidgets('the attack column shows the total and every modifier', (
    tester,
  ) async {
    await pumpMeleeSection(tester, const Locale('en'));

    expect(
      richTexts(tester),
      containsAll(['+6 (+3Str +2F +1W)', '+1 (+1Dex +0F +0W)']),
    );
  });

  testWidgets('the damage column shows the total and every modifier', (
    tester,
  ) async {
    await pumpMeleeSection(tester, const Locale('en'));

    expect(
      richTexts(tester),
      containsAll(['2d6 + 2 (+3Str -1W)', '1d3 + 3 (+3Str +0W)']),
    );
  });

  testWidgets('modifier names are translated', (tester) async {
    await pumpMeleeSection(tester, const Locale('uk'));

    expect(
      richTexts(tester),
      containsAll(['+6 (+3Сил +2Ф +1З)', '2d6 + 2 (+3Сил -1З)']),
    );
  });
}
