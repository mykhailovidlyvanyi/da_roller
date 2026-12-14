//test/widgets/character/character_controller_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/widgets/character/attributes/attributes_section.dart';
import 'package:da_roller/widgets/character/attributes/compact_attributes_panel.dart';
import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';
import 'package:da_roller/widgets/character/weapons/melee_weapons_section.dart';
import 'package:da_roller/widgets/character/weapons/ranged_weapons_section.dart';

void main() {
  MeleeWeapon melee(String name) => CharacterEquipmentService.createMeleeWeapon(
    EquipmentCatalog.meleeWeapons.firstWhere((weapon) => weapon.name == name),
  );

  RangedWeapon ranged(String name) =>
      CharacterEquipmentService.createRangedWeapon(
        EquipmentCatalog.rangedWeapons.firstWhere(
          (weapon) => weapon.name == name,
        ),
      );

  Shield shield() => CharacterEquipmentService.createShield(
    EquipmentCatalog.shields.firstWhere(
      (shield) => shield.catalogId == 'heavy_shield',
    ),
  );

  List<CharacterTalent> talent(String id, TalentLevel level) => [
    for (final rank in TalentLevel.values.take(level.index + 1))
      CharacterTalent(
        talentId: id,
        level: rank,
        source: const CharacterTalentSource(
          type: CharacterTalentSourceType.other,
          id: 'test',
        ),
      ),
  ];

  Armor armor(String catalogId) => CharacterEquipmentService.createArmor(
    EquipmentCatalog.armors.firstWhere((armor) => armor.catalogId == catalogId),
  );

  Character character({
    List<Armor> armors = const [],
    List<MeleeWeapon> meleeWeapons = const [],
    List<RangedWeapon> rangedWeapons = const [],
    List<Shield> shields = const [],
    List<AmmunitionStack> ammunition = const [],
    CharacterEquipment equipment = const CharacterEquipment(),
    List<CharacterTalent> talents = const [],
    bool isMounted = false,
    int currentHealth = 30,
  }) {
    return Character(
      level: 1,
      info: const CharacterInfo(characterClassId: 'warrior'),
      inventory: CharacterInventory(
        meleeWeapons: meleeWeapons,
        rangedWeapons: rangedWeapons,
        shields: shields,
        armors: armors,
        ammunitionStorage: AmmunitionStorage(stacks: ammunition),
      ),
      equipment: equipment,
      talents: talents,
      combat: CharacterCombat(
        isMounted: isMounted,
        currentHealth: currentHealth,
      ),
    );
  }

  // Shows the sheet of [initial]. Returns the character as last changed.
  Future<Character Function()> pumpController(
    WidgetTester tester,
    Character initial, {
    ValueChanged<DiceRoll>? onRoll,
    RollDice? rollDice,
    bool foldable = false,
  }) async {
    tester.view.physicalSize = const Size(1600, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var latest = initial;
    var attributesFolded = false;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CharacterController(
              character: initial,
              onCharacterChanged: (character) => latest = character,
              onRoll:
                  rollDice ??
                  (roll) async {
                    onRoll?.call(roll);
                    return null;
                  },
              attributesFolded: attributesFolded,
              onAttributesFoldedChanged: foldable
                  ? (folded) => setState(() => attributesFolded = folded)
                  : null,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    return () => latest;
  }

  Finder radioIn<T extends Widget>(String weaponId) => find.descendant(
    of: find.byType(T),
    matching: find.byWidgetPredicate(
      (widget) => widget is Radio<String> && widget.value == weaponId,
    ),
  );

  group('armour', () {
    int shown(WidgetTester tester, String key) =>
        tester.widget<CombatStatCard>(find.byKey(ValueKey(key))).value!;

    testWidgets('equipped armour without training lowers Defence, Speed '
        'and Dexterity tests', (tester) async {
      final mail = armor('light_mail_armour');
      await pumpController(
        tester,
        character(
          armors: [mail],
          equipment: CharacterEquipment(equippedArmorId: mail.id),
        ),
      );

      expect(shown(tester, 'combat_armor_rating'), 5);
      expect(shown(tester, 'combat_armor_penalty'), -2);
      expect(shown(tester, 'combat_defence'), 8);
      expect(shown(tester, 'combat_speed'), 8);
      expect(find.byKey(const ValueKey('attribute_roll_penalty')), findsOne);
    });

    testWidgets('equipping and taking off armour updates the combat section', (
      tester,
    ) async {
      final mail = armor('light_mail_armour');
      final current = await pumpController(tester, character(armors: [mail]));

      expect(shown(tester, 'combat_armor_rating'), 0);
      expect(shown(tester, 'combat_defence'), 10);
      expect(shown(tester, 'combat_speed'), 10);

      final equip = find.text('Equip');
      await tester.ensureVisible(equip);
      await tester.tap(equip);
      await tester.pumpAndSettle();

      expect(current().equipment.equippedArmorId, mail.id);
      expect(shown(tester, 'combat_armor_rating'), 5);
      expect(shown(tester, 'combat_armor_penalty'), -2);
      expect(shown(tester, 'combat_defence'), 8);
      expect(shown(tester, 'combat_speed'), 8);
      expect(find.byKey(const ValueKey('attribute_roll_penalty')), findsOne);

      final unequip = find.text('Unequip');
      await tester.ensureVisible(unequip);
      await tester.tap(unequip);
      await tester.pumpAndSettle();

      expect(current().equipment.equippedArmorId, isNull);
      expect(shown(tester, 'combat_armor_rating'), 0);
      expect(shown(tester, 'combat_armor_penalty'), 0);
      expect(shown(tester, 'combat_defence'), 10);
      expect(shown(tester, 'combat_speed'), 10);
      expect(
        find.byKey(const ValueKey('attribute_roll_penalty')),
        findsNothing,
      );
    });

    testWidgets('Armor Training Master keeps half the armour against '
        'penetrating damage', (tester) async {
      final mail = armor('light_mail_armour');
      final current = await pumpController(
        tester,
        character(
          armors: [mail],
          equipment: CharacterEquipment(equippedArmorId: mail.id),
          talents: talent('armor_training', TalentLevel.master),
        ),
      );

      final toggle = find.descendant(
        of: find.byKey(const ValueKey('combat_penetrating_damage')),
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      final damage = find.descendant(
        of: find.byKey(const ValueKey('combat_damage_taken')),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(damage);
      await tester.enterText(damage, '8');
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      // Light mail has armour 5: half of it, rounded down, is 2.
      expect(current().combat.currentHealth, 24);
    });

    testWidgets('the Dexterity penalty lowers a Dexterity attack', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      final mail = armor('light_mail_armour');
      await pumpController(
        tester,
        character(
          armors: [mail],
          equipment: CharacterEquipment(equippedArmorId: mail.id),
        ),
        onRoll: rolls.add,
      );

      // The Fist attacks with Dexterity (Brawling).
      await tester.tap(
        find
            .descendant(
              of: find.byType(MeleeWeaponsSection),
              matching: find.byTooltip('Roll attack'),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(rolls.single.modifier, -2);
    });

    testWidgets('Armor Training keeps the penalty to Speed only', (
      tester,
    ) async {
      final mail = armor('light_mail_armour');
      await pumpController(
        tester,
        character(
          armors: [mail],
          equipment: CharacterEquipment(equippedArmorId: mail.id),
          talents: talent('armor_training', TalentLevel.novice),
        ),
      );

      expect(shown(tester, 'combat_defence'), 10);
      expect(shown(tester, 'combat_speed'), 8);
      expect(
        find.byKey(const ValueKey('attribute_roll_penalty')),
        findsNothing,
      );
    });
  });

  group('shield bonus', () {
    int shownShieldBonus(WidgetTester tester) => tester
        .widget<CombatStatCard>(
          find.byKey(const ValueKey('combat_shield_bonus')),
        )
        .value!;

    testWidgets('equipping a shield sets the shield bonus', (tester) async {
      final heavyShield = shield();
      await pumpController(
        tester,
        character(
          shields: [heavyShield],
          talents: talent('weapon_and_shield_style', TalentLevel.novice),
        ),
      );

      expect(shownShieldBonus(tester), 0);

      final equip = find.text('Equip');
      await tester.ensureVisible(equip);
      await tester.tap(equip);
      await tester.pumpAndSettle();

      expect(shownShieldBonus(tester), 3);
    });

    testWidgets('a heavy shield gives +1 without Weapon and Shield Style', (
      tester,
    ) async {
      final heavyShield = shield();
      await pumpController(
        tester,
        character(
          shields: [heavyShield],
          equipment: CharacterEquipment(equippedShieldId: heavyShield.id),
        ),
      );

      expect(shownShieldBonus(tester), 1);
    });
  });

  group('attributes column', () {
    testWidgets('folds into the narrow panel and back', (tester) async {
      await pumpController(tester, character(), foldable: true);

      await tester.tap(find.byIcon(Icons.keyboard_arrow_left));
      await tester.pumpAndSettle();
      expect(find.byType(CompactAttributesPanel), findsOneWidget);
      expect(find.byType(AttributesSection), findsNothing);

      await tester.tap(find.byIcon(Icons.keyboard_arrow_right));
      await tester.pumpAndSettle();
      expect(find.byType(CompactAttributesPanel), findsNothing);
      expect(find.byType(AttributesSection), findsOneWidget);
    });
  });

  group('shield and weapons', () {
    testWidgets('equipping a crossbow takes the shield off', (tester) async {
      final crossbow = ranged('Crossbow');
      final heavyShield = shield();
      final current = await pumpController(
        tester,
        character(
          rangedWeapons: [crossbow],
          shields: [heavyShield],
          equipment: CharacterEquipment(equippedShieldId: heavyShield.id),
        ),
      );

      await tester.tap(radioIn<RangedWeaponsSection>(crossbow.id));
      await tester.pumpAndSettle();

      expect(current().equipment.equippedRangedWeaponId, crossbow.id);
      expect(current().equipment.equippedShieldId, isNull);
    });

    testWidgets('equipping a shield takes the crossbow off', (tester) async {
      final crossbow = ranged('Crossbow');
      final heavyShield = shield();
      final current = await pumpController(
        tester,
        character(
          rangedWeapons: [crossbow],
          shields: [heavyShield],
          equipment: CharacterEquipment(equippedRangedWeaponId: crossbow.id),
        ),
      );

      final equip = find.text('Equip');
      await tester.ensureVisible(equip);
      await tester.tap(equip);
      await tester.pumpAndSettle();

      expect(current().equipment.equippedShieldId, heavyShield.id);
      expect(current().equipment.equippedRangedWeaponId, isNull);
    });

    testWidgets('editing the equipped weapon to two-handed takes the shield '
        'off', (tester) async {
      final longsword = melee('Longsword');
      final heavyShield = shield();
      final current = await pumpController(
        tester,
        character(
          meleeWeapons: [longsword],
          shields: [heavyShield],
          equipment: CharacterEquipment(
            equippedMeleeWeaponId: longsword.id,
            equippedShieldId: heavyShield.id,
          ),
        ),
      );

      await tester.tap(
        find.descendant(
          of: find.byType(MeleeWeaponsSection),
          matching: find.text('Longsword'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two-handed'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(current().inventory.meleeWeapons.single.isTwoHanded, isTrue);
      expect(current().equipment.equippedMeleeWeaponId, longsword.id);
      expect(current().equipment.equippedShieldId, isNull);
    });
  });

  group('ammunition', () {
    AmmunitionStack stack(Ammunition ammunition) =>
        AmmunitionStack(ammunition: ammunition, quantity: 20);

    Finder rangedAttackButton() => find.descendant(
      of: find.byType(RangedWeaponsSection),
      matching: find.byTooltip('Roll attack'),
    );

    testWidgets('equipping a crossbow equips bolts', (tester) async {
      final crossbow = ranged('Crossbow');
      final arrows = stack(EquipmentCatalog.arrows);
      final bolts = stack(EquipmentCatalog.bolts);
      final current = await pumpController(
        tester,
        character(
          rangedWeapons: [crossbow],
          ammunition: [arrows, bolts],
          equipment: CharacterEquipment(equippedAmmunitionId: arrows.id),
        ),
      );

      await tester.tap(radioIn<RangedWeaponsSection>(crossbow.id));
      await tester.pumpAndSettle();

      expect(current().equipment.equippedAmmunitionId, bolts.id);
    });

    testWidgets('a bow shoots arrows and uses one up', (tester) async {
      final bow = ranged('Shortbow');
      final arrows = stack(EquipmentCatalog.arrows);
      DiceRoll? roll;
      final current = await pumpController(
        tester,
        character(
          rangedWeapons: [bow],
          ammunition: [arrows],
          equipment: CharacterEquipment(
            equippedRangedWeaponId: bow.id,
            equippedAmmunitionId: arrows.id,
          ),
        ),
        onRoll: (value) => roll = value,
      );

      await tester.tap(rangedAttackButton());
      await tester.pumpAndSettle();

      expect(roll, isNotNull);
      expect(current().inventory.ammunitionStorage.stacks.single.quantity, 19);
    });

    testWidgets('a bow cannot shoot bolts', (tester) async {
      final bow = ranged('Shortbow');
      final bolts = stack(EquipmentCatalog.bolts);
      await pumpController(
        tester,
        character(
          rangedWeapons: [bow],
          ammunition: [bolts],
          equipment: CharacterEquipment(
            equippedRangedWeaponId: bow.id,
            equippedAmmunitionId: bolts.id,
          ),
        ),
      );

      final button = tester.widget<IconButton>(
        find.ancestor(
          of: rangedAttackButton(),
          matching: find.byType(IconButton),
        ),
      );

      expect(button.onPressed, isNull);
    });
  });

  group('mounted talent bonuses', () {
    String defence(WidgetTester tester) {
      final card = find.ancestor(
        of: find.text('Defence'),
        matching: find.byType(CombatStatCard),
      );

      return tester.widget<CombatStatCard>(card).value.toString();
    }

    testWidgets('Riding Master adds +1 Defence while mounted', (tester) async {
      final talents = talent('riding', TalentLevel.master);

      await pumpController(tester, character(talents: talents));
      final onFoot = defence(tester);

      await pumpController(
        tester,
        character(talents: talents, isMounted: true),
      );

      expect(int.parse(defence(tester)), int.parse(onFoot) + 1);
    });

    testWidgets('Mounted Combat Style Expert adds +1 damage while mounted', (
      tester,
    ) async {
      final longsword = melee('Longsword');
      final rolls = <DiceRoll>[];

      await pumpController(
        tester,
        character(
          meleeWeapons: [longsword],
          equipment: CharacterEquipment(equippedMeleeWeaponId: longsword.id),
          talents: talent('mounted_combat_style', TalentLevel.expert),
          isMounted: true,
        ),
        onRoll: rolls.add,
      );

      expect(
        find.descendant(
          of: find.byType(MeleeWeaponsSection),
          matching: find.textContaining('+1T'),
        ),
        findsWidgets,
      );

      await tester.tap(
        find
            .descendant(
              of: find.byType(MeleeWeaponsSection),
              matching: find.byTooltip('Roll damage'),
            )
            .first,
      );

      expect(rolls.single.bonusModifier, 1);
      expect(rolls.single.bonusModifierLabel, 'Talent');
    });
  });

  group('dying', () {
    testWidgets('a character at 0 Health cannot attack from the sheet', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      await pumpController(
        tester,
        character(currentHealth: 0),
        onRoll: rolls.add,
      );

      await tester.tap(
        find
            .descendant(
              of: find.byType(MeleeWeaponsSection),
              matching: find.byTooltip('Roll attack'),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(rolls, isEmpty);
      expect(find.byKey(const ValueKey('dying_rounds_card')), findsOneWidget);
    });

    testWidgets('the same character with Health attacks as usual', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      await pumpController(tester, character(), onRoll: rolls.add);

      await tester.tap(
        find
            .descendant(
              of: find.byType(MeleeWeaponsSection),
              matching: find.byTooltip('Roll attack'),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(rolls, hasLength(1));
    });
  });

  group('rest', () {
    testWidgets('an hour of rest rolls 1d6 + Magic and adds the Mana', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      final current = await pumpController(
        tester,
        character().copyWith(
          attributes: [
            for (final attribute in character().attributes)
              attribute.name == 'MAGIC'
                  ? CharacterAttribute(name: 'MAGIC', baseValue: 3)
                  : attribute,
          ],
          combat: CharacterCombat(maxMana: 20, currentMana: 10),
        ),
        rollDice: (roll) async {
          rolls.add(roll);
          return DiceRollResult(roll: roll, diceResults: [4]);
        },
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('recovery_mana_hour')),
      );
      await tester.tap(find.byKey(const ValueKey('recovery_mana_hour')));
      await tester.pumpAndSettle();

      expect(rolls.single.type, DiceRollType.simple1d6roll);
      expect(rolls.single.diceCount, 1);
      expect(rolls.single.modifierLabel, 'Magic');
      expect(rolls.single.modifier, 3);
      // 4 on the die + 3 Magic.
      expect(current().combat.currentMana, 17);
    });

    testWidgets('Mana from rest never goes above max Mana', (tester) async {
      final current = await pumpController(
        tester,
        character().copyWith(
          combat: CharacterCombat(maxMana: 20, currentMana: 18),
        ),
        rollDice: (roll) async => DiceRollResult(roll: roll, diceResults: [6]),
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('recovery_mana_hour')),
      );
      await tester.tap(find.byKey(const ValueKey('recovery_mana_hour')));
      await tester.pumpAndSettle();

      expect(current().combat.currentMana, 20);
    });
  });

  group('class powers and resistances', () {
    testWidgets('shows the class powers gained up to the level', (
      tester,
    ) async {
      await pumpController(
        tester,
        Character(
          level: 4,
          info: const CharacterInfo(characterClassId: 'rogue'),
        ),
      );

      expect(find.byKey(const ValueKey('class-power-backstab')), findsOne);
      expect(find.text('Backstab'), findsOneWidget);
      expect(find.text('Feint'), findsOneWidget);
      expect(find.text('Dirty Fighting'), findsNothing);
    });

    testWidgets('shows the chosen stunt type of the epic power', (
      tester,
    ) async {
      await pumpController(
        tester,
        Character(
          level: 20,
          info: const CharacterInfo(characterClassId: 'warrior'),
          classSelection: CharacterClassSelection(
            powerSelections: const {
              'warrior_epic_warrior': ['exploration'],
            },
          ),
        ),
      );

      expect(find.text('Epic Warrior: Exploration'), findsOneWidget);
    });

    testWidgets('shows the resistances of the Background', (tester) async {
      await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(
            characterClassId: 'warrior',
            race: 'dwarf',
            backgroundId: 'duster',
          ),
        ),
      );

      expect(find.text('RESISTANCES'), findsOneWidget);
      expect(find.text('Magic +2'), findsOneWidget);
    });
  });
}
