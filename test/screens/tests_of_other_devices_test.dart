//test/screens/tests_of_other_devices_test.dart

import 'package:flutter/gestures.dart' show kDoubleTapMinTime;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/services/target_test_service.dart';

import '../helpers/talents.dart';
import '../repositories/fake_game_table_repository.dart';

// What the others at the table do may come while a screen is open.
void main() {
  const emissary = TestParty(name: 'Emissary', tokenId: 'e');

  late TargetTestsController tests;

  setUp(() => tests = TargetTestsController());
  tearDown(() => tests.dispose());

  void useBigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('the open sheet of a hero shows the Health a hit took', (
    tester,
  ) async {
    useBigScreen(tester);
    final heroes = DeviceHeroes();
    await tester.pumpWidget(
      UserPreferencesScope(
        controller: UserPreferencesController(),
        child: MaterialApp(
          home: CharacterSelectionScreen(targetTests: tests, heroes: heroes),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Character 1'));
    await tester.pumpAndSettle();
    final id = tester.widget<GameScreen>(find.byType(GameScreen)).character!.id;
    int health() => heroes.byId(id)!.combat.currentHealth;
    expect(health(), 30);
    expect(find.text('18'), findsNothing);

    tests.dealDamage(
      target: RollTarget(name: 'Character 1', tokenId: 't', characterId: id),
      damage: 12,
    );
    await tester.pumpAndSettle();

    expect(health(), 18);
    expect(find.text('18'), findsWidgets);
  });

  testWidgets('a magic mishap can be handled though a test waits', (
    tester,
  ) async {
    useBigScreen(tester);
    final mage = Character(
      info: const CharacterInfo(name: 'Aria', characterClassId: 'mage'),
      spellIds: const ['grease'],
      combat: CharacterCombat(maxMana: 30, currentMana: 30),
    );
    final dice = [
      [2, 3, 1],
      [6, 6, 6],
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: mage,
          onCharacterChanged: (_) {},
          onBackToCharacters: () {},
          targetTests: tests,
          diceRoller: (_) async => dice.removeAt(0),
        ),
      ),
    );
    for (final key in ['actions-spells', 'action-cast-grease']) {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('magic-mishap-panel')), findsOneWidget);

    // The very test the mishap asks for too, but this roll is the mishap's.
    final id = tests.request(
      initiator: emissary,
      target: TestParty(characterId: mage.id, name: 'Aria', tokenId: 'a'),
      focusIds: const ['willpower_self_discipline'],
      difficulty: const TestAgainst(14),
      source: const SpellTestSource('lightning'),
    );
    // The lit test pulses for ever.
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await settle();
    await tester.tap(
      find.byKey(const ValueKey('magic-mishap-self-discipline')),
    );
    await settle();

    expect(dice, isEmpty);
    expect(tests.isAwaiting(id, TestSide.target), isTrue);
  });

  testWidgets('a dying hero makes the test they are asked for, and no other', (
    tester,
  ) async {
    useBigScreen(tester);
    final hero = Character(
      info: const CharacterInfo(name: 'Bran'),
      combat: CharacterCombat(maxHealth: 20, currentHealth: 0),
    );
    var rolls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: hero,
          onCharacterChanged: (_) {},
          onBackToCharacters: () {},
          targetTests: tests,
          diceRoller: (_) async {
            rolls++;
            return [6, 6, 6];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final constitution = find.byKey(
      const ValueKey('attribute-highlight-value-CONSTITUTION'),
    );
    await tester.tap(constitution, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(rolls, 0);

    final id = tests.request(
      initiator: emissary,
      target: TestParty(characterId: hero.id, name: 'Bran', tokenId: 'b'),
      focusIds: const ['constitution_stamina'],
      difficulty: const TestAgainst(14),
      source: const SpellTestSource('lightning'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(constitution);
    await tester.pumpAndSettle();

    expect(rolls, 1);
    expect(tests.outcomeOf(id), const TestWon(TestSide.target));
  });

  testWidgets('damage can be rolled again though a test waits', (tester) async {
    useBigScreen(tester);
    final greatsword = EquipmentCatalog.meleeWeapons.firstWhere(
      (weapon) => weapon.catalogId == 'greatsword',
    );
    final hero = Character(
      info: const CharacterInfo(name: 'Bran'),
      talents: talentUpTo('two_handed_style', TalentLevel.master),
      inventory: CharacterInventory(meleeWeapons: [greatsword]),
      equipment: CharacterEquipment(equippedMeleeWeaponId: greatsword.id),
    );
    var rolls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: hero,
          onCharacterChanged: (_) {},
          onBackToCharacters: () {},
          targetTests: tests,
          diceRoller: (roll) async {
            rolls++;
            return List.filled(roll.diceCount, 2);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in [
      'action-attack-melee_attack',
      'action-damage-melee_attack',
    ]) {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }
    expect(rolls, 2);

    final id = tests.request(
      initiator: emissary,
      target: TestParty(characterId: hero.id, name: 'Bran', tokenId: 'b'),
      focusIds: const ['constitution_stamina'],
      difficulty: const TestAgainst(14),
      source: const SpellTestSource('lightning'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip(RegExp('^You can reroll. The second')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(rolls, 3);
    expect(tests.isAwaiting(id, TestSide.target), isTrue);
  });

  for (final hasAnother in [true, false]) {
    testWidgets(
      'the test of an NPC this device does not know '
      '${hasAnother ? 'stays while another game master may have it, until its '
                'token leaves the map' : 'is given up when nobody else can '
                'have it'}',
      (tester) async {
        useBigScreen(tester);
        final map = BattleMapController();
        final roster = NpcRosterController();
        final history = RollHistoryController();
        final table = GameTableController(
          rollHistory: history,
          repository: FakeGameTableRepository(
            otherPlayers: [
              TablePlayer(
                playerId: 'p2',
                name: 'Bram',
                isGameMaster: hasAnother,
              ),
            ],
          ),
        );
        addTearDown(() {
          table.dispose();
          history.dispose();
          roster.dispose();
          map.dispose();
        });
        await table.join(
          keys: const PubNubKeys(publishKey: 'p', subscribeKey: 's'),
          pin: '1234',
          name: 'GM',
          isGameMaster: true,
        );
        const gm = BattleMapActor.gameMaster();
        map.perform(
          AddBattleMapToken(
            tokenId: 'e',
            kind: BattleMapTokenKind.npc,
            sourceId: 'npc-of-another',
            name: 'Emissary',
          ),
          by: gm,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: DmScreen(
              roster: roster,
              battleMap: map,
              rollHistory: history,
              gameTable: table,
              targetTests: tests,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final id = tests.request(
          initiator: const TestParty(
            characterId: 'a',
            name: 'Aria',
            tokenId: 'a',
          ),
          target: emissary,
          focusIds: const ['constitution_stamina'],
          difficulty: const TestAgainst(14),
          source: const SpellTestSource('lightning'),
        );
        await tester.pumpAndSettle();
        expect(tests.requestById(id), hasAnother ? isNotNull : isNull);
        if (!hasAnother) return;

        map.perform(const RemoveBattleMapToken('e'), by: gm);
        await tester.pumpAndSettle();
        expect(tests.requestById(id), isNull);
      },
    );
  }

  testWidgets('damage that comes while the Health is typed in stays', (
    tester,
  ) async {
    useBigScreen(tester);
    final hero = Character(
      info: const CharacterInfo(name: 'Bran'),
      combat: CharacterCombat(maxHealth: 30, currentHealth: 20),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: hero,
          onCharacterChanged: (_) {},
          onBackToCharacters: () {},
          targetTests: tests,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('combat_current_health'));
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pump(kDoubleTapMinTime);
    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('combat-value-total')),
      '25',
    );

    hero.combat.takeDamage(8);
    tests.dealDamage(
      target: const RollTarget(name: 'x', tokenId: 'x', characterId: 'x'),
      damage: 1,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('combat-value-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('combat-value-confirm')));
    await tester.pumpAndSettle();

    expect(hero.combat.currentHealth, 17);
  });
}
