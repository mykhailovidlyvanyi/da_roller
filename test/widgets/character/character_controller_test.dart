//test/widgets/character/character_controller_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/actions_section/actions_section.dart';
import 'package:da_roller/widgets/character/attributes/attributes_section.dart';
import 'package:da_roller/widgets/character/attributes/compact_attributes_panel.dart';
import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';
import 'package:da_roller/widgets/character/class_powers_section/class_powers_section.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';
import 'package:da_roller/widgets/character/combat/combat_section.dart';
import 'package:da_roller/widgets/character/spells/spells_section.dart';
import 'package:da_roller/widgets/character/weapons/ammunition_storage_section.dart';
import 'package:da_roller/widgets/character/common/section_title.dart';
import 'package:da_roller/widgets/character/weapons/expert_strike_picker.dart';
import 'package:da_roller/widgets/character/weapons/melee_weapons_section.dart';
import 'package:da_roller/widgets/character/weapons/ranged_weapons_section.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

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

  // Shows the sheet of [initial]. Returns the character as last changed. Only
  // the sheet of an NPC has the tables of weapons and spells.
  Future<Character Function()> pumpController(
    WidgetTester tester,
    Character initial, {
    ValueChanged<DiceRoll>? onRoll,
    RollDice? rollDice,
    bool foldable = false,
    bool isNpc = false,
    bool isInEncounter = true,
  }) async {
    initial.combat.isInEncounter = isInEncounter;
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
              header: isNpc ? const SizedBox() : null,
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

  Future<void> tapAction(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  // The colour of a button of the actions block, and what its tooltip tells.
  Color? colorOf(WidgetTester tester, String key) => tester
      .widget<Icon>(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(Icon),
        ),
      )
      .color;

  String? tooltipOf(WidgetTester tester, String key) => tester
      .widget<Tooltip>(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(Tooltip),
        ),
      )
      .message;

  // That of an icon on a button of Guard Up, which has two.
  Color? iconColorOf(WidgetTester tester, String key, IconData icon) => tester
      .widget<Icon>(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byIcon(icon),
        ),
      )
      .color;

  const bonusIcons = [Icons.exposure_plus_1, Icons.exposure_plus_2];
  const penaltyIcons = [Icons.exposure_minus_1, Icons.exposure_minus_2];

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

      final unequip = find.byTooltip('Unequip');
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
      await tapAction(tester, 'action-attack-melee_attack');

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

  testWidgets('melee weapons, ranged weapons and spells fold on their own', (
    tester,
  ) async {
    await pumpController(
      tester,
      character().copyWith(
        info: const CharacterInfo(characterClassId: 'mage'),
        spellIds: const ['lightning'],
      ),
      isNpc: true,
    );
    // The ammunition belongs to the block of the ranged weapons.
    const blocks = {
      'section_combat': [CombatSection],
      'section_melee_weapons': [MeleeWeaponsSection],
      'section_ranged_weapons': [
        RangedWeaponsSection,
        AmmunitionStorageSection,
      ],
      'section_spells': [SpellsSection],
    };

    Future<void> tapTitle(String key) async {
      final title = find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(SectionTitle),
      );
      await tester.ensureVisible(title);
      await tester.tap(title);
      await tester.pumpAndSettle();
    }

    for (final folded in blocks.keys) {
      await tapTitle(folded);
      for (final MapEntry(:key, value: contents) in blocks.entries) {
        for (final content in contents) {
          expect(
            find.byType(content),
            key == folded ? findsNothing : findsOneWidget,
            reason: '$content with $folded folded',
          );
        }
      }
      await tapTitle(folded);
    }
  });

  group('shield and weapons', () {
    Character fighter(MeleeWeapon sword, RangedWeapon bow, Shield shield) =>
        character(
          meleeWeapons: [sword],
          rangedWeapons: [bow],
          shields: [shield],
          equipment: CharacterEquipment(
            equippedMeleeWeaponId: sword.id,
            equippedRangedWeaponId: bow.id,
            equippedShieldId: shield.id,
          ),
        );

    int defence(WidgetTester tester) => int.parse(
      tester
          .widget<Text>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('combat_shield_bonus')),
                  matching: find.textContaining(RegExp(r'^\d+$')),
                )
                .first,
          )
          .data!,
    );

    testWidgets('equipping a crossbow leaves the hands as they are', (
      tester,
    ) async {
      final crossbow = ranged('Crossbow');
      final heavyShield = shield();
      final current = await pumpController(
        tester,
        character(
          rangedWeapons: [crossbow],
          shields: [heavyShield],
          equipment: CharacterEquipment(equippedShieldId: heavyShield.id),
        ),
        isNpc: true,
      );

      await tester.tap(radioIn<RangedWeaponsSection>(crossbow.id));
      await tester.pumpAndSettle();

      expect(current().equipment.equippedRangedWeaponId, crossbow.id);
      expect(current().equipment.equippedShieldId, heavyShield.id);
      expect(current().isBowInHands, isFalse);
    });

    Finder inBlock(String block, String text) => find.descendant(
      of: find.byKey(ValueKey('section_${block}_weapons')),
      matching: find.text(text),
    );

    testWidgets('the shield does not protect while the bow is in the hands', (
      tester,
    ) async {
      final current = await pumpController(
        tester,
        fighter(melee('Longsword'), ranged('Crossbow'), shield()),
        isNpc: true,
      );
      expect(defence(tester), 1);
      expect(inBlock('melee', 'In hands: Longsword + Heavy Shield'), findsOne);

      await tester.tap(inBlock('ranged', 'Switch to: Crossbow'));
      await tester.pumpAndSettle();
      expect(defence(tester), 0);
      expect(current().isBowInHands, isTrue);
      expect(current().combat.minorActionsUsed, 0);

      // The change in one block shows in the other.
      expect(inBlock('ranged', 'In hands: Crossbow'), findsOne);
      await tester.tap(inBlock('melee', 'Switch to: Longsword + Heavy Shield'));
      await tester.pumpAndSettle();
      expect(defence(tester), 1);
      expect(current().combat.shieldActive, isTrue);
      expect(inBlock('melee', 'In hands: Longsword + Heavy Shield'), findsOne);
      expect(inBlock('ranged', 'Switch to: Crossbow'), findsOne);
    });

    testWidgets('drawing the bow takes one minor action', (tester) async {
      final current = await pumpController(
        tester,
        fighter(melee('Longsword'), ranged('Crossbow'), shield()),
      );

      final draw = find.byKey(const ValueKey('action-perform-draw_bow'));
      await tester.ensureVisible(draw);
      await tester.tap(draw);
      await tester.pumpAndSettle();

      expect(current().isBowInHands, isTrue);
      expect(current().combat.minorActionsUsed, 1);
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
        isNpc: true,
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
        isNpc: true,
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
            isBowInHands: true,
          ),
        ),
        rollDice: (value) async {
          roll = value;
          return DiceRollResult(roll: value, diceResults: [1, 2, 3]);
        },
        isNpc: true,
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
            isBowInHands: true,
          ),
        ),
        isNpc: true,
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

    testWidgets('the Mount action and the Mounted switch follow each other', (
      tester,
    ) async {
      const mount = 'action-perform-mount';
      const dismount = 'action-perform-dismount';
      final current = await pumpController(
        tester,
        character(talents: talent('riding', TalentLevel.novice)),
      );
      final card = find.byKey(const ValueKey('combat_mounted'));
      bool? switchValue() => tester.widget<CombatStatCard>(card).toggleValue;

      await tapAction(tester, mount);
      expect(current().combat.isMounted, isTrue);
      expect(switchValue(), isTrue);
      expect(current().combat.minorActionsUsed, 0);

      await tapAction(tester, dismount);
      expect(current().combat.isMounted, isFalse);
      expect(switchValue(), isFalse);

      final height = tester.getSize(find.byType(ActionsSection)).height;
      final toggle = find.descendant(of: card, matching: find.byType(Switch));
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(current().combat.isMounted, isTrue);
      expect(find.byKey(const ValueKey(dismount)), findsOne);
      expect(find.byKey(const ValueKey(mount)), findsNothing);
      expect(tester.getSize(find.byType(ActionsSection)).height, height);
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
        isNpc: true,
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
      expect(rolls.single.bonusModifierLabel, 'Mounted Combat Style');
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

      await tapAction(tester, 'action-attack-melee_attack');

      expect(rolls, isEmpty);
      expect(find.byKey(const ValueKey('dying_rounds_card')), findsOneWidget);
    });

    testWidgets('the same character with Health attacks as usual', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      await pumpController(tester, character(), onRoll: rolls.add);

      await tapAction(tester, 'action-attack-melee_attack');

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
      // The actions block names the powers too.
      Finder power(String name) => find.descendant(
        of: find.byType(ClassPowersSection),
        matching: find.text(name),
      );
      expect(power('Backstab'), findsOneWidget);
      expect(power('Feint'), findsOneWidget);
      expect(power('Dirty Fighting'), findsNothing);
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

    const strength = DiceRoll(
      type: DiceRollType.attribute,
      diceCount: 3,
      subject: AttributeRollSubject('STRENGTH'),
    );

    for (final (race, background, id, bonus) in [
      ('dwarf', 'duster', 'magic_attacks', 2),
      ('qunari', 'beresaad_qunari', 'magic_effects', -1),
    ]) {
      testWidgets('the resistance of $background counts for one test', (
        tester,
      ) async {
        final rolls = <DiceRoll>[];
        await pumpController(
          tester,
          Character(
            level: 1,
            info: CharacterInfo(
              characterClassId: 'warrior',
              race: race,
              backgroundId: background,
            ),
          ),
          rollDice: (roll) async {
            rolls.add(roll);
            return DiceRollResult(
              roll: roll,
              diceResults: List.filled(roll.diceCount, 1),
            );
          },
        );
        final key = 'resistance-$id';
        bool isOn() => tester
            .widget<FilterChip>(
              find.descendant(
                of: find.byKey(ValueKey(key)),
                matching: find.byType(FilterChip),
              ),
            )
            .selected;
        Future<void> roll(DiceRoll roll) async {
          tester
              .widget<CharacterSheet>(find.byType(CharacterSheet))
              .onRoll(roll);
          await tester.pumpAndSettle();
        }

        await roll(strength);
        expect(rolls.last.totalModifier, 0);

        // A second tap turns it off.
        await tapAction(tester, key);
        expect(isOn(), isTrue);
        await tapAction(tester, key);
        expect(isOn(), isFalse);

        // These resist nothing and leave it on.
        await tapAction(tester, key);
        for (final (type, subject) in <(DiceRollType, DiceRollSubject)>[
          (DiceRollType.attack, const AttackRollSubject(weaponName: 'Axe')),
          (DiceRollType.damage, const DamageRollSubject(weaponName: 'Axe')),
          (DiceRollType.attribute, const InitiativeRollSubject()),
        ]) {
          await roll(DiceRoll(type: type, diceCount: 3, subject: subject));
          expect(rolls.last.totalModifier, 0);
        }
        expect(isOn(), isTrue);

        await roll(strength);
        expect(rolls.last.totalModifier, bonus);
        expect(rolls.last.bonusModifierLabel, 'Resistance: Magic');
        expect(isOn(), isFalse);

        await roll(strength);
        expect(rolls.last.totalModifier, 0);
      });
    }

    testWidgets('a resistance does not stack with Stay Aware', (tester) async {
      final rolls = <DiceRoll>[];
      await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(
            characterClassId: 'warrior',
            race: 'dwarf',
            backgroundId: 'duster',
          ),
          combat: CharacterCombat(
            effects: const [CombatEffect(CombatEffectKind.stayAware)],
          ),
        ),
        onRoll: rolls.add,
      );

      await tapAction(tester, 'resistance-magic_attacks');
      final sheet = tester.widget<CharacterSheet>(find.byType(CharacterSheet));
      sheet.onRoll(strength);
      await tester.pumpAndSettle();
      expect(rolls.single.totalModifier, 2);
    });
  });

  group('actions', () {
    testWidgets('the actions and the inventory go right after the combat', (
      tester,
    ) async {
      await pumpController(tester, character());

      final tops = [
        for (final key in [
          'section_combat',
          'section_actions',
          'section_inventory_board',
          'section_weapon_proficiencies',
        ])
          tester.getTopLeft(find.byKey(ValueKey(key))).dy,
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('an opened attack tells its modifiers, range and weapon', (
      tester,
    ) async {
      final bow = ranged('Longbow');
      await pumpController(
        tester,
        character(
          rangedWeapons: [bow],
          equipment: CharacterEquipment(
            equippedRangedWeaponId: bow.id,
            isBowInHands: true,
          ),
        ).copyWith(
          attributes: [
            for (final attribute in character().attributes)
              attribute.name == 'DEXTERITY'
                  ? CharacterAttribute(name: 'DEXTERITY', baseValue: 3)
                  : attribute,
          ],
        ),
      );
      await tapAction(tester, 'action-attack-ranged_attack');
      await tester.tap(find.text('Ranged Attack'));
      await tester.pumpAndSettle();

      final modifiers = tester
          .widget<Text>(
            find.byKey(const ValueKey('action-modifiers-ranged_attack')),
          )
          .textSpan!
          .toPlainText();
      expect(modifiers, contains('Attack: +3 (+3 Dexterity)'));
      expect(
        modifiers,
        contains('Range: ${bow.shortRange}/${bow.longRange} yd'),
      );
      expect(
        find.byKey(const ValueKey('action-weapon-ranged_attack')),
        findsOne,
      );
    });

    testWidgets('a spell tells its penetrating damage and spellpower', (
      tester,
    ) async {
      await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(characterClassId: 'mage'),
          spellIds: const ['lightning'],
        ),
      );
      await tapAction(tester, 'actions-spells');

      final spell = find.byKey(const ValueKey('action-spell.lightning'));
      for (final text in ['pen.', RegExp(r'\) vs \d+')]) {
        expect(
          find.descendant(of: spell, matching: find.textContaining(text)),
          findsOne,
        );
      }
    });

    testWidgets('the grimoire opens with only long spells in it', (
      tester,
    ) async {
      await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(characterClassId: 'mage'),
          spellIds: const ['rock_armor'],
        ),
      );
      await tapAction(tester, 'actions-open-grimoire');

      expect(find.byKey(const ValueKey('grimoire-cast-rock_armor')), findsOne);
    });

    testWidgets('a tap on an action shows its description', (tester) async {
      await pumpController(tester, character());
      final description = find.textContaining('You get +2 Defence');

      expect(description, findsNothing);
      await tester.ensureVisible(find.text('Defend'));
      await tester.tap(find.text('Defend'));
      await tester.pumpAndSettle();
      expect(description, findsOneWidget);
    });

    testWidgets('Charge attacks with +1', (tester) async {
      final rolls = <DiceRoll>[];
      await pumpController(tester, character(), onRoll: rolls.add);

      await tapAction(tester, 'action-attack-melee_attack');
      await tapAction(tester, 'action-attack-charge');

      expect(rolls[1].totalModifier, rolls[0].totalModifier + 1);
    });

    testWidgets('a ranged attack spends ammunition until none is left', (
      tester,
    ) async {
      final bow = ranged('Longbow');
      final rolls = <DiceRoll>[];
      final current = await pumpController(
        tester,
        character(
          rangedWeapons: [bow],
          ammunition: [
            AmmunitionStack(
              id: 'arrows',
              ammunition: Ammunition(name: 'Arrows', type: bow.ammunitionType),
              quantity: 1,
            ),
          ],
          equipment: CharacterEquipment(
            equippedRangedWeaponId: bow.id,
            equippedAmmunitionId: 'arrows',
            isBowInHands: true,
          ),
        ),
        rollDice: (roll) async {
          rolls.add(roll);
          return DiceRollResult(
            roll: roll,
            diceResults: List.filled(roll.diceCount, 1),
          );
        },
      );

      await tapAction(tester, 'action-attack-ranged_attack');
      expect(current().inventory.ammunitionStorage.stacks.single.quantity, 0);
      // The attack and the Reload action.
      expect(find.textContaining('No ammunition'), findsNWidgets(2));

      await tapAction(tester, 'action-attack-ranged_attack');
      await tapAction(tester, 'action-damage-ranged_attack');
      expect(rolls.map((roll) => roll.type), [
        DiceRollType.attack,
        DiceRollType.damage,
      ]);
    });

    testWidgets('a tap while the dice are rolling spends no ammunition', (
      tester,
    ) async {
      final bow = ranged('Longbow');
      var isRolling = false;
      final current = await pumpController(
        tester,
        character(
          rangedWeapons: [bow],
          ammunition: [
            AmmunitionStack(
              id: 'arrows',
              ammunition: Ammunition(name: 'Arrows', type: bow.ammunitionType),
              quantity: 9,
            ),
          ],
          equipment: CharacterEquipment(
            equippedRangedWeaponId: bow.id,
            isBowInHands: true,
            equippedAmmunitionId: 'arrows',
          ),
        ),
        // As the game screen does: one roll at a time.
        rollDice: (roll) async {
          if (isRolling) return null;

          isRolling = true;
          await Future<void>.delayed(const Duration(seconds: 1));
          isRolling = false;
          return DiceRollResult(roll: roll, diceResults: [1, 2, 3]);
        },
      );
      final attack = find.byKey(const ValueKey('action-attack-ranged_attack'));

      await tester.ensureVisible(attack);
      await tester.tap(attack);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(attack);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(current().inventory.ammunitionStorage.stacks.single.quantity, 8);
      expect(current().combat.majorActionsUsed, 1);
    });

    for (final isArcher in [false, true]) {
      testWidgets('a shot bow must be reloaded'
          '${isArcher ? ', freely by an archer' : ''}', (tester) async {
        final bow = ranged('Longbow');
        final rolls = <DiceRoll>[];
        final current = await pumpController(
          tester,
          character(
            rangedWeapons: [bow],
            talents: isArcher
                ? talent('archery_style', TalentLevel.expert)
                : const [],
            ammunition: [
              AmmunitionStack(
                id: 'arrows',
                ammunition: Ammunition(
                  name: 'Arrows',
                  type: bow.ammunitionType,
                ),
                quantity: 9,
              ),
            ],
            equipment: CharacterEquipment(
              equippedRangedWeaponId: bow.id,
              isBowInHands: true,
              equippedAmmunitionId: 'arrows',
            ),
          ),
          rollDice: (roll) async {
            rolls.add(roll);
            return DiceRollResult(roll: roll, diceResults: [1, 2, 3]);
          },
        );
        await tapAction(tester, 'action-attack-ranged_attack');
        expect(find.textContaining('Not loaded'), findsOneWidget);

        await tapAction(tester, 'action-attack-ranged_attack');
        expect(rolls, hasLength(1));

        await tapAction(tester, 'action-perform-reload');
        expect(current().combat.minorActionsUsed, isArcher ? 0 : 1);
        expect(find.textContaining('Already loaded'), findsOneWidget);

        await tapAction(tester, 'action-attack-ranged_attack');
        expect(rolls, hasLength(2));
        await tapAction(tester, 'end-encounter');
        expect(find.textContaining('Already loaded'), findsOneWidget);
      });
    }

    testWidgets('the book button opens the grimoire, not the spell list', (
      tester,
    ) async {
      await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(characterClassId: 'mage'),
          spellIds: const ['lightning'],
        ),
      );

      await tapAction(tester, 'actions-open-grimoire');

      expect(find.byKey(const ValueKey('grimoire-panel')), findsOneWidget);
      expect(find.byKey(const ValueKey('action-cast-lightning')), findsNothing);
    });

    testWidgets('the buttons of a used action are grey but work', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      final current = await pumpController(
        tester,
        character(),
        rollDice: (roll) async {
          rolls.add(roll);
          return DiceRollResult(roll: roll, diceResults: [1, 2, 3]);
        },
      );

      Color? color(String key) => colorOf(tester, key);
      const attack = 'action-attack-melee_attack';
      const damage = 'action-damage-melee_attack';
      const heal = 'action-test-heal';
      const move = 'action-perform-move';

      expect(color(attack), AppColors.attackRoll);
      expect(color(move), AppColors.action);

      await tapAction(tester, attack);
      expect(color(attack), AppColors.disabled);
      expect(color(heal), AppColors.disabled);
      expect(color(damage), AppColors.damageRoll);
      expect(color(move), AppColors.action);

      await tapAction(tester, move);
      expect(color(move), AppColors.disabled);

      await tapAction(tester, attack);
      await tapAction(tester, move);
      expect(rolls, hasLength(2));
      expect(current().combat.majorActionsUsed, 2);
      expect(current().combat.minorActionsUsed, 2);

      await tapAction(tester, 'new-turn');
      expect(color(attack), AppColors.attackRoll);
      expect(color(move), AppColors.action);
    });

    testWidgets('Backstab rolls Stealth first, which takes no action', (
      tester,
    ) async {
      const test = 'action-opening-test-backstab';
      final rolls = <DiceRoll>[];
      final mail = armor('light_mail_armour');
      final rogue = character(
        armors: [mail],
        equipment: CharacterEquipment(equippedArmorId: mail.id),
      );
      final current = await pumpController(
        tester,
        rogue.copyWith(
          info: const CharacterInfo(characterClassId: 'rogue'),
          attributes: [
            for (final attribute in rogue.attributes)
              attribute.name == 'DEXTERITY'
                  ? CharacterAttribute(
                      name: 'DEXTERITY',
                      baseValue: 3,
                      focuses: [
                        CharacterFocusAssignment.manual('dexterity_stealth'),
                      ],
                    )
                  : attribute,
          ],
        ),
        rollDice: (roll) async {
          rolls.add(roll);
          return DiceRollResult(roll: roll, diceResults: [1, 2, 3]);
        },
      );

      await tapAction(tester, test);
      final subject = rolls.single.subject;
      expect(
        subject is FocusRollSubject ? subject.focusId : null,
        'dexterity_stealth',
      );
      // Dexterity 3, the focus +2 and the mail without training -2.
      expect(rolls.single.totalModifier, 3);
      expect(current().combat.majorActionsUsed, 0);
      expect(colorOf(tester, test), AppColors.action);

      await tapAction(tester, 'action-attack-backstab');
      expect(current().combat.majorActionsUsed, 1);
      expect(colorOf(tester, test), AppColors.disabled);

      await tester.tap(find.text('Backstab').first);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('action-modifiers-backstab')),
            )
            .textSpan!
            .toPlainText(),
        allOf(
          contains('Test: Dexterity (Stealth) +3'),
          contains('Damage: 1d3 + 1d6'),
        ),
      );
    });

    testWidgets('Backstab with a fist tells the damage to roll by hand', (
      tester,
    ) async {
      const manual = 'action-manual-damage-backstab';
      const damage = 'action-damage-backstab';
      const info = CharacterInfo(characterClassId: 'rogue');

      await pumpController(tester, character().copyWith(info: info));
      expect(tooltipOf(tester, manual), 'Roll 1d3 + 1d6 yourself');
      expect(find.byKey(const ValueKey(damage)), findsNothing);

      // Keyed anew, as the controller keeps its character.
      await tester.pumpWidget(const SizedBox());
      await pumpController(
        tester,
        character(talents: talent('unarmed_style', TalentLevel.novice))
            .copyWith(info: info),
      );
      expect(find.byKey(const ValueKey(manual)), findsNothing);
      expect(find.byKey(const ValueKey(damage)), findsOneWidget);
    });

    testWidgets('a dying rogue cannot roll the Stealth of Backstab', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      await pumpController(
        tester,
        character(currentHealth: 0)
            .copyWith(info: const CharacterInfo(characterClassId: 'rogue')),
        onRoll: rolls.add,
      );

      await tapAction(tester, 'action-opening-test-backstab');
      expect(rolls, isEmpty);
    });

    testWidgets('standing up leaves half of the Move in the same action', (
      tester,
    ) async {
      const move = 'action-perform-move';
      final current = await pumpController(tester, character());
      String? distance(String id) =>
          tester.widget<Text>(find.byKey(ValueKey('action-distance-$id'))).data;
      double height() => tester.getSize(find.byType(ActionsSection)).height;
      final startHeight = height();

      expect(distance('move'), '10 yd');
      expect(distance('drop_prone'), '5 yd');
      expect(distance('mount'), '5 yd');

      await tapAction(tester, move);
      await tapAction(tester, 'action-perform-drop_prone');
      expect(current().combat.isProne, isTrue);
      expect(current().combat.minorActionsUsed, 2);
      expect(distance('move'), '5 yd');
      expect(distance('stand_up'), '5 yd');
      // Both actions are used, yet the rest of the Move is still open.
      expect(colorOf(tester, move), AppColors.action);
      expect(height(), startHeight);

      await tapAction(tester, move);
      expect(current().combat.minorActionsUsed, 2);
      expect(distance('move'), '10 yd');
      expect(colorOf(tester, move), AppColors.disabled);
    });

    testWidgets('the Prone switch and the actions follow each other', (
      tester,
    ) async {
      final current = await pumpController(tester, character());
      Finder card(String id) => find.byKey(ValueKey('combat_$id'));
      bool? valueOf(String id) =>
          tester.widget<CombatStatCard>(card(id)).toggleValue;
      double height() => tester.getSize(find.byType(ActionsSection)).height;
      Future<void> toggle(String id) async {
        final toggle = find.descendant(
          of: card(id),
          matching: find.byType(Switch),
        );
        await tester.ensureVisible(toggle);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
      }

      final startHeight = height();

      // Knocked prone: no action of the hero is spent.
      await toggle('prone');
      expect(current().combat.isProne, isTrue);
      expect(current().combat.minorActionsUsed, 0);
      expect(find.text('Stand up first'), findsOne);
      expect(height(), startHeight);

      await tapAction(tester, 'action-perform-run');
      expect(current().combat.majorActionsUsed, 0);

      await tapAction(tester, 'action-perform-stand_up');
      expect(valueOf('prone'), isFalse);

      await tapAction(tester, 'action-perform-drop_prone');
      expect(valueOf('prone'), isTrue);

      await toggle('mounted');
      expect((valueOf('mounted'), valueOf('prone')), (true, false));
    });

    testWidgets('a damage button is grey until the attack of the turn', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      await pumpController(
        tester,
        character(),
        rollDice: (roll) async {
          rolls.add(roll);
          return DiceRollResult(
            roll: roll,
            diceResults: List.filled(roll.diceCount, 1),
          );
        },
      );
      const damage = 'action-damage-melee_attack';

      expect(colorOf(tester, damage), AppColors.disabled);
      expect(tooltipOf(tester, damage), contains('Roll the attack first'));
      await tapAction(tester, damage);
      expect(rolls, hasLength(1));
      expect(colorOf(tester, damage), AppColors.disabled);

      await tapAction(tester, 'action-attack-melee_attack');
      expect(colorOf(tester, damage), AppColors.damageRoll);
      expect(tooltipOf(tester, damage), 'Roll damage');
      expect(
        colorOf(tester, 'action-damage-all_out_attack'),
        AppColors.disabled,
      );

      await tapAction(tester, damage);
      expect(colorOf(tester, damage), AppColors.disabled);
      expect(tooltipOf(tester, damage), contains('already rolled'));

      await tapAction(tester, 'action-attack-melee_attack');
      expect(colorOf(tester, damage), AppColors.damageRoll);

      await tapAction(tester, 'new-turn');
      expect(colorOf(tester, damage), AppColors.disabled);
      expect(tooltipOf(tester, damage), contains('Roll the attack first'));
    });

    testWidgets('a healing button is grey until the spell is cast', (
      tester,
    ) async {
      var die = 1;
      await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(characterClassId: 'mage'),
          spellIds: const ['heal'],
          combat: CharacterCombat(maxMana: 30, currentMana: 30),
        ),
        rollDice: (roll) async => DiceRollResult(
          roll: roll,
          diceResults: List.filled(roll.diceCount, die),
        ),
      );
      await tapAction(tester, 'actions-spells');
      const healing = 'action-effect-roll-heal';

      expect(colorOf(tester, healing), AppColors.disabled);
      expect(tooltipOf(tester, healing), contains('Cast the spell first'));

      await tapAction(tester, 'action-cast-heal');
      expect(colorOf(tester, healing), AppColors.disabled);
      expect(tooltipOf(tester, healing), contains('casting roll failed'));

      die = 6;
      await tapAction(tester, 'action-cast-heal');
      expect(colorOf(tester, healing), AppColors.health);

      await tapAction(tester, healing);
      expect(colorOf(tester, healing), AppColors.disabled);
      expect(tooltipOf(tester, healing), contains('already rolled'));

      await tapAction(tester, 'action-cast-heal');
      expect(colorOf(tester, healing), AppColors.health);

      // A later failure counts, not the success before it.
      die = 1;
      await tapAction(tester, 'action-cast-heal');
      expect(colorOf(tester, healing), AppColors.disabled);
    });

    testWidgets('Guard Up and Prepare are grey after the major action', (
      tester,
    ) async {
      final current = await pumpController(tester, character());
      const guardUp = 'action-perform-guard_up-guardUp';
      const prepare = 'action-perform-prepare';
      const buttons = ['$guardUp-1', '$guardUp-2', prepare];

      expect(colorOf(tester, prepare), AppColors.action);
      for (final amount in [1, 2]) {
        final key = '$guardUp-$amount';
        expect(
          iconColorOf(tester, key, bonusIcons[amount - 1]),
          AppColors.action,
        );
        expect(
          iconColorOf(tester, key, penaltyIcons[amount - 1]),
          AppColors.error,
        );
        expect(tooltipOf(tester, key), '+$amount Defence, -$amount to tests');
      }

      await tapAction(tester, 'action-perform-run');
      expect(colorOf(tester, 'action-perform-move'), AppColors.action);
      expect(colorOf(tester, prepare), AppColors.disabled);
      for (final icon in [bonusIcons.first, penaltyIcons.first]) {
        expect(iconColorOf(tester, '$guardUp-1', icon), AppColors.disabled);
      }
      for (final key in buttons) {
        expect(
          tooltipOf(tester, key),
          contains('Only before the major action'),
          reason: key,
        );
      }

      await tapAction(tester, buttons.first);
      expect(current().combat.effects, hasLength(1));
    });

    group('a minor action in effect is grey', () {
      const aim = 'action-perform-aim';
      const guardUp = 'action-perform-guard_up-guardUp';

      Future<Character Function()> pumpHero(
        WidgetTester tester, [
        Character? hero,
      ]) => pumpController(
        tester,
        hero ?? character(),
        rollDice: (roll) async => DiceRollResult(
          roll: roll,
          diceResults: List.filled(roll.diceCount, 1),
        ),
      );

      testWidgets('Aim until the attack', (tester) async {
        final current = await pumpHero(tester);
        await tapAction(tester, aim);
        expect(colorOf(tester, aim), AppColors.disabled);
        expect(
          tooltipOf(tester, aim),
          contains('Already in effect until the next action'),
        );

        // It waits for the attack of the next turn.
        await tapAction(tester, 'new-turn');
        expect(colorOf(tester, aim), AppColors.disabled);

        await tapAction(tester, 'action-attack-melee_attack');
        expect(current().combat.effects, isEmpty);
        expect(colorOf(tester, aim), AppColors.action);
      });

      for (final movesFirst in [false, true]) {
        testWidgets('Aim taken after an attack '
            '${movesFirst ? 'is lost by a move' : 'counts for the next one'}', (
          tester,
        ) async {
          const attack = 'action-attack-melee_attack';
          final rolls = <DiceRoll>[];
          await pumpController(
            tester,
            character(),
            rollDice: (roll) async {
              rolls.add(roll);
              return DiceRollResult(roll: roll, diceResults: [1, 2, 3]);
            },
          );

          await tapAction(tester, attack);
          await tapAction(tester, aim);
          expect(colorOf(tester, aim), AppColors.disabled);
          await tapAction(tester, 'new-turn');
          expect(colorOf(tester, aim), AppColors.disabled);

          if (movesFirst) {
            await tapAction(tester, 'action-perform-move');
            expect(colorOf(tester, aim), AppColors.action);
          }

          await tapAction(tester, attack);
          expect(
            rolls.last.totalModifier - rolls.first.totalModifier,
            movesFirst ? 0 : 1,
          );
          if (!movesFirst) expect(colorOf(tester, aim), AppColors.action);
        });
      }

      testWidgets('Aim until the end of the encounter', (tester) async {
        await pumpHero(tester);
        await tapAction(tester, aim);
        await tapAction(tester, 'end-encounter');
        expect(colorOf(tester, aim), AppColors.action);
      });

      testWidgets('Guard Up with either bonus until the end of the round', (
        tester,
      ) async {
        await pumpHero(tester);
        await tapAction(tester, '$guardUp-1');
        for (final amount in [1, 2]) {
          expect(
            iconColorOf(tester, '$guardUp-$amount', bonusIcons[amount - 1]),
            AppColors.disabled,
          );
        }

        await tapAction(tester, 'end-round');
        for (final amount in [1, 2]) {
          expect(
            iconColorOf(tester, '$guardUp-$amount', bonusIcons[amount - 1]),
            AppColors.action,
          );
        }
      });

      for (final id in ['stand_firm', 'press_the_attack', 'prepare']) {
        testWidgets('$id until the next turn', (tester) async {
          await pumpHero(tester);
          final key = 'action-perform-$id';

          await tapAction(tester, key);
          expect(colorOf(tester, key), AppColors.disabled);
          expect(
            tooltipOf(tester, key),
            contains('Already in effect until your next turn'),
          );

          await tapAction(tester, 'new-turn');
          expect(colorOf(tester, key), AppColors.action);
        });
      }

      testWidgets('Dual Weapon Style may switch to its other bonus', (
        tester,
      ) async {
        final weapons = [melee('Dagger'), melee('Dagger')];
        await pumpHero(
          tester,
          character(
            meleeWeapons: weapons,
            talents: talent('dual_weapon_style', TalentLevel.novice),
            equipment: CharacterEquipment(
              equippedMeleeWeaponId: weapons.first.id,
              equippedOffHandWeaponId: weapons.last.id,
            ),
          ),
        );
        const button = 'action-perform-dual_weapon_stance';
        const attack = '$button-dualWeaponAttack-1';
        const defence = '$button-dualWeaponDefence-1';

        await tapAction(tester, attack);
        expect(colorOf(tester, attack), AppColors.disabled);
        expect(colorOf(tester, defence), AppColors.action);

        await tapAction(tester, defence);
        await tapAction(tester, 'new-turn');
        expect(colorOf(tester, attack), AppColors.action);
        expect(colorOf(tester, defence), AppColors.disabled);
      });
    });

    testWidgets('casting a spell spends its Mana and the major action', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      final current = await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(characterClassId: 'mage'),
          spellIds: const ['lightning'],
          combat: CharacterCombat(maxMana: 10, currentMana: 10),
        ),
        rollDice: (roll) async {
          rolls.add(roll);
          return DiceRollResult(
            roll: roll,
            diceResults: List.filled(roll.diceCount, 1),
          );
        },
      );

      await tapAction(tester, 'actions-spells');
      await tapAction(tester, 'action-cast-lightning');

      expect(rolls.single.type, DiceRollType.spellcasting);
      expect(current().combat.currentMana, 4);
      expect(current().combat.majorActionsUsed, 1);
      expect(find.text('Not enough Mana'), findsOneWidget);
    });

    for (final (place, button, mana) in [
      ('the actions block', 'action-cast-lightning', 24),
      ('Mighty Lance', 'action-attack-mage_mighty_lance', 28),
    ]) {
      testWidgets('a tap while the dice are rolling spends no Mana: $place', (
        tester,
      ) async {
        final staff = melee('Staff');
        var isRolling = false;
        final current = await pumpController(
          tester,
          Character(
            level: 10,
            info: const CharacterInfo(characterClassId: 'mage'),
            spellIds: const ['lightning'],
            inventory: CharacterInventory(meleeWeapons: [staff]),
            equipment: CharacterEquipment(equippedMeleeWeaponId: staff.id),
            combat: CharacterCombat(maxMana: 30, currentMana: 30),
          ),
          // As the game screen does: one roll at a time.
          rollDice: (roll) async {
            if (isRolling) return null;

            isRolling = true;
            await Future<void>.delayed(const Duration(seconds: 1));
            isRolling = false;
            return DiceRollResult(roll: roll, diceResults: [1, 2, 3]);
          },
        );

        await tapAction(tester, 'actions-spells');
        final cast = find.byKey(ValueKey(button));
        await tester.ensureVisible(cast);
        await tester.tap(cast);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(cast);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(current().combat.currentMana, mana);
      });
    }

    testWidgets('a spell is cast and its damage rolled at the chosen step', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      final current = await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(characterClassId: 'mage'),
          spellIds: const ['mana_clash'],
          combat: CharacterCombat(maxMana: 15, currentMana: 15),
        ),
        rollDice: (roll) async {
          rolls.add(roll);
          return DiceRollResult(
            roll: roll,
            diceResults: List.filled(roll.diceCount, 1),
          );
        },
      );

      await tapAction(tester, 'actions-spells');
      await tapAction(tester, 'action-effect-roll-mana_clash');
      await tapAction(tester, 'action-strengthen-mana_clash');
      await tapAction(tester, 'action-strengthen-mana_clash');
      // 10 Mana and 2 a step: a third step is more than 15 pays for.
      await tapAction(tester, 'action-strengthen-mana_clash');
      await tapAction(tester, 'action-cast-mana_clash');
      await tapAction(tester, 'action-effect-roll-mana_clash');

      expect(current().combat.currentMana, 1);
      expect(rolls.last.totalModifier, rolls.first.totalModifier + 2);
    });

    testWidgets('Arcane Bolt adds the Dragon Die of its cast to the damage', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];
      final dice = [
        [6, 6, 4],
        [2, 3],
      ];
      await pumpController(
        tester,
        Character(
          level: 1,
          info: const CharacterInfo(characterClassId: 'mage'),
          spellIds: const ['arcane_bolt'],
          combat: CharacterCombat(maxMana: 15, currentMana: 15),
        ),
        rollDice: (roll) async {
          rolls.add(roll);
          return DiceRollResult(roll: roll, diceResults: dice.removeAt(0));
        },
      );

      await tapAction(tester, 'actions-spells');
      await tapAction(tester, 'action-cast-arcane_bolt');
      await tapAction(tester, 'action-effect-roll-arcane_bolt');

      expect(rolls.last.diceCount, 2);
      expect(rolls.last.extraModifier, 4);
      expect(rolls.last.extraModifierLabel, 'Dragon Die');
    });

    group('Expert Strike', () {
      Character warrior(int level) => Character(
        level: level,
        info: const CharacterInfo(characterClassId: 'warrior'),
        combat: CharacterCombat(currentHealth: 30),
      );

      testWidgets('is offered only with the power', (tester) async {
        await pumpController(tester, warrior(8));
        expect(find.byType(ExpertStrikePicker), findsNothing);
      });

      testWidgets('trades the attack for damage', (tester) async {
        final rolls = <DiceRoll>[];
        await pumpController(tester, warrior(9), onRoll: rolls.add);

        Future<void> rollAll() async {
          await tapAction(tester, 'action-attack-melee_attack');
          await tapAction(tester, 'action-damage-melee_attack');
        }

        await rollAll();

        final more = find.byKey(const ValueKey('expert-strike-damage'));
        // It stops at 3.
        for (var i = 0; i < 4; i++) {
          await tester.ensureVisible(more);
          await tester.tap(more);
          await tester.pumpAndSettle();
        }

        await rollAll();

        expect(
          [
            for (var i = 0; i < 2; i++)
              rolls[i + 2].totalModifier - rolls[i].totalModifier,
          ],
          [-3, 3],
        );
      });

      testWidgets('the damage takes the trade its attack was rolled with', (
        tester,
      ) async {
        final rolls = <DiceRoll>[];
        await pumpController(
          tester,
          warrior(9),
          rollDice: (roll) async {
            rolls.add(roll);
            return DiceRollResult(
              roll: roll,
              diceResults: [1, 2, 3].take(roll.diceCount).toList(),
            );
          },
        );
        Future<void> trade(String side) async {
          final button = find.byKey(ValueKey('expert-strike-$side'));
          await tester.ensureVisible(button);
          await tester.tap(button);
          await tester.pumpAndSettle();
        }

        await trade('damage');
        await tapAction(tester, 'action-attack-melee_attack');
        await trade('damage');
        await tapAction(tester, 'action-damage-melee_attack');
        await tapAction(tester, 'action-attack-melee_attack');
        await tapAction(tester, 'action-damage-melee_attack');

        expect(rolls[2].totalModifier, rolls[0].totalModifier - 1);
        expect(rolls[3].totalModifier, rolls[1].totalModifier + 1);
      });

      testWidgets('does not combine with Quick Strike', (tester) async {
        final rolls = <DiceRoll>[];
        await pumpController(tester, warrior(20), onRoll: rolls.add);

        await tapAction(tester, 'action-attack-warrior_quick_strike');
        final more = find.byKey(const ValueKey('expert-strike-damage'));
        await tester.ensureVisible(more);
        await tester.tap(more);
        await tester.pumpAndSettle();
        await tapAction(tester, 'action-attack-warrior_quick_strike');

        expect(rolls[1].totalModifier, rolls[0].totalModifier);
      });
    });

    group('effects', () {
      late List<DiceRoll> rolls;

      setUp(() => rolls = []);

      Future<DiceRollResult?> roll(DiceRoll roll) async {
        rolls.add(roll);
        return DiceRollResult(roll: roll, diceResults: const [1, 2, 3]);
      }

      int defence(WidgetTester tester) => tester
          .widget<CombatStatCard>(find.byKey(const ValueKey('combat_defence')))
          .value!;

      testWidgets('Defend raises Defence until the next turn', (tester) async {
        final current = await pumpController(
          tester,
          character(),
          rollDice: roll,
        );
        final base = defence(tester);

        await tapAction(tester, 'action-perform-defend');
        expect(defence(tester), base + 2);
        expect(find.byKey(const ValueKey('effect-defend')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('actions-used-major')),
          findsOneWidget,
        );

        await tapAction(tester, 'new-turn');
        expect(defence(tester), base);
        expect(current().combat.majorActionsUsed, 0);
      });

      testWidgets('Aim counts for one attack', (tester) async {
        await pumpController(tester, character(), rollDice: roll);
        await tapAction(tester, 'action-perform-aim');
        for (var i = 0; i < 2; i++) {
          await tapAction(tester, 'action-attack-melee_attack');
        }

        expect(rolls[0].totalModifier, rolls[1].totalModifier + 1);
      });

      testWidgets('an attack that did not roll keeps Aim', (tester) async {
        final current = await pumpController(
          tester,
          character(),
          rollDice: (_) async => null,
        );

        await tapAction(tester, 'action-perform-aim');
        await tapAction(tester, 'action-attack-melee_attack');

        expect(current().combat.effects, hasLength(1));
        expect(current().combat.majorActionsUsed, 0);
      });

      testWidgets('Guard Up lowers the tests of the attributes column', (
        tester,
      ) async {
        await pumpController(
          tester,
          character(),
          rollDice: roll,
          foldable: true,
        );
        final base = defence(tester);

        await tapAction(tester, 'action-perform-guard_up-guardUp-2');
        expect(defence(tester), base + 2);

        await tester.tap(
          find.descendant(
            of: find.byType(AttributesSection),
            matching: find.byTooltip('Collapse'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('compact-value-STRENGTH')));
        await tester.pumpAndSettle();
        expect(rolls.single.totalModifier, -2);

        await tapAction(tester, 'end-round');
        expect(defence(tester), base);
      });

      String actionText(WidgetTester tester, String id) => tester
          .widgetList<Text>(
            find.descendant(
              of: find.byKey(ValueKey('action-$id')),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data ?? text.textSpan!.toPlainText())
          .join('\n');

      // The colors of every [text] in an action that has one of its own.
      List<Color> colorsOf(WidgetTester tester, String id, String text) {
        final colors = <Color>[];
        for (final widget in tester.widgetList<Text>(
          find.descendant(
            of: find.byKey(ValueKey('action-$id')),
            matching: find.byType(Text),
          ),
        )) {
          widget.textSpan?.visitChildren((span) {
            final color = span.style?.color;
            if (span is TextSpan && span.text == text && color != null) {
              colors.add(color);
            }
            return true;
          });
        }
        return colors;
      }

      testWidgets('a two-handed attack reminds of moving the target', (
        tester,
      ) async {
        final weapon = CharacterEquipmentService.createMeleeWeapon(
          EquipmentCatalog.meleeWeapons.firstWhere(
            (weapon) => weapon.catalogId == 'greatsword',
          ),
        );
        await pumpController(
          tester,
          character(
            meleeWeapons: [weapon],
            equipment: CharacterEquipment(equippedMeleeWeaponId: weapon.id),
            talents: talent('two_handed_style', TalentLevel.novice),
          ),
          rollDice: roll,
        );

        expect(actionText(tester, 'melee_attack'), contains('· push 2 yd'));
        expect(
          actionText(tester, 'improvised_attack'),
          isNot(contains('push')),
        );
      });

      testWidgets('Aim shows on the attacks until it is used', (tester) async {
        await pumpController(tester, character(), rollDice: roll);
        expect(actionText(tester, 'melee_attack'), contains('· +0 ·'));

        await tapAction(tester, 'action-perform-aim');
        await tester.tap(find.text('Melee Attack'));
        await tester.pumpAndSettle();
        expect(actionText(tester, 'melee_attack'), contains('· +1 ·'));
        expect(
          actionText(tester, 'melee_attack'),
          contains('Attack: +1 (+1 Aim)'),
        );
        // In the summary, in the total of the opened action and at its source.
        expect(
          colorsOf(tester, 'melee_attack', '+1'),
          List.filled(3, AppColors.added),
        );

        await tapAction(tester, 'action-attack-melee_attack');
        expect(rolls.single.totalModifier, 1);
        expect(actionText(tester, 'melee_attack'), contains('· +0 ·'));
        expect(colorsOf(tester, 'melee_attack', '+0'), isEmpty);
      });

      testWidgets('Guard Up shows on Defence, attributes, attacks and tests', (
        tester,
      ) async {
        await pumpController(
          tester,
          character(),
          rollDice: roll,
          foldable: true,
        );
        await tapAction(tester, 'action-perform-guard_up-guardUp-2');

        expect(
          find.descendant(
            of: find.byKey(const ValueKey('combat_defence')),
            matching: find.text('+2'),
          ),
          findsOneWidget,
        );
        expect(colorsOf(tester, 'melee_attack', '-2'), [AppColors.removed]);
        expect(colorsOf(tester, 'heal', '-2'), [AppColors.removed]);
        expect(
          find.byKey(const ValueKey('attribute_roll_penalty')),
          findsWidgets,
        );
        expect(
          find.byTooltip('Guard Up: -2 to tests'),
          findsNWidgets(
            tester
                .widget<AttributesSection>(find.byType(AttributesSection))
                .attributes
                .length,
          ),
        );

        await tester.tap(
          find.descendant(
            of: find.byType(AttributesSection),
            matching: find.byTooltip('Collapse'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('compact-penalty-STRENGTH')),
            matching: find.text('-2'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('All-Out Attack lowers Defence once it is rolled', (
        tester,
      ) async {
        await pumpController(tester, character(), rollDice: roll);
        final base = defence(tester);

        await tapAction(tester, 'action-attack-all_out_attack');
        expect(defence(tester), base - 1);
      });

      testWidgets('the counter follows the actions of the turn', (
        tester,
      ) async {
        await pumpController(tester, character(), rollDice: roll);
        String counter() => tester
            .widget<Text>(find.byKey(const ValueKey('action-counter')))
            .textSpan!
            .toPlainText();

        expect(counter(), '1/1 major · 1/1 minor or 2/2 minor');
        await tapAction(tester, 'action-perform-aim');
        expect(counter(), '1/1 major · 0/1 minor or 1/2 minor');
        await tapAction(tester, 'action-perform-draw');
        expect(counter(), '0/2 minor');

        // Next to another minor action a Move takes the major one.
        await tapAction(tester, 'new-turn');
        await tapAction(tester, 'action-perform-aim');
        await tapAction(tester, 'action-perform-move');
        expect(counter(), '0/1 major · 0/1 minor · 20/20 yd');

        await tapAction(tester, 'new-turn');
        await tapAction(tester, 'action-perform-run');
        expect(counter(), '0/1 major · 1/1 minor · 20/20 yd');
      });

      testWidgets('Heal tells what the ally regains until the next turn', (
        tester,
      ) async {
        final healing = find.byKey(const ValueKey('action-healing'));
        var dice = [1, 2, 3];
        await pumpController(
          tester,
          character(talents: talent('surgery', TalentLevel.expert)),
          rollDice: (roll) async =>
              DiceRollResult(roll: roll, diceResults: dice),
        );

        await tapAction(tester, 'action-test-heal');
        expect(healing, findsNothing);

        dice = [6, 6, 4];
        await tapAction(tester, 'action-test-heal');
        expect(
          find.textContaining('The ally regains 8 Health'),
          findsOneWidget,
        );

        await tapAction(tester, 'new-turn');
        expect(healing, findsNothing);
      });

      testWidgets('Stand Firm offers its tests with the penalties in effect', (
        tester,
      ) async {
        await pumpController(tester, character(), rollDice: roll);

        await tapAction(tester, 'action-perform-guard_up-guardUp-2');
        await tapAction(tester, 'action-perform-stand_firm');
        expect(find.text('Might -2'), findsOneWidget);

        final acrobatics = find
            .byKey(const ValueKey('stand-firm-dexterity_acrobatics'))
            .first;
        await tester.ensureVisible(acrobatics);
        await tester.tap(acrobatics);
        await tester.pumpAndSettle();

        final subject = rolls.single.subject! as FocusRollSubject;
        expect(subject.focusId, 'dexterity_acrobatics');
        expect(rolls.single.totalModifier, -2);
        expect(find.text('Might -2'), findsOneWidget);
      });

      testWidgets('Prepare ends the turn and waits for its action', (
        tester,
      ) async {
        final current = await pumpController(
          tester,
          character(),
          rollDice: roll,
        );

        await tapAction(tester, 'action-perform-prepare');
        for (final cost in ['major', 'minor']) {
          expect(find.byKey(ValueKey('actions-used-$cost')), findsOneWidget);
        }

        await tapAction(tester, 'action-attack-melee_attack');
        expect(current().combat.effects, isEmpty);
      });

      testWidgets('Guard Up is marked as late after a major action but works', (
        tester,
      ) async {
        final late = find.byKey(const ValueKey('action-late-guard_up'));
        await pumpController(tester, character(), rollDice: roll);
        final base = defence(tester);
        expect(late, findsNothing);

        await tapAction(tester, 'action-attack-melee_attack');
        expect(late, findsOneWidget);

        await tapAction(tester, 'action-perform-guard_up-guardUp-1');
        expect(defence(tester), base + 1);
      });

      testWidgets('the cross ends an effect', (tester) async {
        final current = await pumpController(
          tester,
          character(),
          rollDice: roll,
        );

        await tapAction(tester, 'action-perform-defend');
        final cross = find.descendant(
          of: find.byKey(const ValueKey('effect-defend')),
          matching: find.byTooltip('Remove the effect'),
        );
        await tester.ensureVisible(cross);
        await tester.tap(cross);
        await tester.pumpAndSettle();

        expect(current().combat.effects, isEmpty);
      });
    });

    group('spells in effect', () {
      int stat(WidgetTester tester, String key) =>
          tester.widget<CombatStatCard>(find.byKey(ValueKey(key))).value!;

      Future<Character Function()> pumpMage(
        WidgetTester tester,
        String spellId, {
        int die = 6,
      }) async {
        final current = await pumpController(
          tester,
          Character(
            level: 1,
            info: const CharacterInfo(characterClassId: 'mage'),
            spellIds: [spellId],
            combat: CharacterCombat(maxMana: 30, currentMana: 30),
          ),
          rollDice: (roll) async =>
              DiceRollResult(roll: roll, diceResults: [die, die, die]),
        );
        await tapAction(tester, 'actions-spells');

        return current;
      }

      testWidgets('a spell cast asks for its upkeep', (tester) async {
        final current = await pumpMage(tester, 'haste');
        final speed = stat(tester, 'combat_speed');

        await tapAction(tester, 'action-cast-haste');
        expect(stat(tester, 'combat_speed'), speed + 10);
        expect(find.byKey(const ValueKey('extend-spell-haste')), findsNothing);

        await tapAction(tester, 'new-turn');
        expect(stat(tester, 'combat_speed'), speed);

        await tapAction(tester, 'extend-spell-haste');
        expect(stat(tester, 'combat_speed'), speed + 10);
        expect(current().combat.currentMana, 10);

        await tapAction(tester, 'end-spell-haste');
        expect(stat(tester, 'combat_speed'), speed);
      });

      testWidgets('a spell on someone else leaves the caster as they were', (
        tester,
      ) async {
        await pumpMage(tester, 'heroic_defense');
        final defence = stat(tester, 'combat_defence');

        await tapAction(tester, 'action-cast-heroic_defense');
        expect(stat(tester, 'combat_defence'), defence + 5);
        expect(stat(tester, 'combat_armor_rating'), 2);

        await tapAction(tester, 'spell-target-heroic_defense');
        expect(stat(tester, 'combat_defence'), defence);
        expect(stat(tester, 'combat_armor_rating'), 0);
      });

      testWidgets('Spell Might makes the next spell cost more', (tester) async {
        final current = await pumpMage(tester, 'spell_might');

        await tapAction(tester, 'action-cast-spell_might');
        await tapAction(tester, 'action-cast-spell_might');

        expect(current().combat.currentMana, 30 - 11 - 13);
      });

      // The numbers of a spell that effects changed, by their color.
      Map<String, Color> changed(WidgetTester tester, Finder within) {
        final result = <String, Color>{};
        for (final widget in tester.widgetList<Text>(
          find.descendant(
            of: within,
            matching: find.byType(Text),
            matchRoot: true,
          ),
        )) {
          widget.textSpan?.visitChildren((span) {
            final color = span.style?.color;
            if (span is TextSpan &&
                span.text != null &&
                (color == AppColors.added || color == AppColors.removed)) {
              result[span.text!] = color!;
            }
            return true;
          });
        }
        return result;
      }

      String plain(WidgetTester tester, String key) => tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(ValueKey(key)),
              matching: find.byType(Text),
            ),
          )
          .textSpan!
          .toPlainText();

      Character mageWith({
        List<CombatEffect> effects = const [],
        List<ActiveSpell> spells = const [],
      }) => Character(
        level: 1,
        info: const CharacterInfo(characterClassId: 'mage'),
        attributes: const [CharacterAttribute(name: 'MAGIC', baseValue: 3)]
            .followedBy(
              Character(level: 1).attributes.where((a) => a.name != 'MAGIC'),
            )
            .toList(),
        spellIds: const ['lightning'],
        combat: CharacterCombat(
          maxMana: 30,
          currentMana: 30,
          effects: effects,
          spells: spells,
        ),
      );

      testWidgets('Guard Up shows on the casting, not on the spellpower', (
        tester,
      ) async {
        final rolls = <DiceRoll>[];
        await pumpController(
          tester,
          mageWith(
            effects: const [CombatEffect(CombatEffectKind.guardUp, amount: 2)],
          ),
          onRoll: rolls.add,
        );
        await tapAction(tester, 'actions-spells');
        final spell = find.byKey(const ValueKey('action-spell.lightning'));
        expect(changed(tester, spell), {'+1': AppColors.removed});

        await tester.tap(
          find.descendant(of: spell, matching: find.text('Lightning')),
        );
        await tester.pumpAndSettle();
        const line = 'Casting: +1 (+3 Magic, -2 Guard Up)';
        expect(plain(tester, 'action-spell-numbers-lightning'), contains(line));

        await tapAction(tester, 'action-cast-lightning');
        expect(rolls.single.totalModifier, 1);

        await tapAction(tester, 'actions-open-grimoire');
        expect(plain(tester, 'grimoire-numbers'), contains(line));
      });

      testWidgets('spells in effect show on damage, cost and spellpower', (
        tester,
      ) async {
        final rolls = <DiceRoll>[];
        await pumpController(
          tester,
          mageWith(
            spells: const [
              ActiveSpell(spellId: 'spell_might'),
              ActiveSpell(spellId: 'elemental_mastery'),
            ],
          ),
          onRoll: rolls.add,
        );
        await tapAction(tester, 'actions-spells');
        final lightning = findSpellById('lightning')!;
        final cost = lightning.manaCostAt(0) + 2;
        final spell = find.byKey(const ValueKey('action-spell.lightning'));
        final numbers = changed(tester, spell);
        expect(numbers['$cost'], AppColors.removed);
        expect(numbers['15'], AppColors.added);

        await tapAction(tester, 'action-effect-roll-lightning');
        final damage = formatDamage(
          rolls.single.diceCount,
          rolls.single.totalModifier,
        );
        expect(numbers, {
          '$cost': AppColors.removed,
          damage: AppColors.added,
          '15': AppColors.added,
        });

        await tapAction(tester, 'actions-open-grimoire');
        final details = plain(tester, 'grimoire-numbers');
        expect(details, contains('Damage: $damage'));
        expect(details, contains('+2 Elemental Mastery)'));
        expect(details, contains('Mana: $cost (+${cost - 2} Base value, +2 '));
        expect(
          details,
          contains('Spellpower: 15 (+10 Base value, +3 Magic, +2 '),
        );
        expect(changed(tester, find.byKey(const ValueKey('grimoire-resist'))), {
          '15': AppColors.added,
        });
      });

      testWidgets('Creation Magic lowers the cost of its spells and protects', (
        tester,
      ) async {
        final mage = Character(
          level: 1,
          info: const CharacterInfo(characterClassId: 'mage'),
          spellIds: const ['heroic_offense'],
          talents: talent('creation_magic', TalentLevel.master),
          combat: CharacterCombat(maxMana: 30, currentMana: 30),
        );
        final current = await pumpController(
          tester,
          mage,
          rollDice: (roll) async =>
              DiceRollResult(roll: roll, diceResults: const [6, 6, 6]),
        );
        expect(stat(tester, 'combat_defence'), 11);

        await tapAction(tester, 'actions-spells');
        final base = findSpellById('heroic_offense')!.manaCost;
        expect(
          changed(
            tester,
            find.byKey(const ValueKey('action-spell.heroic_offense')),
          ),
          isEmpty,
        );

        await tapAction(tester, 'action-cast-heroic_offense');
        expect(current().combat.currentMana, 30 - base + 1);

        await tapAction(tester, 'actions-open-grimoire');
        expect(
          plain(tester, 'grimoire-numbers'),
          contains('Mana: ${base - 1} (+$base Base value, -1 Creation Magic)'),
        );
      });

      testWidgets('a failed cast leaves nothing', (tester) async {
        final current = await pumpMage(tester, 'haste', die: 1);

        await tapAction(tester, 'action-cast-haste');
        expect(current().combat.spells, isEmpty);
      });
    });
  });
}
