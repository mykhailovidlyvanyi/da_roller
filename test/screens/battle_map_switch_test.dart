//test/screens/battle_map_switch_test.dart

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/battle_map_view.dart';
import 'package:da_roller/widgets/battle_map/character_status_card.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';
import 'package:da_roller/widgets/battle_map/status_bar.dart';
import 'package:da_roller/widgets/character/attributes/compact_attributes_panel.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';
import 'package:da_roller/widgets/dice/dice_block.dart';
import 'package:da_roller/widgets/dice/history/roll_history_panel.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_table.dart';

import '../helpers/talents.dart';
import '../repositories/fake_game_table_repository.dart';

void main() {
  late BattleMapController map;
  late RollHistoryController history;

  setUp(() {
    map = BattleMapController();
    history = RollHistoryController();
  });
  tearDown(() {
    map.dispose();
    history.dispose();
  });

  void useDesktop(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // The liquid of the status card never comes to rest.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Future<void> pumpHero(WidgetTester tester, {Character? character}) async {
    useDesktop(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character:
              character ?? Character(info: const CharacterInfo(name: 'Aria')),
          onBackToCharacters: () {},
          rollHistory: history,
          battleMap: map,
          diceRoller: (roll) async => [3, 3, 5].take(roll.diceCount).toList(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openMap(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Battle map'));
    await tester.pumpAndSettle();
  }

  testWidgets('the dice panel under the map rolls for the hero', (
    tester,
  ) async {
    await pumpHero(tester);
    await openMap(tester);

    // The map ends where the panel starts.
    expect(
      tester.getRect(find.byType(BattleMapBoard)).bottom,
      tester.getRect(find.byType(DicePanel)).top,
    );

    await tester.tap(find.byTooltip('Roll all'));
    await tester.pumpAndSettle();
    expect(history.records.single.characterName, 'Aria');

    await tester.tap(find.byTooltip('Roll history'));
    await tester.pumpAndSettle();
    final record = find.descendant(
      of: find.byType(RollHistoryPanel),
      matching: find.textContaining('Aria', findRichText: true),
    );
    expect(record.hitTestable(), findsOneWidget);
  });

  testWidgets('the stunts of an attack rolled on the sheet open over the map', (
    tester,
  ) async {
    await pumpHero(tester);
    final attack = find.byTooltip('Roll attack').first;
    await tester.ensureVisible(attack);
    await tester.tap(attack);
    await tester.pumpAndSettle();
    await openMap(tester);

    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('stunt_skirmish')).hitTestable(),
      findsOneWidget,
    );
    // In the middle: the map has no attributes column to stay clear of.
    expect(
      tester.getCenter(find.byType(StuntsTable)).dx,
      moreOrLessEquals(640, epsilon: 1),
    );
  });

  testWidgets('the initiative roll is at the top of the map, and the turn buttons above the '
      'dice panel', (tester) async {
    Finder key(String value) => find.byKey(ValueKey(value));
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await pumpHero(tester);
    await openMap(tester);

    // In the middle of the top bar.
    final button = tester.getRect(key('roll-initiative'));
    expect(button.center.dx, moreOrLessEquals(640, epsilon: 1));
    expect(
      button.bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(BattleMapView)).top),
    );

    await tap(key('roll-initiative'));
    expect(history.records.single.subject, isA<InitiativeRollSubject>());
    expect(key('roll-initiative'), findsNothing);
    // Beside the handle of the roll history, which is at the edge.
    final panel = tester.getRect(find.byType(DicePanel));
    final handle = tester.getRect(find.byTooltip('Show the roll history'));
    final newTurn = tester.getRect(key('new-turn'));
    expect(handle.right, moreOrLessEquals(panel.right));
    expect(newTurn.right, lessThan(handle.left));
    expect(newTurn.bottom, lessThanOrEqualTo(panel.top));
    expect(key('action-counter'), findsOneWidget);
    expect(key('end-round'), findsNothing);

    // An action taken on the sheet shows on the map.
    await tap(find.byType(BackButton));
    await tap(key('action-perform-guard_up-guardUp-1'));
    await openMap(tester);
    await tap(key('end-round'));
    expect(key('end-round'), findsNothing);

    await tap(key('new-turn'));
    await tap(key('end-encounter'));
    expect(key('roll-initiative'), findsOneWidget);

    // And the encounter ended on the map is over on the sheet.
    await tap(find.byType(BackButton));
    expect(key('roll-initiative'), findsOneWidget);
    expect(key('new-turn'), findsNothing);
  });

  testWidgets('the status of the hero is in the top left corner of the map and '
      'follows the turn', (tester) async {
    // Of the major and the minor action.
    List<double> actionShares() => [
      for (final part
          in tester
              .widget<StatusBar>(find.byKey(const ValueKey('status-actions')))
              .parts)
        part.share,
    ];

    await pumpHero(tester);
    await openMap(tester);

    final card = tester.getRect(find.byType(CharacterStatusCard));
    final field = tester.getRect(find.byType(BattleMapView));
    expect(card.topLeft, field.topLeft + const Offset(12, 8));
    final [major, minor] = actionShares();
    expect(major, closeTo(minor * 2, 0.001));

    await tester.tap(find.byKey(const ValueKey('roll-initiative')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final defend = find.byKey(const ValueKey('action-perform-defend'));
    await tester.ensureVisible(defend);
    await tester.tap(defend);
    await tester.pumpAndSettle();
    await openMap(tester);

    expect(actionShares(), [0, minor]);
  });

  testWidgets('the folded attributes of the sheet are under the status of '
      'the hero and roll their tests', (tester) async {
    await pumpHero(tester);
    await openMap(tester);

    final card = tester.getRect(find.byType(CharacterStatusCard));
    final panel = tester.getRect(find.byType(CompactAttributesPanel));
    final field = tester.getRect(find.byType(BattleMapView));
    expect(panel.left, card.left);
    expect(panel.top, card.bottom + 8);
    expect(panel.bottom, lessThanOrEqualTo(field.bottom));
    // All of them fit on this screen, so there is nothing to scroll.
    final list = find.descendant(
      of: find.byType(CompactAttributesPanel),
      matching: find.byType(Scrollable),
    );
    expect(tester.state<ScrollableState>(list).position.maxScrollExtent, 0);

    final strength = find.byKey(const ValueKey('compact-value-STRENGTH'));
    await tester.dragUntilVisible(
      strength,
      find.byType(CompactAttributesPanel),
      const Offset(0, -50),
    );
    await tester.tap(strength);
    await tester.pumpAndSettle();

    final subject = history.records.single.subject! as AttributeRollSubject;
    expect(subject.attributeName, 'STRENGTH');
  });

  testWidgets('a tab under the map raises the list of the sheet, which rolls '
      'for the hero', (tester) async {
    await pumpHero(tester);
    await openMap(tester);
    final onMap = find.descendant(
      of: find.byType(BattleMapBoard),
      matching: find.byKey(const ValueKey('actions-major')),
    );
    expect(onMap, findsNothing);

    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();
    expect(onMap.hitTestable(), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: onMap,
        matching: find.byKey(const ValueKey('action-attack-melee_attack')),
      ),
    );
    await tester.pumpAndSettle();
    expect(history.records.single.characterName, 'Aria');
  });

  testWidgets('the grimoire of the hero casts over the map, and Escape closes '
      'it', (tester) async {
    await pumpHero(
      tester,
      character: Character(
        info: const CharacterInfo(name: 'Aria', characterClassId: 'mage'),
        spellIds: const ['rock_armor'],
        combat: CharacterCombat(maxMana: 30, currentMana: 30),
      ),
    );
    await openMap(tester);
    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('actions-open-grimoire')));
    await tester.pumpAndSettle();

    final panel = find.byKey(const ValueKey('grimoire-panel'));
    expect(panel.hitTestable(), findsOneWidget);
    expect(
      tester.getRect(panel).bottom,
      lessThan(tester.getRect(find.byType(DicePanel)).top),
    );

    // It takes a minute to cast, so the lists of the actions do not have it.
    final cast = find.byKey(const ValueKey('grimoire-cast-rock_armor'));
    await tester.tap(cast);
    await tester.pumpAndSettle();
    expect(history.records, hasLength(1));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(find.byType(BattleMapBoard).hitTestable(), findsOneWidget);
  });

  testWidgets('the mouse over an attack in a panel lights the hexagons it '
      'reaches', (tester) async {
    await pumpHero(tester);
    await openMap(tester);
    await tester.tap(find.text('Join the map'));
    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();
    final reach = find.byKey(const ValueKey('map-reach'));
    expect(reach, findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      tester.getCenter(
        find.descendant(
          of: find.byType(BattleMapBoard),
          matching: find.byKey(const ValueKey('action-melee_attack')),
        ),
      ),
    );
    await tester.pump();
    expect(
      (tester.widget<CustomPaint>(reach).painter! as BattleMapReachPainter)
          .zones,
      [const ReachZone(ReachKind.attack, 2)],
    );

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(reach, findsNothing);
  });

  testWidgets('an opened action keeps its hexagons lit and the mouse lights '
      'no other until it is closed', (tester) async {
    await pumpHero(tester);
    await openMap(tester);
    await tester.tap(find.text('Join the map'));
    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();

    Finder onMap(String key) => find.descendant(
      of: find.byType(BattleMapBoard),
      matching: find.byKey(ValueKey(key)),
    );
    List<ReachZone>? zones() {
      final reach = find.byKey(const ValueKey('map-reach'));
      if (reach.evaluate().isEmpty) return null;
      return (tester.widget<CustomPaint>(reach).painter!
              as BattleMapReachPainter)
          .zones;
    }

    Future<void> toggle(String key) async {
      await tester.tap(
        find.descendant(of: onMap(key), matching: find.byType(InkWell)).first,
      );
      await tester.pumpAndSettle();
    }

    const melee = [ReachZone(ReachKind.attack, 2)];
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);

    await toggle('action-melee_attack');
    expect(zones(), melee);

    await mouse.moveTo(tester.getCenter(onMap('action-charge')));
    await tester.pump();
    expect(zones(), melee);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(zones(), melee);

    // The rows below move up once the description closes.
    await toggle('action-melee_attack');
    expect(zones(), isNull);
    await mouse.moveTo(tester.getCenter(onMap('action-charge')));
    await tester.pump();
    expect(zones()!.first, const ReachZone(ReachKind.forbidden, 2));

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(zones(), isNull);
  });

  testWidgets('an action is taken against the token made active only while '
      'it reaches it', (tester) async {
    await pumpHero(tester);
    await openMap(tester);
    await tester.tap(find.text('Join the map'));
    await tester.pumpAndSettle();
    map.perform(
      AddBattleMapToken(
        tokenId: 'genlock',
        kind: BattleMapTokenKind.npc,
        sourceId: 'genlock',
        name: 'Genlock',
      ),
      by: const BattleMapActor.gameMaster(),
    );
    await tester.pumpAndSettle();
    final hero = map.map.tokens.firstWhere((token) => token.id != 'genlock');
    final meters = BattleMap.metersBetween(
      hero.cell,
      map.map.tokenById('genlock')!.cell,
    );

    await tester.tap(find.byTooltip('Genlock'));
    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();

    Finder onMap(String key) => find.descendant(
      of: find.byType(BattleMapBoard),
      matching: find.byKey(ValueKey(key)),
    );
    String? note(String id) {
      final found = onMap('action-target-$id');
      return found.evaluate().isEmpty ? null : tester.widget<Text>(found).data;
    }

    expect(note('melee_attack'), 'Genlock is out of reach: $meters yd');
    await tester.tap(onMap('action-attack-melee_attack'));
    await tester.pumpAndSettle();
    expect(history.records, isEmpty);

    map.perform(
      MoveBattleMapToken(
        tokenId: 'genlock',
        to: HexCell(hero.cell.column + 1, hero.cell.row),
      ),
      by: const BattleMapActor.gameMaster(),
    );
    await tester.pumpAndSettle();
    expect(note('melee_attack'), isNull);
    expect(note('charge'), 'Genlock is too close');

    await tester.tap(onMap('action-attack-melee_attack'));
    await tester.pumpAndSettle();
    const genlock = RollTarget(name: 'Genlock', tokenId: 'genlock');
    expect(history.records.single.target, genlock);

    // The damage goes to the one the attack hit, even with none active. The
    // panel is lowered first, as it lies over the hexagons next to the hero.
    final majorTab = find.byKey(const ValueKey('map-actions-tab-major'));
    await tester.tap(majorTab);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Genlock'));
    await tester.tap(majorTab);
    await tester.pumpAndSettle();
    expect(note('charge'), isNull);
    await tester.tap(onMap('action-damage-melee_attack'));
    await tester.pumpAndSettle();
    expect(history.records.last.subject, isA<DamageRollSubject>());
    expect(history.records.last.target, genlock);

    // With none active, it is made against no one.
    await tester.tap(onMap('action-attack-melee_attack'));
    await tester.pumpAndSettle();
    expect(history.records.last.subject, isA<AttackRollSubject>());
    expect(history.records.last.target, isNull);
  });

  group('an attack on an NPC token', () {
    late NpcRosterController npcs;

    setUp(() => npcs = NpcRosterController());
    tearDown(() => npcs.dispose());

    // The hero next to a Genlock with 20 Health, made active.
    Future<void> faceGenlock(
      WidgetTester tester, {
      required int defence,
      int armor = 0,
      bool resolvesAttacks = true,
      GameTableController? gameTable,
      Character? hero,
      List<int> Function()? dice,
    }) async {
      final genlock = Npc(
        id: 'genlock-npc',
        character: Character(
          info: const CharacterInfo(name: 'Genlock'),
          combat: CharacterCombat(maxHealth: 20, currentHealth: 20),
        ),
        defenseOverride: defence,
        armorRatingOverride: armor,
      );
      npcs.addAll([genlock]);

      useDesktop(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character:
                hero ?? Character(info: const CharacterInfo(name: 'Aria')),
            onBackToCharacters: () {},
            rollHistory: history,
            battleMap: map,
            npcs: npcs,
            resolvesAttacks: resolvesAttacks,
            gameTable: gameTable,
            diceRoller: (roll) async =>
                (dice?.call() ?? [3, 3, 5]).take(roll.diceCount).toList(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openMap(tester);
      await tester.tap(find.text('Join the map'));
      await tester.pumpAndSettle();

      final cell = map.map.tokens.single.cell;
      map.perform(
        AddBattleMapToken(
          tokenId: 'genlock',
          kind: BattleMapTokenKind.npc,
          sourceId: genlock.id,
          name: 'Genlock',
          health: 20,
          maxHealth: 20,
        ),
        by: const BattleMapActor.gameMaster(),
      );
      map.perform(
        MoveBattleMapToken(
          tokenId: 'genlock',
          to: HexCell(cell.column + 1, cell.row),
        ),
        by: const BattleMapActor.gameMaster(),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Genlock'));
      await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
      await tester.pumpAndSettle();
    }

    Finder onMap(String key) => find.descendant(
      of: find.byType(BattleMapBoard),
      matching: find.byKey(ValueKey(key)),
    );

    int? genlockHealth() => map.map.tokenById('genlock')!.health;

    testWidgets('hits on its Defence and takes the damage less the armour '
        'off its Health', (tester) async {
      await faceGenlock(tester, defence: 5, armor: 1);

      await tester.tap(onMap('action-attack-melee_attack'));
      await tester.pumpAndSettle();
      final attack = history.records.last;
      expect(attack.targetNumber, 5);
      expect(attack.isSuccess, isTrue);
      // The players see only that it hit the Defence, not how high it is.
      expect(attack.hidesTargetNumber, isTrue);
      expect(
        tester
            .widget<DiceBlock>(find.byKey(const ValueKey('dice-outcome')))
            .label,
        'Defence',
      );

      await tester.tap(onMap('action-damage-melee_attack'));
      await tester.pumpAndSettle();
      final damage = history.records.last;
      expect(damage.subject, isA<DamageRollSubject>());
      expect(genlockHealth(), 20 - (damage.total - 1));
      // Only the game master is told of it, in the history of this device.
      final note = history.entries.last as HealthNote;
      expect(
        (note.name, note.before, note.damage, note.armor, note.after),
        ('Genlock', 20, damage.total, 1, genlockHealth()),
      );
      expect(history.entriesFor(map.map.tokens.first.sourceId).last, damage);

      // The players do not see it, on the token nor in its tooltip.
      expect(find.byKey(const ValueKey('token-health-genlock')), findsNothing);
      expect(find.byTooltip('Genlock'), findsOneWidget);
    });

    testWidgets('takes only the damage of the reroll in the end', (
      tester,
    ) async {
      final greatsword = EquipmentCatalog.meleeWeapons.firstWhere(
        (weapon) => weapon.catalogId == 'greatsword',
      );
      var dice = [6, 6, 6];
      await faceGenlock(
        tester,
        defence: 5,
        hero: Character(
          info: const CharacterInfo(name: 'Aria'),
          talents: talentUpTo('two_handed_style', TalentLevel.master),
          inventory: CharacterInventory(meleeWeapons: [greatsword]),
          equipment: CharacterEquipment(equippedMeleeWeaponId: greatsword.id),
        ),
        dice: () => dice,
      );
      await tester.tap(onMap('action-attack-melee_attack'));
      await tester.pumpAndSettle();
      await tester.tap(onMap('action-damage-melee_attack'));
      await tester.pumpAndSettle();
      final first = genlockHealth()!;

      dice = [1, 1, 1];
      await tester.tap(find.byTooltip(RegExp('^You can reroll. The second')));
      await tester.pumpAndSettle();

      expect(genlockHealth(), 20 - history.records.last.total);
      expect(genlockHealth(), greaterThan(first));
    });

    testWidgets('goes to every player at the table, with the Defence hidden', (
      tester,
    ) async {
      final repository = FakeGameTableRepository(
        otherPlayers: const [TablePlayer(playerId: 'p2', name: 'Bram')],
      );
      final table = GameTableController(
        rollHistory: history,
        repository: repository,
        playerId: 'p1',
      );
      addTearDown(table.dispose);
      await table.join(
        keys: const PubNubKeys(publishKey: 'pub-c-1', subscribeKey: 'sub-c-1'),
        pin: '1234',
        name: 'Aria',
      );

      await faceGenlock(tester, defence: 5, armor: 1, gameTable: table);
      await tester.tap(onMap('action-attack-melee_attack'));
      await tester.pumpAndSettle();
      await tester.tap(onMap('action-damage-melee_attack'));
      await tester.pumpAndSettle();

      final sent = repository.session!.published;
      expect(sent.map((record) => record.subject), [
        isA<AttackRollSubject>(),
        isA<DamageRollSubject>(),
      ]);
      expect(sent.first.target?.name, 'Genlock');
      expect(sent.first.isSuccess, isTrue);
      expect(sent.first.hidesTargetNumber, isTrue);
      expect(sent.last.target?.name, 'Genlock');
    });

    testWidgets('is left to the GM while the app does not work attacks out', (
      tester,
    ) async {
      await faceGenlock(tester, defence: 40, resolvesAttacks: false);

      await tester.tap(onMap('action-attack-melee_attack'));
      await tester.pumpAndSettle();
      expect(history.records.last.targetNumber, isNull);

      await tester.tap(onMap('action-damage-melee_attack'));
      await tester.pumpAndSettle();
      expect(history.records.last.subject, isA<DamageRollSubject>());
      expect(genlockHealth(), 20);
    });

    testWidgets('that misses deals no damage', (tester) async {
      await faceGenlock(tester, defence: 40);

      await tester.tap(onMap('action-attack-melee_attack'));
      await tester.pumpAndSettle();
      expect(history.records.last.isSuccess, isFalse);

      // The button still works, if the GM allows it, but takes nothing.
      await tester.tap(onMap('action-damage-melee_attack'));
      await tester.pumpAndSettle();
      expect(history.records.last.subject, isA<DamageRollSubject>());
      expect(genlockHealth(), 20);
    });
  });

  testWidgets('an attack on another hero hits on their Defence and takes '
      'the damage less the armour off their sheet', (tester) async {
    final bran = Character(
      info: const CharacterInfo(name: 'Bran'),
      combat: CharacterCombat(maxHealth: 20, currentHealth: 20),
    );
    final changed = <Character>[];

    useDesktop(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: Character(info: const CharacterInfo(name: 'Aria')),
          onCharacterChanged: changed.add,
          onBackToCharacters: () {},
          rollHistory: history,
          battleMap: map,
          heroById: (id) => id == bran.id ? bran : null,
          diceRoller: (roll) async => [3, 3, 5].take(roll.diceCount).toList(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMap(tester);
    await tester.tap(find.text('Join the map'));
    await tester.pumpAndSettle();

    final aria = map.map.tokens.single.cell;
    map.perform(
      AddBattleMapToken(
        tokenId: 'bran',
        kind: BattleMapTokenKind.hero,
        sourceId: bran.id,
        name: 'Bran',
      ),
      by: const BattleMapActor.gameMaster(),
    );
    map.perform(
      MoveBattleMapToken(
        tokenId: 'bran',
        to: HexCell(aria.column + 1, aria.row),
      ),
      by: const BattleMapActor.gameMaster(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bran'));
    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();

    Finder onMap(String key) => find.descendant(
      of: find.byType(BattleMapBoard),
      matching: find.byKey(ValueKey(key)),
    );

    await tester.tap(onMap('action-attack-melee_attack'));
    await tester.pumpAndSettle();
    final defence = CharacterStatusService.defence(bran);
    expect(history.records.last.targetNumber, defence);
    expect(history.records.last.isSuccess, isTrue);

    changed.clear();
    await tester.tap(onMap('action-damage-melee_attack'));
    await tester.pumpAndSettle();
    final lost =
        history.records.last.total - CharacterStatusService.armor(bran);
    expect(lost, greaterThan(0));
    // The history of Bran shows the attack, its damage and what it took.
    expect(history.entriesFor(bran.id), [
      isA<RollRecord>().having(
        (r) => r.subject,
        'subject',
        isA<AttackRollSubject>(),
      ),
      isA<RollRecord>().having(
        (r) => r.subject,
        'subject',
        isA<DamageRollSubject>(),
      ),
      isA<HealthNote>()
          .having((n) => n.before, 'before', 20)
          .having((n) => n.after, 'after', 20 - lost),
    ]);
    expect(
      changed
          .lastWhere((character) => character.id == bran.id)
          .combat
          .currentHealth,
      20 - lost,
    );
  });

  group('walking on the map', () {
    Offset onScreen(WidgetTester tester, HexCell cell) => tester
        .renderObject<RenderBox>(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint && widget.painter is BattleMapGridPainter,
          ),
        )
        .localToGlobal(HexLayout.centerOf(cell));

    // Pulls the token of the hero along its row and holds it there.
    Future<TestGesture> pull(WidgetTester tester, {required int meters}) async {
      final from = map.map.tokens.single.cell;
      final to = HexCell(from.column + meters ~/ 2, from.row);
      final gesture = await tester.startGesture(
        onScreen(tester, from),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(onScreen(tester, to));
      await tester.pump();
      return gesture;
    }

    List<Color> colors(WidgetTester tester) => [
      for (final stretch
          in (tester
                      .widget<CustomPaint>(
                        find.byWidgetPredicate(
                          (widget) =>
                              widget is CustomPaint &&
                              widget.painter is BattleMapMovePainter,
                        ),
                      )
                      .painter!
                  as BattleMapMovePainter)
              .stretches)
        stretch.color,
    ];

    String counter(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const ValueKey('action-counter')))
        .textSpan!
        .toPlainText();

    Future<void> drop(WidgetTester tester, TestGesture gesture) async {
      await gesture.up();
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> joinMap(WidgetTester tester) async {
      await pumpHero(tester);
      await openMap(tester);
      await tap(tester, find.text('Join the map'));
    }

    testWidgets('is free out of an encounter', (tester) async {
      await joinMap(tester);

      final gesture = await pull(tester, meters: 40);
      expect(find.text('40 yd'), findsOneWidget);
      expect(find.textContaining('action'), findsNothing);
      expect(colors(tester), [AppColors.mapMove]);
      await drop(tester, gesture);

      await tap(tester, find.byKey(const ValueKey('roll-initiative')));
      expect(counter(tester), startsWith('1/1 major · 1/1 minor or'));
    });

    testWidgets('takes a minor action, then what is left of it, then a major '
        'one', (tester) async {
      await joinMap(tester);
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));

      var gesture = await pull(tester, meters: 8);
      expect(find.text('8 yd'), findsOneWidget);
      expect(find.text('minor action'), findsOneWidget);
      expect(colors(tester), [AppColors.mapMove]);
      await drop(tester, gesture);
      expect(
        counter(tester),
        '1/1 major · 0/1 minor · 2/10 yd or 1/2 minor · 2/10 yd',
      );

      gesture = await pull(tester, meters: 2);
      expect(find.text('the move goes on'), findsOneWidget);
      await drop(tester, gesture);
      expect(counter(tester), startsWith('1/1 major · 0/1 minor · 0/10 yd'));

      gesture = await pull(tester, meters: 14);
      expect(
        find.text('major action instead of the minor + minor action'),
        findsOneWidget,
      );
      expect(colors(tester), [AppColors.mapRun, AppColors.mapMove]);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 0/1 minor · 6/30 yd');
    });

    testWidgets('three Moves in a row are a Run and a Move, as in the other '
        'order', (tester) async {
      await joinMap(tester);
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));

      await drop(tester, await pull(tester, meters: 10));
      expect(counter(tester), startsWith('1/1 major · 0/1 minor · 0/10 yd'));

      var gesture = await pull(tester, meters: 10);
      expect(find.text('major action instead of the minor'), findsOneWidget);
      expect(colors(tester), [AppColors.mapRun]);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 1/1 minor · 0/20 yd');

      gesture = await pull(tester, meters: 10);
      expect(find.text('minor action'), findsOneWidget);
      expect(colors(tester), [AppColors.mapMove]);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 0/1 minor · 0/30 yd');

      // The GM lets the hero go on: that gives nothing more to walk.
      gesture = await pull(tester, meters: 4);
      expect(find.text('over major and minor actions'), findsOneWidget);
      expect(colors(tester), [AppColors.mapTooFar]);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 0/1 minor · 0/30 yd');
    });

    testWidgets('goes on after another action without a new one', (
      tester,
    ) async {
      await joinMap(tester);
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));
      await drop(tester, await pull(tester, meters: 4));

      await tap(tester, find.byType(BackButton));
      final defend = find.byKey(const ValueKey('action-perform-defend'));
      await tester.ensureVisible(defend);
      await tap(tester, defend);
      await openMap(tester);
      expect(counter(tester), '0/1 major · 0/1 minor · 6/10 yd');

      final gesture = await pull(tester, meters: 6);
      expect(find.text('the move goes on'), findsOneWidget);
      expect(colors(tester), [AppColors.mapMove]);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 0/1 minor · 0/10 yd');
    });

    testWidgets('takes the major action next to another minor one, in either '
        'order', (tester) async {
      Future<void> guardUp() async {
        await tap(tester, find.byType(BackButton));
        final button = find.byKey(
          const ValueKey('action-perform-guard_up-guardUp-1'),
        );
        await tester.ensureVisible(button);
        await tap(tester, button);
        await openMap(tester);
      }

      await joinMap(tester);
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));

      await guardUp();
      var gesture = await pull(tester, meters: 4);
      expect(find.text('major action'), findsOneWidget);
      expect(colors(tester), [AppColors.mapRun]);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 0/1 minor · 16/20 yd');

      await tap(tester, find.byKey(const ValueKey('new-turn')));
      await drop(tester, await pull(tester, meters: 4));
      expect(counter(tester), startsWith('1/1 major · 0/1 minor · 6/10 yd'));
      await guardUp();
      expect(counter(tester), '0/1 major · 0/1 minor · 16/20 yd');

      // The rest of the Run.
      gesture = await pull(tester, meters: 16);
      expect(find.text('the run goes on'), findsOneWidget);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 0/1 minor · 0/20 yd');
    });

    testWidgets('a long way takes both actions, and further is red but '
        'allowed', (tester) async {
      await joinMap(tester);
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));

      var gesture = await pull(tester, meters: 26);
      expect(find.text('major and minor actions'), findsOneWidget);
      expect(colors(tester), [AppColors.mapRun, AppColors.mapMove]);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 0/1 minor · 4/30 yd');

      final from = map.map.tokens.single.cell;
      gesture = await pull(tester, meters: 10);
      expect(find.text('over major and minor actions'), findsOneWidget);
      expect(colors(tester), [AppColors.mapMove, AppColors.mapTooFar]);
      await drop(tester, gesture);
      expect(map.map.tokens.single.cell.distanceTo(from), 5);
      expect(counter(tester), '0/1 major · 0/1 minor · 0/30 yd');
    });

    testWidgets('names the Run that goes on and the action after it', (
      tester,
    ) async {
      await joinMap(tester);
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));
      await drop(tester, await pull(tester, meters: 12));

      var gesture = await pull(tester, meters: 8);
      expect(find.text('the run goes on'), findsOneWidget);
      expect(colors(tester), [AppColors.mapRun]);

      await gesture.up();
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('new-turn')));
      await drop(tester, await pull(tester, meters: -12));

      gesture = await pull(tester, meters: 14);
      expect(find.text('the run goes on + minor action'), findsOneWidget);
      expect(colors(tester), [AppColors.mapRun, AppColors.mapMove]);
      await drop(tester, gesture);
      expect(counter(tester), '0/1 major · 0/1 minor · 4/30 yd');
    });

    testWidgets('a token that goes back takes no action', (tester) async {
      await joinMap(tester);
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));

      await drop(tester, await pull(tester, meters: -20));
      expect(counter(tester), startsWith('1/1 major · 1/1 minor or'));
    });

    testWidgets('a Move taken on the sheet pays for the way', (tester) async {
      await joinMap(tester);
      await tap(tester, find.byKey(const ValueKey('roll-initiative')));
      await tap(tester, find.byType(BackButton));
      final move = find.byKey(const ValueKey('action-perform-move'));
      await tester.ensureVisible(move);
      await tap(tester, move);
      await openMap(tester);

      await drop(tester, await pull(tester, meters: 10));
      expect(counter(tester), startsWith('1/1 major · 0/1 minor · 0/10 yd'));
    });
  });

  testWidgets('the sheet and the map stay as they were left', (tester) async {
    await pumpHero(tester);
    final sheet = tester
        .stateList<ScrollableState>(
          find.descendant(
            of: find.byType(CharacterSheet),
            matching: find.byType(Scrollable),
          ),
        )
        .firstWhere((state) => state.position.maxScrollExtent > 120);
    sheet.position.jumpTo(120);
    await openMap(tester);
    expect(find.byType(CharacterSheet), findsNothing);

    final field = tester.widget<InteractiveViewer>(
      find.descendant(
        of: find.byType(BattleMapView),
        matching: find.byType(InteractiveViewer),
      ),
    );
    final zoomed = Matrix4.diagonal3Values(2, 2, 2);
    field.transformationController!.value = zoomed;

    // The back of the system returns to the sheet, not to the characters.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CharacterSheet), findsOneWidget);
    expect(find.byType(BattleMapBoard), findsNothing);
    expect(sheet.mounted, isTrue);
    expect(sheet.position.pixels, 120);

    await openMap(tester);
    expect(field.transformationController!.value, zoomed);
  });

  testWidgets('the game master rolls on the map for the NPC they choose', (
    tester,
  ) async {
    useDesktop(tester);
    final roster = NpcRosterController()
      ..addAll([Npc().withName('Genlock'), Npc().withName('Ogre')]);
    addTearDown(roster.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: roster,
          rollHistory: history,
          battleMap: map,
          diceRoller: (roll) async => [1, 2, 4].take(roll.diceCount).toList(),
        ),
      ),
    );
    await openMap(tester);

    await tester.tap(find.text('Ogre'));
    await tester.pumpAndSettle();
    expect(roster.selected!.name, 'Ogre');
    // Choosing an NPC puts nothing on the map.
    expect(map.map.tokens, isEmpty);

    await tester.tap(find.byTooltip('Roll all'));
    await tester.pumpAndSettle();
    expect(history.records.single.characterName, 'GM (Ogre)');

    await tester.tap(find.byTooltip('Add to the map: Ogre'));
    await tester.pumpAndSettle();
    expect(map.map.tokens.single.kind, BattleMapTokenKind.npc);
    // Only the game master sees how the NPC is doing.
    final ogre = map.map.tokens.single;
    expect(find.byTooltip('Ogre - Health 30/30'), findsOneWidget);
    expect(find.byKey(ValueKey('token-health-${ogre.id}')), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(BattleMapBoard), findsNothing);
    expect(find.widgetWithText(InputChip, 'Ogre'), findsOneWidget);
  });
}
