//test/screens/leaving_during_roll_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

import '../helpers/npcs.dart';

const _gm = BattleMapActor.gameMaster();

// The screens are opened from the list of the characters and roll the real dice,
// with their animation: it goes with the screen.
void main() {
  late BattleMapController map;
  late NpcRosterController npcs;
  late RollHistoryController history;
  late EncounterTurnsController turns;
  late TurnRolls rolls;
  late Character hero;

  Finder key(String value) => find.byKey(ValueKey(value));
  Finder inStrip(String value) =>
      find.descendant(of: key('initiative-strip'), matching: key(value));

  bool isActive(WidgetTester tester, Finder button) =>
      switch (tester.widget(button)) {
        IconButton(:final onPressed) => onPressed != null,
        ButtonStyleButton(:final onPressed) => onPressed != null,
        final other => throw StateError('$other is no button'),
      };

  // The dice of a roll take 1.8 seconds, a route less than half a second. No
  // pumpAndSettle: a spinner that never stops would only time out.
  Future<void> pumpFor(WidgetTester tester, int milliseconds) async {
    for (var time = 0; time < milliseconds; time += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder, {int wait = 500}) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await pumpFor(tester, wait);
  }

  // It is the turn of the one whose screen it is.
  Future<void> start(WidgetTester tester, {required bool isGameMaster}) async {
    final bow = EquipmentCatalog.rangedWeapons.firstWhere(
      (weapon) => weapon.name == 'Shortbow',
    );
    final arrows = AmmunitionStack(
      ammunition: EquipmentCatalog.arrows,
      quantity: 10,
    );
    map = BattleMapController();
    npcs = NpcRosterController()..addAll([sampleNpc()]);
    history = RollHistoryController();
    rolls = TurnRolls();
    hero = Character(
      status: CharacterStatus.completed,
      info: const CharacterInfo(name: 'Aria'),
      attributes: [
        for (final name in [
          'COMMUNICATION',
          'CONSTITUTION',
          'CUNNING',
          'DEXTERITY',
          'MAGIC',
          'PERCEPTION',
          'STRENGTH',
          'WILLPOWER',
        ])
          CharacterAttribute(name: name, baseValue: 2),
      ],
      inventory: CharacterInventory(
        rangedWeapons: [bow],
        ammunitionStorage: AmmunitionStorage(stacks: [arrows]),
      ),
      equipment: CharacterEquipment(
        equippedRangedWeaponId: bow.id,
        equippedAmmunitionId: arrows.id,
        isBowInHands: true,
      ),
    );
    final heroes = DeviceHeroes()
      ..source = ((id) => id == hero.id ? hero : null)
      ..everyone = (() => [hero])
      ..onChanged = ((changed) => hero = changed)
      ..turnRolls = ((_) => rolls);
    turns = EncounterTurnsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      rollHistory: history,
    );
    addTearDown(() {
      turns.dispose();
      history.dispose();
      npcs.dispose();
      map.dispose();
    });

    for (final (id, kind, sourceId, die) in [
      ('hero', BattleMapTokenKind.hero, hero.id, isGameMaster ? 2 : 5),
      ('npc', BattleMapTokenKind.npc, npcs.npcs.single.id, 4),
    ]) {
      final isNpc = kind == BattleMapTokenKind.npc;
      map
        ..perform(
          AddBattleMapToken(
            tokenId: id,
            kind: kind,
            sourceId: sourceId,
            name: id,
            health: isNpc ? 30 : null,
            maxHealth: isNpc ? 30 : null,
          ),
          by: _gm,
        )
        ..perform(
          RollInitiative(
            tokenId: id,
            roll: InitiativeRoll(dice: [die, die, die], modifier: 0),
          ),
          by: _gm,
        );
    }
    map.perform(const BeginEncounter(), by: _gm);

    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => isGameMaster
                    ? DmScreen(
                        roster: npcs,
                        rollHistory: history,
                        battleMap: map,
                        heroById: heroes.byId,
                        turns: turns,
                      )
                    : GameScreen(
                        character: hero,
                        onCharacterChanged: (changed) => hero = changed,
                        onBackToCharacters: () => Navigator.pop(context),
                        rollHistory: history,
                        battleMap: map,
                        heroById: heroes.byId,
                        turnRolls: rolls,
                        turns: turns,
                      ),
              ),
            ),
            child: const Text('Characters'),
          ),
        ),
      ),
    );
    await tap(tester, find.text('Characters'));
  }

  bool isRolling(WidgetTester tester) =>
      tester.widget<DicePanel>(find.byType(DicePanel)).controller.isRolling;

  Future<void> attack(WidgetTester tester) async {
    // The hero shoots, for the arrow to be missed.
    final shot = key('action-attack-ranged_attack');
    await tap(
      tester,
      shot.evaluate().isEmpty ? find.byTooltip('Roll attack').first : shot,
      wait: 200,
    );
    expect(isRolling(tester), isTrue);
  }

  // By the button of the system, or by the arrow of the screen.
  Future<void> leave(WidgetTester tester, {bool bySystem = true}) async {
    if (bySystem) {
      await tester.binding.handlePopRoute();
    } else {
      await tester.tap(find.byIcon(Icons.arrow_back).first);
    }
    await pumpFor(tester, 800);
    expect(find.byType(DicePanel), findsNothing);
  }

  int arrowsLeft() => hero.inventory.ammunitionStorage.stacks.single.quantity;

  for (final isGameMaster in [false, true]) {
    final who = isGameMaster ? 'the game master' : 'a player';
    final next = isGameMaster ? 'initiative-next' : 'end-turn';

    for (final bySystem in [false, true]) {
      testWidgets('$who who leaves while the dice roll can go on with the turn '
          '(${bySystem ? 'system' : 'arrow'})', (tester) async {
        await start(tester, isGameMaster: isGameMaster);
        await attack(tester);
        await leave(tester, bySystem: bySystem);

        // Nothing was rolled.
        expect(history.entries, isEmpty);
        expect(hero.combat.majorActionsUsed, 0);
        expect(arrowsLeft(), 10);
        expect(rolls.attacks.awaited, isEmpty);
        expect(npcs.npcs.single.character.combat.majorActionsUsed, 0);

        await tap(tester, find.text('Characters'));
        await tap(tester, find.byTooltip('Battle map'));
        for (final button in [
          next,
          'rewind-turn',
          if (isGameMaster) 'initiative-end',
        ]) {
          expect(isActive(tester, inStrip(button)), isTrue, reason: button);
        }

        await tap(tester, inStrip(next));
        // The major action is left.
        await tap(tester, key('end-turn-confirm'));
        expect(map.map.encounter!.turn, 2);
        expect(key('awaited-spinner'), findsNothing);
      });
    }

    testWidgets('$who rolls again after leaving', (tester) async {
      await start(tester, isGameMaster: isGameMaster);
      await attack(tester);
      await leave(tester);
      await tap(tester, find.text('Characters'));

      await attack(tester);
      await pumpFor(tester, 2500);
      expect(isRolling(tester), isFalse);
      expect(history.entries, hasLength(1));
      if (!isGameMaster) {
        expect(hero.combat.majorActionsUsed, 1);
        expect(arrowsLeft(), 9);
      }
    });

    testWidgets(
      'the sheets follow the fight after $who has left during a roll',
      (tester) async {
        await start(tester, isGameMaster: isGameMaster);
        await attack(tester);
        // Meanwhile somebody else ends the fight.
        map.perform(const EndEncounter(), by: _gm);
        await tester.pump();
        expect(hero.combat.isInEncounter, isTrue);

        await leave(tester);
        expect(hero.combat.isInEncounter, isFalse);
      },
    );

    testWidgets('the end of the turn of $who waits no more once they leave', (
      tester,
    ) async {
      await start(tester, isGameMaster: isGameMaster);
      await attack(tester);
      var isAsked = false;
      turns
          .endOf(by: _gm)!
          .ask(
            confirm: () async => isAsked = true,
            onFailed: () => fail('not ended'),
          );
      await tester.pump();
      expect(turns.endOf(by: _gm)!.isWaiting, isTrue);

      await leave(tester);
      expect(isAsked, isTrue);
      expect(map.map.encounter!.turn, 2);
      expect(turns.endOf(by: _gm)!.isWaiting, isFalse);
    });
  }

  testWidgets('a roll goes on when the window changes its size', (
    tester,
  ) async {
    await start(tester, isGameMaster: false);
    await attack(tester);
    tester.view.physicalSize = const Size(500, 1000);
    await tester.pump();
    expect(isRolling(tester), isTrue);
    await pumpFor(tester, 2500);
    expect(isRolling(tester), isFalse);
    expect(history.entries, hasLength(1));
    expect(turns.endOf(by: _gm)!.isWaiting, isFalse);
  });
}
