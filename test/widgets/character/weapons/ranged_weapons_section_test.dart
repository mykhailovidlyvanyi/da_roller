//test/widgets/character/weapons/ranged_weapons_section_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/widgets/character/common/form_dropdown.dart';
import 'package:da_roller/widgets/character/common/range_weapon_editor.dart';
import 'package:da_roller/widgets/character/weapons/ranged_weapons_section.dart';

void main() {
  Future<void> setTestScreenSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpSection(
    WidgetTester tester, {
    ValueChanged<DiceRoll>? onRoll,
    AmmunitionStack? equippedAmmunition,
    bool hasArcaneLance = false,
    bool canAct = true,
  }) async {
    final weapons = <RangedWeapon>[];
    String? equippedWeaponId;
    String? thrownWeaponId;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              final section = RangedWeaponsSection(
                attributes: const [],
                weapons: weapons,
                onUpdateWeapon: (updatedWeapon) {
                  setState(() {
                    final index = weapons.indexWhere(
                      (weapon) => weapon.id == updatedWeapon.id,
                    );

                    if (index != -1) {
                      weapons[index] = updatedWeapon;
                    }
                  });
                },
                onRemoveWeapon: (weaponId) {
                  setState(() {
                    weapons.removeWhere((weapon) => weapon.id == weaponId);
                  });
                },
                onRoll: onRoll ?? (_) {},
                onRangedAttack: onRoll ?? (_) {},
                equippedWeaponId: equippedWeaponId,
                onEquipWeapon: (weaponId) {
                  setState(() {
                    equippedWeaponId = weaponId;
                  });
                },
                thrownWeaponId: thrownWeaponId,
                onEquipThrownWeapon: (weaponId) {
                  setState(() => thrownWeaponId = weaponId);
                },
                // The bow is drawn as soon as it is equipped.
                weaponInHandsId:
                    equippedWeaponId ??
                    thrownWeaponId ??
                    (hasArcaneLance ? EquipmentCatalog.arcaneLanceId : null),
                equippedAmmunition: equippedAmmunition,
                hasArcaneLance: hasArcaneLance,
                canAct: canAct,
              );

              // Stands for the inventory, where weapons are added.
              return Column(
                children: [
                  TextButton(
                    onPressed: () async {
                      final weapon = await RangedWeaponEditor.show(context);
                      if (weapon != null) setState(() => weapons.add(weapon));
                    },
                    child: const Text('Add Weapon'),
                  ),
                  section,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Finder field(String label, {int index = 0}) {
    const fieldIndexes = {
      'Name': 0,
      'Attack Bonus': 1,
      'Damage': 2,
      'Short Range': 4,
      'Long Range': 5,
      'Min Strength': 6,
      'Cost': 7,
      'Weapon Details': 8,
    };

    final baseIndex = fieldIndexes[label];

    if (baseIndex == null) {
      throw ArgumentError('Unknown field: $label');
    }

    return find.byType(TextFormField).at(baseIndex + index);
  }

  Future<void> enterField(
    WidgetTester tester,
    String label,
    String value, {
    int index = 0,
  }) async {
    final targetField = field(label, index: index);

    await tester.ensureVisible(targetField);
    await tester.enterText(targetField, value);
  }

  Future<void> fillRequiredWeaponFields(
    WidgetTester tester, {
    String name = 'Test Bow',
    String attackBonus = '2',
    String damageDice = '3',
    String damageModifier = '1',
    String shortRange = '20',
    String longRange = '60',
  }) async {
    await enterField(tester, 'Name', name);
    await enterField(tester, 'Attack Bonus', attackBonus);
    await enterField(tester, 'Damage', damageDice);
    await enterField(tester, 'Damage', damageModifier, index: 1);
    await enterField(tester, 'Short Range', shortRange);
    await enterField(tester, 'Long Range', longRange);
  }

  Future<void> selectReloadAction(
    WidgetTester tester,
    ReloadAction reload,
  ) async {
    await tester.tap(find.byType(FormDropdown<ReloadAction>));
    await tester.pumpAndSettle();

    final reloadLabel = switch (reload) {
      ReloadAction.majorAction => 'Major Action',
      ReloadAction.minorAction => 'Minor Action',
      ReloadAction.none => 'N/A',
    };

    await tester.tap(find.text(reloadLabel).last);
    await tester.pumpAndSettle();
  }

  Future<void> openAddWeaponDialog(WidgetTester tester) async {
    await tester.tap(find.text('Add Weapon'));
    await tester.pumpAndSettle();

    expect(find.text('Add Ranged Weapon'), findsOneWidget);
  }

  Future<void> selectAmmunitionType(
    WidgetTester tester,
    AmmunitionType? type,
  ) async {
    if (type == null) return;

    await tester.ensureVisible(find.text('None'));
    await tester.tap(find.text('None'));
    await tester.pumpAndSettle();

    final typeLabel = switch (type) {
      AmmunitionType.arrows => 'Arrows',
      AmmunitionType.bolts => 'Bolts',
    };

    await tester.tap(find.text(typeLabel).last);
    await tester.pumpAndSettle();
  }

  Future<void> addTestWeapon(
    WidgetTester tester, {
    ReloadAction reload = ReloadAction.minorAction,
    AmmunitionType? ammunitionType,
  }) async {
    await openAddWeaponDialog(tester);
    await fillRequiredWeaponFields(tester);
    await selectReloadAction(tester, reload);
    await selectAmmunitionType(tester, ammunitionType);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  Future<void> equipTestWeapon(WidgetTester tester) async {
    await tester.tap(find.byType(Radio<String>).first);
    await tester.pumpAndSettle();
  }

  IconButton getRollButton(WidgetTester tester, String tooltip) {
    return tester
        .widgetList<IconButton>(find.byType(IconButton))
        .firstWhere((button) => button.tooltip == tooltip);
  }

  void expectRollButtonsDisabled(WidgetTester tester) {
    expect(getRollButton(tester, 'Roll attack').onPressed, isNull);
    expect(getRollButton(tester, 'Roll damage').onPressed, isNull);
  }

  void expectRollButtonsEnabled(WidgetTester tester) {
    expect(getRollButton(tester, 'Roll attack').onPressed, isNotNull);
    expect(getRollButton(tester, 'Roll damage').onPressed, isNotNull);
  }

  testWidgets('shows empty state', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    expect(find.text('No ranged weapons added'), findsOneWidget);
  });

  testWidgets('opens the add weapon dialog', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await openAddWeaponDialog(tester);

    expect(field('Name'), findsOneWidget);
    expect(field('Attack Bonus'), findsOneWidget);
    expect(field('Short Range'), findsOneWidget);
    expect(field('Long Range'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('validates required fields before saving', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await openAddWeaponDialog(tester);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Add Ranged Weapon'), findsOneWidget);
    expect(find.text('This field is required'), findsAtLeastNWidgets(1));
    expect(find.text('No ranged weapons added'), findsOneWidget);
  });

  testWidgets('validates minimum values for damage and ranges', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await openAddWeaponDialog(tester);

    await fillRequiredWeaponFields(
      tester,
      damageDice: '0',
      shortRange: '-1',
      longRange: '-5',
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Minimum value is 1'), findsOneWidget);
    expect(find.text('Minimum value is 0'), findsNWidgets(2));
    expect(find.text('Add Ranged Weapon'), findsOneWidget);
  });

  testWidgets('adds a ranged weapon and displays its values', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await openAddWeaponDialog(tester);
    await fillRequiredWeaponFields(tester);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Test Bow'), findsOneWidget);
    // A weapon without a group has no attack attribute.
    expect(find.text('+2 (+0F +2W)', findRichText: true), findsOneWidget);
    expect(
      find.text('3d6 + 1 (+0Str +1W)', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('20/60'), findsOneWidget);
    // The usual reload of a weapon without ammunition.
    expect(find.text('Minor Action'), findsOneWidget);
    expect(find.text('No ranged weapons added'), findsNothing);
  });

  testWidgets('edits an existing ranged weapon', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await addTestWeapon(tester);

    await tester.tap(find.text('Test Bow'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Ranged Weapon'), findsOneWidget);

    await enterField(tester, 'Name', 'Updated Bow');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Updated Bow'), findsOneWidget);
    expect(find.text('Test Bow'), findsNothing);
  });

  testWidgets('removes a ranged weapon', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await addTestWeapon(tester);

    await tester.tap(find.byTooltip('Remove weapon'));
    await tester.pumpAndSettle();

    expect(find.text('Test Bow'), findsNothing);
    expect(find.text('No ranged weapons added'), findsOneWidget);
  });

  testWidgets('disables attack and damage rolls for unequipped weapons', (
    tester,
  ) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await addTestWeapon(tester);

    expectRollButtonsDisabled(tester);
  });

  AmmunitionStack stack(AmmunitionType type, {int quantity = 20}) =>
      AmmunitionStack(
        ammunition: Ammunition(name: type.name, type: type),
        quantity: quantity,
      );

  testWidgets('disables attack and damage rolls without equipped ammunition', (
    tester,
  ) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await addTestWeapon(
      tester,
      reload: ReloadAction.majorAction,
      ammunitionType: AmmunitionType.bolts,
    );
    await equipTestWeapon(tester);

    expectRollButtonsDisabled(tester);
  });

  testWidgets('disables rolls when the ammunition is of another type', (
    tester,
  ) async {
    await setTestScreenSize(tester);
    await pumpSection(tester, equippedAmmunition: stack(AmmunitionType.bolts));

    await addTestWeapon(tester, ammunitionType: AmmunitionType.arrows);
    await equipTestWeapon(tester);

    expectRollButtonsDisabled(tester);
  });

  testWidgets('disables rolls when the ammunition has run out', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(
      tester,
      equippedAmmunition: stack(AmmunitionType.arrows, quantity: 0),
    );

    await addTestWeapon(tester, ammunitionType: AmmunitionType.arrows);
    await equipTestWeapon(tester);

    expectRollButtonsDisabled(tester);
  });

  testWidgets('allows rolls with ammunition of the weapon type', (
    tester,
  ) async {
    await setTestScreenSize(tester);
    await pumpSection(tester, equippedAmmunition: stack(AmmunitionType.arrows));

    await addTestWeapon(tester, ammunitionType: AmmunitionType.arrows);
    await equipTestWeapon(tester);

    expectRollButtonsEnabled(tester);
  });

  testWidgets('allows rolls for weapons that need no ammunition', (
    tester,
  ) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);

    await addTestWeapon(tester, reload: ReloadAction.minorAction);
    await equipTestWeapon(tester);

    expectRollButtonsEnabled(tester);
  });

  testWidgets('sends an attack roll with the weapon attack bonus', (
    tester,
  ) async {
    await setTestScreenSize(tester);

    DiceRoll? receivedRoll;

    await pumpSection(tester, onRoll: (roll) => receivedRoll = roll);

    await openAddWeaponDialog(tester);
    await fillRequiredWeaponFields(tester, attackBonus: '4');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await equipTestWeapon(tester);

    await tester.tap(find.byTooltip('Roll attack'));
    await tester.pumpAndSettle();

    expect(receivedRoll, isNotNull);
    expect(receivedRoll!.type, DiceRollType.attack);
    expect(receivedRoll!.diceCount, 3);
    expect(receivedRoll!.modifierLabel, 'Attribute');
    expect(receivedRoll!.extraModifierLabel, 'Focus');
    expect(receivedRoll!.bonusModifier, 4);
    expect(receivedRoll!.bonusModifierLabel, 'Attack Bonus');
  });

  testWidgets('sends a damage roll with the weapon damage values', (
    tester,
  ) async {
    await setTestScreenSize(tester);

    DiceRoll? receivedRoll;

    await pumpSection(tester, onRoll: (roll) => receivedRoll = roll);

    await openAddWeaponDialog(tester);
    await fillRequiredWeaponFields(
      tester,
      damageDice: '4',
      damageModifier: '-2',
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await equipTestWeapon(tester);

    await tester.tap(find.byTooltip('Roll damage'));
    await tester.pumpAndSettle();

    expect(receivedRoll, isNotNull);
    expect(receivedRoll!.type, DiceRollType.damage);
    expect(receivedRoll!.diceCount, 4);
    expect(receivedRoll!.modifier, 0);
    expect(receivedRoll!.modifierLabel, 'Attribute');
    expect(receivedRoll!.extraModifier, -2);
    expect(receivedRoll!.extraModifierLabel, 'Damage Modifier');
  });

  group('Arcane Lance', () {
    testWidgets('is shown first and equipped when nothing else is', (
      tester,
    ) async {
      await setTestScreenSize(tester);
      await pumpSection(tester, hasArcaneLance: true);

      expect(find.text('Arcane Lance'), findsOneWidget);
      expect(find.text('16/16'), findsOneWidget);
      expect(find.text('1d6 (+0Mag +0W)', findRichText: true), findsOneWidget);
      expect(find.text('No ranged weapons added'), findsNothing);
      expect(find.text('Unequip'), findsNothing);
      expectRollButtonsEnabled(tester);
    });

    testWidgets('cannot be removed', (tester) async {
      await setTestScreenSize(tester);
      await pumpSection(tester, hasArcaneLance: true);

      expect(find.byTooltip('Remove weapon'), findsNothing);
    });

    testWidgets('sends an attack roll and a damage roll', (tester) async {
      await setTestScreenSize(tester);

      final rolls = <DiceRoll>[];

      await pumpSection(tester, hasArcaneLance: true, onRoll: rolls.add);

      await tester.tap(find.byTooltip('Roll attack'));
      await tester.tap(find.byTooltip('Roll damage'));
      await tester.pumpAndSettle();

      expect(rolls.map((roll) => roll.type), [
        DiceRollType.attack,
        DiceRollType.damage,
      ]);
      expect(rolls.last.diceCount, 1);
    });
  });

  testWidgets('a bow and a thrown weapon are equipped together, the one in the '
      'hands can be rolled', (tester) async {
    await setTestScreenSize(tester);

    RangedWeapon weapon(String name, {WeaponGroup? group}) => RangedWeapon(
      id: name,
      name: name,
      shortRange: 16,
      longRange: 32,
      reload: ReloadAction.minorAction,
      weaponGroup: group,
    );
    final equipped = <String?>[];
    final thrown = <String?>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RangedWeaponsSection(
            attributes: const [],
            weapons: [
              weapon('Axe'),
              weapon('Bow', group: WeaponGroup.bows),
              weapon('Javelin'),
            ],
            onUpdateWeapon: (_) {},
            onRemoveWeapon: (_) {},
            onRoll: (_) {},
            onRangedAttack: (_) {},
            equippedWeaponId: 'Bow',
            onEquipWeapon: equipped.add,
            thrownWeaponId: 'Javelin',
            onEquipThrownWeapon: thrown.add,
            weaponInHandsId: 'Javelin',
            equippedAmmunition: null,
          ),
        ),
      ),
    );

    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Javelin'), lessThan(top('Bow')));
    expect(top('Bow'), lessThan(top('Axe')));

    final attacks = tester
        .widgetList<IconButton>(find.byType(IconButton))
        .where((button) => button.tooltip == 'Roll attack')
        .map((button) => button.onPressed != null);
    expect(attacks, [true, false, false]);

    await tester.tap(find.byType(Radio<String>).last);
    await tester.tap(find.text('Unequip'));
    expect(thrown, ['Axe', null]);
    expect(equipped, isEmpty);
  });

  testWidgets('hides the longbow while mounted', (tester) async {
    await setTestScreenSize(tester);

    RangedWeapon weapon(String name, {bool isTwoHanded = false}) =>
        RangedWeapon(
          id: name,
          name: name,
          isTwoHanded: isTwoHanded,
          shortRange: 16,
          longRange: 32,
          reload: ReloadAction.minorAction,
        );

    Widget section({required bool isMounted}) => MaterialApp(
      home: Scaffold(
        body: RangedWeaponsSection(
          attributes: const [],
          weapons: [weapon('Longbow', isTwoHanded: true), weapon('Shortbow')],
          onUpdateWeapon: (_) {},
          onRemoveWeapon: (_) {},
          onRoll: (_) {},
          onRangedAttack: (_) {},
          equippedWeaponId: 'Longbow',
          onEquipWeapon: (_) {},
          weaponInHandsId: 'Longbow',
          equippedAmmunition: null,
          isMounted: isMounted,
        ),
      ),
    );

    await tester.pumpWidget(section(isMounted: false));
    expect(find.text('Longbow'), findsOneWidget);

    await tester.pumpWidget(section(isMounted: true));
    expect(find.text('Longbow'), findsNothing);
    expect(find.text('Shortbow'), findsOneWidget);
  });

  testWidgets('disables rolls when the character cannot act', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester, canAct: false);

    await addTestWeapon(tester, reload: ReloadAction.minorAction);
    await equipTestWeapon(tester);

    expectRollButtonsDisabled(tester);
  });

  testWidgets('the reload of a new weapon follows its ammunition until it is '
      'chosen', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);
    await openAddWeaponDialog(tester);

    ReloadAction? reload() => tester
        .widget<FormDropdown<ReloadAction>>(
          find.byType(FormDropdown<ReloadAction>),
        )
        .value;

    expect(reload(), ReloadAction.minorAction);

    await selectAmmunitionType(tester, AmmunitionType.bolts);
    expect(reload(), ReloadAction.majorAction);
    expect(find.text('Major Action'), findsOneWidget);

    await selectReloadAction(tester, ReloadAction.none);
    await tester.tap(find.byType(FormDropdown<AmmunitionType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arrows').last);
    await tester.pumpAndSettle();
    expect(reload(), ReloadAction.none);
  });

  testWidgets('only a bow or a crossbow has ammunition', (tester) async {
    await setTestScreenSize(tester);
    await pumpSection(tester);
    await openAddWeaponDialog(tester);

    T? valueOf<T extends Enum>() =>
        tester.widget<FormDropdown<T>>(find.byType(FormDropdown<T>)).value;
    Future<void> selectGroup(String name) async {
      await tester.tap(find.byType(FormDropdown<WeaponGroup>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    await selectAmmunitionType(tester, AmmunitionType.bolts);
    expect(valueOf<WeaponGroup>(), WeaponGroup.bows);

    await selectGroup('Spears');
    expect(valueOf<AmmunitionType>(), isNull);
    expect(valueOf<ReloadAction>(), ReloadAction.minorAction);

    await selectGroup('Bows');
    expect(valueOf<AmmunitionType>(), AmmunitionType.arrows);
  });

  testWidgets('shows the reload cost lowered by a talent', (tester) async {
    await setTestScreenSize(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RangedWeaponsSection(
            attributes: const [],
            weapons: [
              EquipmentCatalog.rangedWeapons.firstWhere(
                (weapon) => weapon.catalogId == 'crossbow',
              ),
            ],
            talents: const [
              CharacterTalent(
                talentId: 'archery_style',
                level: TalentLevel.master,
                source: CharacterTalentSource(
                  type: CharacterTalentSourceType.other,
                  id: 'test',
                ),
              ),
            ],
            onUpdateWeapon: (_) {},
            onRemoveWeapon: (_) {},
            onRoll: (_) {},
            onRangedAttack: (_) {},
            equippedWeaponId: null,
            weaponInHandsId: null,
            onEquipWeapon: (_) {},
            equippedAmmunition: null,
          ),
        ),
      ),
    );

    expect(find.textContaining('Minor Action'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();
    expect(
      find.text('Archery Style (Master)\nUsually: Major Action'),
      findsOneWidget,
    );
    expect(find.text('Edit Ranged Weapon'), findsNothing);
  });

  for (final catalogWeapon in EquipmentCatalog.rangedWeapons) {
    testWidgets('edits the ${catalogWeapon.name} and keeps its group and '
        'ammunition', (tester) async {
      await setTestScreenSize(tester);
      RangedWeapon? saved;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => saved = await RangedWeaponEditor.show(
                context,
                existingWeapon: catalogWeapon,
              ),
              child: const Text('Edit'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      if (catalogWeapon.ammunitionType case final type?) {
        final ammunition = tester.widget<FormDropdown<AmmunitionType>>(
          find.byType(FormDropdown<AmmunitionType>),
        );
        expect(ammunition.items, [type]);
      }
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(saved?.weaponGroup, catalogWeapon.weaponGroup);
      expect(saved?.ammunitionType, catalogWeapon.ammunitionType);
      expect(saved?.reload, catalogWeapon.reload);
      expect(saved?.minStrength, catalogWeapon.minStrength);
    });
  }
}
