import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/services/equipment_slot_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/widgets/character/inventory_board/equipment_slot_tile.dart';
import 'package:da_roller/widgets/character/inventory_board/inventory_board.dart';
import 'package:flutter/gestures.dart';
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
    Locale? locale,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var latest = initial;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: platform),
        locale: locale,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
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

  // Picks up [from] and holds it over [to]: with a finger after [hold], or with a mouse.
  Future<TestGesture> drag(
    WidgetTester tester,
    Finder from,
    Finder to, {
    Duration hold = Duration.zero,
  }) async {
    final isTouch = hold > Duration.zero;
    final gesture = await tester.startGesture(
      tester.getCenter(from),
      kind: isTouch ? PointerDeviceKind.touch : PointerDeviceKind.mouse,
    );
    if (isTouch) await tester.pump(hold);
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

  testWidgets('a slot shows the main numbers of its item', (tester) async {
    final shield = EquipmentCatalog.shields.last;
    final armor = EquipmentCatalog.armors.first;
    final bare = hero.copyWith(
      attributes: [
        for (final attribute in hero.attributes)
          attribute.name == 'STRENGTH'
              ? attribute.copyWith(baseValue: 3)
              : attribute,
      ],
      inventory: hero.inventory.copyWith(shields: [shield], armors: [armor]),
    );

    await pump(
      tester,
      [
        (EquipmentSlot.mainHand, sword),
        (EquipmentSlot.offHand, shield),
        (EquipmentSlot.armor, armor),
      ].fold(
        bare,
        (hero, item) => EquipmentSlotService.equip(hero, item.$1, item.$2),
      ),
    );

    expect(tile(tester, EquipmentSlot.mainHand).stats, ['+3', '2d6 + 3']);
    // Without the talent a shield gives no more than +1.
    expect(tile(tester, EquipmentSlot.offHand).stats, ['Defence +1']);
    expect(tile(tester, EquipmentSlot.armor).stats, [
      'AR ${armor.armorRating}',
      'Penalty ${armor.penalty}',
    ]);
    expect(tile(tester, EquipmentSlot.bow).stats, isEmpty);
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

  group('a dragged item is compared with the one in the slot:', () {
    final light = EquipmentCatalog.armors.first;
    final heavy = EquipmentCatalog.armors.last;
    final shield = EquipmentCatalog.shields.first;
    final rich = hero.copyWith(
      inventory: hero.inventory.copyWith(
        armors: [light, heavy],
        shields: [shield],
      ),
    );

    // The numbers shown on [to] while the item named [name] is over it.
    Future<List<int>> changes(
      WidgetTester tester,
      Character character,
      String name,
      EquipmentSlot to,
    ) async {
      await pump(tester, character);
      final gesture = await drag(tester, inTable(name), slot(to));
      final stats = tile(tester, to).newStats;
      await drop(tester, gesture);
      expect(tile(tester, to).newStats, isEmpty);

      return [for (final stat in stats) stat.change.sign];
    }

    testWidgets('a weaker weapon has lower damage', (tester) async {
      final result = await changes(
        tester,
        armed,
        'Dagger',
        EquipmentSlot.mainHand,
      );

      expect(result, [0, -1]);
    });

    testWidgets('heavier armour protects better and hinders more', (
      tester,
    ) async {
      final result = await changes(
        tester,
        EquipmentSlotService.equip(rich, EquipmentSlot.armor, light),
        heavy.name,
        EquipmentSlot.armor,
      );

      expect(result, [1, -1]);
    });

    testWidgets('an item in an empty slot is a gain', (tester) async {
      final result = await changes(
        tester,
        rich,
        shield.name,
        EquipmentSlot.offHand,
      );

      expect(result, [1]);
    });

    testWidgets('a shield in place of a two-handed weapon leaves the main hand '
        'with the Fist', (tester) async {
      final greatsword = melee('Greatsword');
      await pump(
        tester,
        EquipmentSlotService.equip(
          rich.copyWith(
            inventory: rich.inventory.copyWith(meleeWeapons: [greatsword]),
          ),
          EquipmentSlot.mainHand,
          greatsword,
        ),
      );
      expect(tile(tester, EquipmentSlot.mainHand).newItemName, isNull);

      await drag(tester, inTable(shield.name), slot(EquipmentSlot.offHand));

      final mainHand = tile(tester, EquipmentSlot.mainHand);
      expect(mainHand.newItemName, 'Fist');
      expect(mainHand.newStats.last.text, startsWith('1d3'));
      expect(mainHand.newStats.last.change, isNegative);
    });

    group('what the off hand loses is crossed out:', () {
      final greatsword = melee('Greatsword');
      final javelin = ranged('Javelin');
      final fighter = rich.copyWith(
        talents: [
          for (final level in TalentLevel.values)
            CharacterTalent(
              talentId: 'dual_weapon_style',
              level: level,
              source: const CharacterTalentSource(
                type: CharacterTalentSourceType.other,
                id: 'test',
              ),
            ),
        ],
        attributes: [
          for (final attribute in rich.attributes)
            attribute.copyWith(baseValue: 4),
        ],
        inventory: rich.inventory.copyWith(
          meleeWeapons: [sword, dagger, greatsword],
          rangedWeapons: [javelin],
        ),
      );
      final withSword = EquipmentSlotService.equip(
        fighter,
        EquipmentSlot.mainHand,
        sword,
      );
      final withShield = EquipmentSlotService.equip(
        withSword,
        EquipmentSlot.offHand,
        shield,
      );
      final withDagger = EquipmentSlotService.equip(
        withSword,
        EquipmentSlot.offHand,
        dagger,
      );

      Future<EquipmentSlotTile> offHandWhile(
        WidgetTester tester,
        Character character,
        String name,
      ) async {
        await pump(tester, character);
        await drag(tester, inTable(name), slot(EquipmentSlot.offHand));

        return tile(tester, EquipmentSlot.offHand);
      }

      testWidgets('the shield for a second weapon', (tester) async {
        final offHand = await offHandWhile(tester, withShield, 'Dagger');

        expect(offHand.stats, ['Defence +1']);
        expect(offHand.losesStats, isTrue);
        expect(offHand.newStats.last.change, isPositive);
      });

      testWidgets('the second weapon for a shield', (tester) async {
        final offHand = await offHandWhile(tester, withDagger, shield.name);

        expect(offHand.losesStats, isTrue);
        expect(offHand.newStats.single.text, 'Defence +1');
        expect(offHand.newStats.single.change, isPositive);
      });

      for (final (name, character) in [
        ('the shield', withShield),
        ('the second weapon', withDagger),
      ]) {
        testWidgets('$name for a two-handed weapon, compared with the main '
            'hand', (tester) async {
          final offHand = await offHandWhile(tester, character, 'Greatsword');

          expect(offHand.losesStats, isTrue);
          expect(
            offHand.newStats,
            tile(tester, EquipmentSlot.mainHand).newStats,
          );
          expect(offHand.newStats.last.change, isPositive);
        });
      }

      testWidgets('the second weapon for a thrown one', (tester) async {
        final offHand = await offHandWhile(tester, withDagger, 'Javelin');

        expect(offHand.losesStats, isTrue);
        expect(offHand.newStats, isEmpty);
      });

      testWidgets('a two-handed weapon for a thrown one', (tester) async {
        final offHand = await offHandWhile(
          tester,
          EquipmentSlotService.equip(
            fighter,
            EquipmentSlot.mainHand,
            greatsword,
          ),
          'Javelin',
        );

        expect(offHand.losesStats, isTrue);
      });

      testWidgets('nothing for a two-handed weapon already in both hands', (
        tester,
      ) async {
        await pump(
          tester,
          EquipmentSlotService.equip(
            fighter,
            EquipmentSlot.mainHand,
            greatsword,
          ),
        );
        await drag(
          tester,
          slot(EquipmentSlot.mainHand),
          slot(EquipmentSlot.offHand),
        );

        final offHand = tile(tester, EquipmentSlot.offHand);
        expect(offHand.drop, SlotDrop.none);
        expect(offHand.newStats, isEmpty);
      });

      testWidgets('a shield stays with a thrown weapon', (tester) async {
        final offHand = await offHandWhile(tester, withShield, 'Javelin');

        expect(offHand.losesStats, isFalse);
      });

      testWidgets('a better shield is a change, not a loss', (tester) async {
        final better = EquipmentCatalog.shields.last;
        final offHand = await offHandWhile(
          tester,
          withShield.copyWith(
            inventory: withShield.inventory.copyWith(shields: [shield, better]),
          ),
          better.name,
        );

        expect(offHand.losesStats, isFalse);
        expect(offHand.newStats, hasLength(1));
      });
    });

    testWidgets('a shield next to a one-handed weapon leaves it in the hand', (
      tester,
    ) async {
      await pump(
        tester,
        EquipmentSlotService.equip(rich, EquipmentSlot.mainHand, sword),
      );
      await drag(tester, inTable(shield.name), slot(EquipmentSlot.offHand));

      expect(tile(tester, EquipmentSlot.mainHand).newItemName, isNull);
      expect(tile(tester, EquipmentSlot.mainHand).newStats, isEmpty);
    });

    testWidgets('better numbers are green and worse ones red', (tester) async {
      await pump(
        tester,
        EquipmentSlotService.equip(rich, EquipmentSlot.armor, light),
      );
      await drag(tester, inTable(heavy.name), slot(EquipmentSlot.armor));

      final colors = <String, Color?>{};
      for (final text in tester.widgetList<RichText>(
        find.descendant(
          of: slot(EquipmentSlot.armor),
          matching: find.byType(RichText),
        ),
      )) {
        text.text.visitChildren((span) {
          if (span is TextSpan && span.text != null) {
            colors[span.text!] = span.style?.color;
          }
          return true;
        });
      }

      expect(colors['AR ${heavy.armorRating}'], AppColors.action);
      expect(colors['Penalty ${heavy.penalty}'], AppColors.error);
    });
  });

  testWidgets('the buttons of the ammunition slot change its quantity', (
    tester,
  ) async {
    final bolts = AmmunitionStack(
      ammunition: Ammunition(name: 'Bolts', type: crossbow.ammunitionType),
      quantity: 1,
    );
    final current = await pump(
      tester,
      EquipmentSlotService.equip(
        hero.copyWith(
          inventory: hero.inventory.copyWith(
            ammunitionStorage: AmmunitionStorage(stacks: [bolts]),
          ),
        ),
        EquipmentSlot.ammunition,
        bolts,
      ),
    );
    int quantity() =>
        current().inventory.ammunitionStorage.stacks.single.quantity;
    final less = find.byKey(const ValueKey('ammunition-less'));
    final more = find.byKey(const ValueKey('ammunition-more'));

    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(quantity(), 2);

    for (var taps = 0; taps < 3; taps++) {
      await tester.tap(less);
      await tester.pumpAndSettle();
    }
    expect(quantity(), 0);
    expect(current().equipment.equippedAmmunitionId, bolts.id);
  });

  testWidgets('a finger drags both ways on a computer too', (tester) async {
    final current = await pump(tester, armed, platform: TargetPlatform.windows);
    const hold = Duration(milliseconds: 600);
    final mainHand = slot(EquipmentSlot.mainHand);

    await drop(
      tester,
      await drag(tester, inTable('Dagger'), mainHand, hold: hold),
    );
    expect(current().equipment.equippedMeleeWeaponId, dagger.id);
    await drop(tester, await drag(tester, mainHand, table, hold: hold));
    expect(current().equipment.equippedMeleeWeaponId, isNull);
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

  testWidgets('on a touch screen a long press takes an item off the hero', (
    tester,
  ) async {
    final current = await pump(tester, armed, platform: TargetPlatform.android);

    await drop(
      tester,
      await drag(
        tester,
        slot(EquipmentSlot.mainHand),
        table,
        hold: const Duration(milliseconds: 600),
      ),
    );

    expect(current().equipment.equippedMeleeWeaponId, isNull);
  });

  testWidgets('a two-handed weapon is an improvised one while mounted', (
    tester,
  ) async {
    final greatsword = melee('Greatsword');
    final rider = EquipmentSlotService.equip(
      hero.copyWith(
        combat: CharacterCombat(isMounted: true),
        inventory: hero.inventory.copyWith(meleeWeapons: [greatsword]),
      ),
      EquipmentSlot.mainHand,
      greatsword,
    );

    await pump(tester, rider);

    final hand = tile(tester, EquipmentSlot.mainHand);
    expect(hand.itemName, 'Greatsword');
    expect(hand.stats.last, '1d6 - 1');
    expect(hand.warning, 'Not while mounted');
  });

  testWidgets('an empty main hand shows the Fist, or the Gauntlet in plate', (
    tester,
  ) async {
    final plate = EquipmentCatalog.armors.firstWhere((armor) => armor.isPlate);
    final bare = hero.copyWith(
      inventory: hero.inventory.copyWith(armors: [plate]),
    );

    await pump(tester, bare);
    final hand = tile(tester, EquipmentSlot.mainHand);
    expect(hand.itemName, 'Fist');
    expect(hand.stats.last, '1d3');
    expect(hand.onUnequip, isNull);

    await drop(
      tester,
      await drag(tester, inTable(plate.name), slot(EquipmentSlot.armor)),
    );
    expect(tile(tester, EquipmentSlot.mainHand).itemName, 'Gauntlet');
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

  testWidgets('the pencil edits the item of a slot, put away or not', (
    tester,
  ) async {
    final current = await pump(
      tester,
      EquipmentSlotService.equip(armed, EquipmentSlot.bow, crossbow),
    );
    expect(tile(tester, EquipmentSlot.armor).onEdit, isNull);

    for (final (of, name) in [
      (EquipmentSlot.mainHand, 'Old Sword'),
      (EquipmentSlot.bow, 'Old Crossbow'),
    ]) {
      await tester.tap(
        find.descendant(of: slot(of), matching: find.byTooltip('Edit')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).hitTestable().first, name);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(tile(tester, of).itemName, name);
    }
    expect(current().isBowInHands, isFalse);
  });

  testWidgets('the table tells the numbers of items not equipped', (
    tester,
  ) async {
    await pump(tester, armed);

    expect(inTable('+0 · 1d6 + 1'), findsOne);
    expect(
      find.descendant(
        of: table,
        matching: find.textContaining(
          '${crossbow.shortRange}/${crossbow.longRange} yd',
        ),
      ),
      findsOne,
    );
  });

  group('the button of the off hand', () {
    final takeDagger = find.descendant(
      of: table,
      matching: find.byKey(ValueKey('take-in-off-hand-${dagger.id}')),
    );
    final duelist = hero.copyWith(
      talents: const [
        CharacterTalent(
          talentId: 'dual_weapon_style',
          level: TalentLevel.novice,
          source: CharacterTalentSource(
            type: CharacterTalentSourceType.other,
            id: 'test',
          ),
        ),
      ],
      attributes: [
        for (final attribute in hero.attributes)
          attribute.copyWith(baseValue: 4),
      ],
    );

    testWidgets('takes a second weapon', (tester) async {
      final current = await pump(
        tester,
        EquipmentSlotService.equip(duelist, EquipmentSlot.mainHand, sword),
      );
      await tester.tap(takeDagger);
      await tester.pumpAndSettle();

      expect(current().equipment.equippedOffHandWeaponId, dagger.id);
      expect(tile(tester, EquipmentSlot.offHand).itemName, 'Dagger');
    });

    testWidgets('tells why it cannot', (tester) async {
      final current = await pump(tester, duelist);
      await tester.tap(takeDagger);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Take a melee weapon in the main hand first'), findsOne);
      expect(current().equipment.equippedOffHandWeaponId, isNull);
    });

    testWidgets('is only for Dual Weapon Style', (tester) async {
      await pump(tester, armed);

      expect(takeDagger, findsNothing);
    });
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

  group('switching the sets leaves the height of the sheet as it is for', () {
    List<CharacterTalent> talent(String id) => [
      for (final level in TalentLevel.values)
        CharacterTalent(
          talentId: id,
          level: level,
          source: const CharacterTalentSource(
            type: CharacterTalentSourceType.other,
            id: 'test',
          ),
        ),
    ];

    Character armedHero(
      String classId, {
      required Object mainHand,
      Object? offHand,
      List<CharacterTalent> talents = const [],
    }) {
      final hero = Character(
        level: 20,
        info: CharacterInfo(characterClassId: classId),
        talents: talents,
        inventory: CharacterInventory(
          meleeWeapons: [
            if (mainHand is MeleeWeapon) mainHand,
            if (offHand is MeleeWeapon) offHand,
          ],
          rangedWeapons: [if (mainHand is RangedWeapon) mainHand, crossbow],
          shields: [if (offHand is Shield) offHand],
        ),
      );

      return [
        (EquipmentSlot.mainHand, mainHand),
        if (offHand != null) (EquipmentSlot.offHand, offHand),
        (EquipmentSlot.bow, crossbow),
      ].fold(
        hero,
        (hero, item) => EquipmentSlotService.equip(hero, item.$1, item.$2),
      );
    }

    final shield = EquipmentCatalog.shields.first;
    final heroes = {
      'a warrior with a shield': armedHero(
        'warrior',
        mainHand: sword,
        offHand: shield,
      ),
      'a warrior with two weapons': armedHero(
        'warrior',
        mainHand: sword,
        offHand: dagger,
        talents: talent('dual_weapon_style'),
      ),
      'a warrior with one weapon': armedHero(
        'warrior',
        mainHand: sword,
        talents: talent('single_weapon_style'),
      ),
      'a rogue': armedHero('rogue', mainHand: dagger),
      'a thrower': armedHero('rogue', mainHand: ranged('Javelin')),
      'a mage': armedHero('mage', mainHand: melee('Staff')),
    };

    for (final MapEntry(key: name, value: hero) in heroes.entries) {
      for (final width in [1600.0, 1100.0]) {
        testWidgets('$name, $width wide', (tester) async {
          final current = await pump(tester, hero, width: width, height: 900);
          Map<String, double> heights() => {
            for (final key in [
              'section_combat',
              'section_actions',
              'section_inventory_board',
              for (final cost in ActionCost.values) 'actions-${cost.name}',
            ])
              key: tester.getSize(find.byKey(ValueKey(key))).height,
          };
          final wasInHands = current().isBowInHands;
          final before = heights();
          final top = tester.getTopLeft(find.byType(InventoryBoard)).dy;

          await tester.tap(find.byKey(const ValueKey('switch-weapon-set')));
          await tester.pumpAndSettle();

          expect(current().isBowInHands, isNot(wasInHands));
          expect(heights(), before);
          expect(tester.getTopLeft(find.byType(InventoryBoard)).dy, top);
        });
      }
    }
  });

  // The Fist turns into an improvised weapon, which has a longer name.
  for (final (classId, health) in [
    ('warrior', 30),
    ('rogue', 30),
    ('rogue', 0),
  ]) {
    for (final width in [1600.0, 1200.0, 900.0, 700.0]) {
      testWidgets('switching the sets of a $classId with empty hands keeps the '
          'height too, Health $health, $width wide', (tester) async {
        await pump(
          tester,
          EquipmentSlotService.equip(
            hero.copyWith(
              level: 20,
              info: CharacterInfo(characterClassId: classId),
              combat: CharacterCombat(currentHealth: health),
            ),
            EquipmentSlot.bow,
            crossbow,
          ),
          width: width,
          locale: const Locale('uk'),
        );
        final actions = find.byKey(const ValueKey('section_actions'));
        final before = tester.getSize(actions).height;

        await tester.ensureVisible(
          find.byKey(const ValueKey('switch-weapon-set')),
        );
        await tester.tap(find.byKey(const ValueKey('switch-weapon-set')));
        await tester.pumpAndSettle();

        expect(tester.getSize(actions).height, before);
      });
    }
  }

  testWidgets('a row has room for the numbers in large system text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // An overflow fails the test.
    await pump(tester, hero);

    expect(inTable('Longsword'), findsOne);
  });

  testWidgets('the table tells what weapon is of no use while mounted', (
    tester,
  ) async {
    await pump(
      tester,
      hero.copyWith(
        inventory: hero.inventory.copyWith(
          meleeWeapons: [dagger, melee('Greatsword')],
        ),
        combat: CharacterCombat(isMounted: true),
      ),
    );

    expect(inTable('Not while mounted'), findsOne);
  });

  testWidgets('the description of an attack stays open when its weapon is '
      'drawn', (tester) async {
    await pump(
      tester,
      EquipmentSlotService.equip(armed, EquipmentSlot.bow, crossbow),
    );
    final description = find.textContaining('You shoot or throw a weapon');

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('action-put_away_ranged_attack')),
        matching: find.text('Ranged Attack'),
      ),
    );
    await tester.pumpAndSettle();
    expect(description, findsOne);

    await tester.tap(find.byKey(const ValueKey('switch-weapon-set')));
    await tester.pumpAndSettle();
    expect(description, findsOne);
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
