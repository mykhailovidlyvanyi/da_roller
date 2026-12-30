//test/screens/spell_effects_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_view.dart';
import 'package:da_roller/widgets/character/common/captioned_icon_button.dart';

import '../helpers/npcs.dart';

// The spells of Aria and of a Warden of the game master on the screens: Aria and
// Bran are heroes of this device, and so is the Warden.
void main() {
  const gm = BattleMapActor.gameMaster();

  late BattleMapController map;
  late RollHistoryController history;
  late TargetTestsController tests;
  late NpcRosterController npcs;
  late DeviceHeroes heroes;
  late SpellEffectsController effects;
  late String ariaId;
  late String branId;

  setUp(() {
    map = BattleMapController();
    history = RollHistoryController();
    tests = TargetTestsController();
    npcs = NpcRosterController();
    heroes = DeviceHeroes();
    effects = SpellEffectsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      tests: tests,
    );
  });
  tearDown(() {
    effects.dispose();
    npcs.dispose();
    map.dispose();
    history.dispose();
    tests.dispose();
  });

  Character aria() => heroes.byId(ariaId)!;
  Character bran() => heroes.byId(branId)!;

  Finder key(String name) => find.byKey(ValueKey(name));
  Finder onMap(String name) =>
      find.descendant(of: find.byType(BattleMapBoard), matching: key(name));
  Finder chip(String spellId) => find.byWidgetPredicate(
    (widget) => switch (widget.key) {
      ValueKey(:final String value) => value.startsWith(
        'spell-effect-chip-$spellId',
      ),
      _ => false,
    },
  );
  Finder token(String id) =>
      find.descendant(of: find.byType(BattleMapView), matching: key(id));
  bool isGrey(WidgetTester tester, String button) =>
      tester.widget<CaptionedIconButton>(onMap(button)).looksDisabled;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  void place(String id, String sourceId, String name, int column) => map
    ..perform(
      AddBattleMapToken(
        tokenId: id,
        kind: name == 'Warden'
            ? BattleMapTokenKind.npc
            : BattleMapTokenKind.hero,
        sourceId: sourceId,
        name: name,
        health: name == 'Warden' ? 60 : null,
        maxHealth: name == 'Warden' ? 60 : null,
      ),
      by: gm,
    )
    ..perform(
      MoveBattleMapToken(tokenId: id, to: HexCell(column, 8)),
      by: gm,
    );

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  // The sheet of Aria with the map open, and Bran and the Warden beside her.
  Future<void> play(
    WidgetTester tester, {
    Size size = const Size(1600, 1600),
  }) async {
    setSize(tester, size);
    final sword = CharacterEquipmentService.createMeleeWeapon(
      EquipmentCatalog.meleeWeapons.firstWhere((w) => w.name == 'Shortsword'),
    );
    await tester.pumpWidget(
      UserPreferencesScope(
        controller: UserPreferencesController(),
        child: MaterialApp(
          home: CharacterSelectionScreen(
            targetTests: tests,
            heroes: heroes,
            battleMap: map,
            rollHistory: history,
            spellEffects: effects,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final [first, second, ...] = heroes.all;
    ariaId = first.id;
    branId = second.id;
    for (final (hero, name) in [(first, 'Aria'), (second, 'Bran')]) {
      heroes.update(
        hero.copyWith(
          status: CharacterStatus.completed,
          info: CharacterInfo(name: name, characterClassId: 'mage'),
          attributes: [
            for (final attribute in Character(level: 1).attributes)
              CharacterAttribute(
                name: attribute.name,
                baseValue: attribute.name == 'MAGIC' ? 4 : 1,
              ),
          ],
          inventory: CharacterInventory(meleeWeapons: [sword]),
          equipment: CharacterEquipment(equippedMeleeWeaponId: sword.id),
          spellIds: const [
            'haste',
            'heroic_aura',
            'frost_weapons',
            'force_field',
            'fireball',
            'rejuvenate',
            'winters_grasp',
            'stinging_swarm',
          ],
          combat: CharacterCombat(
            maxHealth: 40,
            currentHealth: 40,
            maxMana: 60,
            currentMana: 60,
            isInEncounter: true,
          ),
        ),
      );
    }
    place('t-aria', ariaId, 'Aria', 10);
    place('t-bran', branId, 'Bran', 11);
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push<void>(
          MaterialPageRoute(
            builder: (_) => GameScreen(
              character: aria(),
              onCharacterChanged: heroes.update,
              onBackToCharacters: () {},
              rollHistory: history,
              battleMap: map,
              heroById: heroes.byId,
              targetTests: tests,
              spellEffects: effects,
              diceRoller: (roll) async =>
                  const [6, 5, 4].take(roll.diceCount).toList(),
            ),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Battle map'));
  }

  // A cast of Bran, whose sheet is closed.
  void castByBran(String spellId, {String on = 't-aria'}) => map.perform(
    PutSpellEffects([_effectOf(spellId, casterId: 't-bran', targetId: on)]),
    by: gm,
  );

  Future<void> openSpells(WidgetTester tester) async {
    if (onMap('actions-spells').evaluate().isEmpty) {
      await tap(tester, onMap('map-actions-tab-major'));
    }
    await tap(tester, onMap('actions-spells'));
  }

  testWidgets('a cast on another hero changes their sheet, the map shows it, '
      'and the cross on the sheet of the caster ends it', (tester) async {
    await play(tester);
    final before = CharacterStatusService.defence(bran());
    await tap(tester, token('t-bran'));
    await openSpells(tester);
    await tap(tester, onMap('action-cast-heroic_aura'));

    expect(CharacterStatusService.defence(bran()), before + 2);
    expect(CharacterStatusService.defence(aria()), before);
    expect(onMap('token-spells-t-bran'), findsOne);
    expect(onMap('token-spells-t-aria'), findsNothing);
    expect(find.byTooltip('Bran\nHeroic Aura'), findsOne);

    await tap(tester, find.byType(BackButton).last);
    expect(chip('heroic_aura'), findsOne);
    await tap(
      tester,
      find.descendant(
        of: chip('heroic_aura'),
        matching: find.byType(IconButton),
      ),
    );
    expect(chip('heroic_aura'), findsNothing);
    // By hand, which a spell that is over by itself is told apart from.
    expect(aria().combat.endedCastIds, hasLength(1));
    expect(CharacterStatusService.defence(bran()), before);
    expect(map.map.effects, isEmpty);
  });

  testWidgets('the cast of a Stinging Swarm on a token has its damage to '
      'roll on the sheet, but not over the map', (tester) async {
    await play(tester);
    await tap(tester, token('t-bran'));
    await openSpells(tester);
    expect(onMap('action-effect-roll-stinging_swarm'), findsNothing);
    await tap(tester, onMap('action-cast-stinging_swarm'));
    expect(map.map.effects.single.spellId, 'stinging_swarm');
    expect(onMap('action-effect-roll-stinging_swarm'), findsNothing);
    await tap(tester, onMap('actions-open-grimoire'));
    await tap(tester, key('spell_option_stinging_swarm'));
    expect(key('grimoire-cast-stinging_swarm'), findsOne);
    expect(key('grimoire-effect-roll-stinging_swarm'), findsNothing);
    await tap(tester, key('close-grimoire'));

    await tap(tester, find.byType(BackButton).last);
    await tap(tester, key('actions-spells'));
    expect(key('action-effect-roll-stinging_swarm'), findsOne);
    await tap(tester, key('actions-open-grimoire'));
    await tap(tester, key('spell_option_stinging_swarm'));
    expect(key('grimoire-effect-roll-stinging_swarm'), findsOne);
  });

  testWidgets('the cast of a Stinging Swarm on nobody leaves its damage to be '
      'counted by hand', (tester) async {
    await play(tester);
    await tap(tester, find.byType(BackButton).last);
    await tap(tester, key('actions-spells'));
    await tap(tester, key('action-cast-stinging_swarm'));
    expect(key('action-effect-roll-stinging_swarm'), findsOne);
    expect(map.map.effects, isEmpty);
  });

  testWidgets('an area spell knocks down those who fail', (tester) async {
    await play(tester);
    await openSpells(tester);
    await tap(tester, onMap('action-pick-area-fireball'));
    await tap(tester, token('t-bran'));
    await tap(tester, onMap('area-pick-cast'));
    final request = tests
        .involving(branId)
        .firstWhere((request) => request.target.characterId == branId);
    tests.submitRoll(
      request.id,
      TestSide.target,
      TestRoll(
        record: RollRecord(
          characterId: branId,
          characterName: 'Bran',
          origin: RollOrigin.local,
          diceResults: const [1, 1, 1],
          totalModifier: 0,
        ),
        attributeValue: 0,
      ),
    );
    await tester.pumpAndSettle();
    // The controllers were made outside of the clock of the test.
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(bran().combat.isProne, isTrue);
  });

  testWidgets('only the 2 of Frost Weapons pierce armour in a blow', (
    tester,
  ) async {
    await play(tester);
    final dealt = <DamageDealt>[];
    tests.damageDealt.listen(dealt.add);
    place('w', 'warden', 'Warden', 9);
    await tester.pumpAndSettle();
    await openSpells(tester);
    await tap(tester, onMap('action-pick-area-frost_weapons'));
    await tap(tester, onMap('area-pick-cast'));
    await tap(tester, onMap('new-turn'));
    await tap(tester, token('w'));
    if (onMap('action-attack-melee_attack').evaluate().isEmpty) {
      await tap(tester, onMap('map-actions-tab-major'));
    }
    if (onMap('action-attack-melee_attack').evaluate().isEmpty) {
      await tap(tester, onMap('actions-spells'));
    }
    await tap(tester, onMap('action-attack-melee_attack'));
    await tap(tester, onMap('action-damage-melee_attack'));

    final roll = history.records.last;
    expect(dealt.single.damage, roll.total);
    expect(dealt.single.penetrating, 2);
    expect(dealt.single.isPenetrating, isFalse);
  });

  testWidgets('Force Field greys the movement and the attacks, which still '
      'work', (tester) async {
    await play(tester);
    castByBran('force_field');
    await tester.pumpAndSettle();
    await tap(tester, onMap('map-actions-tab-major'));
    expect(isGrey(tester, 'action-attack-melee_attack'), isTrue);
    expect(isGrey(tester, 'action-perform-defend'), isFalse);
    expect(isGrey(tester, 'action-perform-run'), isTrue);
    expect(
      find.textContaining('Not allowed by a spell: Force Field'),
      findsNothing,
    );
    expect(
      tester.widget<CaptionedIconButton>(onMap('action-perform-run')).tooltip,
      contains('Not allowed by a spell: Force Field'),
    );
    await tap(tester, onMap('action-perform-run'));
    expect(aria().combat.majorActionsUsed, 1);
    // The game master has allowed it, so the way is paid for.
    expect(
      CharacterActionsService.moveAllowance(aria())!.left,
      aria().combat.runMetersLeft,
    );
    expect(aria().combat.runMetersLeft, greaterThan(0));
  });

  testWidgets('a spell of another caster has no cross for its target', (
    tester,
  ) async {
    await play(tester);
    castByBran('haste');
    await tester.pumpAndSettle();
    await tap(tester, find.byType(BackButton).last);
    expect(chip('haste'), findsOne);
    expect(
      find.descendant(of: chip('haste'), matching: find.byType(IconButton)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: chip('haste'),
        matching: find.textContaining('from Bran', findRichText: true),
      ),
      findsOne,
    );
    expect(key('action-lightning_attack'), findsOne);
  });

  group('the game master', () {
    Future<void> open(
      WidgetTester tester, {
      Size size = const Size(1600, 1600),
    }) async {
      setSize(tester, size);
      npcs.addAll([sampleNpc()]);
      place('w', npcs.npcs.single.id, 'Warden', 12);
      place('h', 'hero', 'Aria', 13);
      map.perform(
        PutSpellEffects([
          for (final spellId in ['haste', 'force_field', 'heroic_offense'])
            for (final id in ['w', 'h'])
              _effectOf(spellId, casterId: 'h', targetId: id),
        ]),
        by: gm,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: DmScreen(
            roster: npcs,
            rollHistory: history,
            battleMap: map,
            targetTests: tests,
            spellEffects: effects,
            diceRoller: (roll) async => const [3, 4, 5],
          ),
        ),
      );
      await tap(tester, find.byTooltip('Battle map'));
    }

    testWidgets('ends a spell on a hero of another device', (tester) async {
      await open(tester);
      final haste = map.map.effectsOn('h').first;
      expect(onMap('token-effect-${haste.id}'), findsOne);
      await tap(tester, onMap('end-token-effect-${haste.id}'));
      expect(map.map.effectsOn('h'), hasLength(2));
      expect(map.map.effectsOn('w'), hasLength(3));
    });

    testWidgets('keeps the numbers of the spells off the NPC itself', (
      tester,
    ) async {
      await open(tester);
      final copy = npcs.copyOf(map.map.tokenById('w')!)!;
      int strength(Character one) => one.attributes
          .firstWhere((attribute) => attribute.name == 'STRENGTH')
          .value;
      expect(strength(copy.character), 6);
      npcs.updateCopy('w', copy);
      expect(strength(npcs.npcs.single.character), 5);
    });

    for (final size in const [Size(1280, 800), Size(1600, 900)]) {
      testWidgets('has room for them at $size', (tester) async {
        await open(tester, size: size);
        expect(tester.takeException(), isNull);
      });
    }
  });

  // The fight begins with the turn of [first].
  Future<void> fight(WidgetTester tester, List<String> order) async {
    for (final (index, id) in order.indexed) {
      map.perform(
        RollInitiative(
          tokenId: id,
          roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
        ),
        by: gm,
      );
    }
    map.perform(const BeginEncounter(), by: gm);
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
  }

  group('at the start of a turn', () {
    testWidgets(
      'the target rolls their test, over the map and over the sheet',
      (tester) async {
        await play(tester);
        castByBran('winters_grasp');
        await fight(tester, ['t-aria', 't-bran']);
        expect(find.text('Start of the turn: Aria'), findsOne);
        expect(find.text('If Aria fails the test'), findsOne);
        final button = key(
          'spell-turn-test-${map.map.effects.single.id}-CONSTITUTION',
        );
        expect(button, findsOne);
        await tap(tester, find.byType(BackButton).last);
        expect(button, findsOne);

        // Another test that is awaited does not take the roll.
        tests.request(
          initiator: TestParty(
            characterId: branId,
            name: 'Bran',
            tokenId: 't-bran',
          ),
          target: TestParty(
            characterId: ariaId,
            name: 'Aria',
            tokenId: 't-aria',
          ),
          focusIds: const ['constitution_stamina'],
          difficulty: const TestAgainst(14),
          source: const SpellTestSource('paralyze'),
        );
        await tester.pumpAndSettle();
        // 6 + 5 + 4 and Constitution 1.
        await tap(tester, button);
        await tester.runAsync(pumpEventQueue);
        await tester.pumpAndSettle();
        expect(map.map.effects, isEmpty);
        expect(tests.awaitingRollOf(ariaId), hasLength(1));
        expect(key('spell-turn-panel'), findsNothing);
        expect(history.records.last.total, 16);
      },
    );

    testWidgets('the caster rolls the damage in the turn of the target', (
      tester,
    ) async {
      await play(tester);
      map.perform(
        PutSpellEffects([
          _effectOf(
            'curse_of_mortality',
            casterId: 't-aria',
            targetId: 't-bran',
          ),
        ]),
        by: gm,
      );
      await fight(tester, ['t-bran', 't-aria']);
      final dealt = <DamageDealt>[];
      tests.damageDealt.listen(dealt.add);
      await tap(tester, find.text('Damage 1d6+4'));
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      expect(dealt.single.damage, 10);
      expect(dealt.single.isPenetrating, isTrue);
      expect(dealt.single.target.characterId, branId);
      expect(bran().combat.currentHealth, 30);
      expect(key('spell-turn-panel'), findsNothing);
    });

    testWidgets('one who breaks free spends the action for it', (tester) async {
      await play(tester);
      castByBran('stones_embrace');
      castByBran('pit');
      await tester.pumpAndSettle();
      await tap(tester, onMap('map-actions-tab-major'));
      expect(isGrey(tester, 'action-perform-run'), isTrue);
      expect(isGrey(tester, 'action-attack-melee_attack'), isFalse);
      await fight(tester, ['t-aria', 't-bran']);
      await tap(tester, find.byType(BackButton).last);

      final climb = find.descendant(
        of: chip('pit'),
        matching: find.text('Climb out'),
      );
      await tap(tester, climb);
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      expect(chip('pit'), findsNothing);
      expect(aria().combat.minorActionsUsed, 1);

      await tap(
        tester,
        find.descendant(
          of: chip('stones_embrace'),
          matching: find.text('Break free: Strength +1'),
        ),
      );
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      expect(chip('stones_embrace'), findsNothing);
      expect(aria().combat.minorActionsUsed, 2);
    });

    testWidgets('one who cannot act still may break free', (tester) async {
      await play(tester);
      castByBran('petrify');
      await fight(tester, ['t-aria', 't-bran']);
      await tap(tester, onMap('map-actions-tab-major'));
      expect(isGrey(tester, 'action-attack-melee_attack'), isTrue);
      expect(isGrey(tester, 'action-perform-defend'), isTrue);
      await tap(tester, find.byType(BackButton).last);
      final escape = tester.widget<TextButton>(
        find.descendant(of: chip('petrify'), matching: find.byType(TextButton)),
      );
      expect(escape.onPressed, isNotNull);
    });
  });

  testWidgets('a cursed hero is told why they cannot heal', (tester) async {
    await play(tester);
    aria().combat.currentHealth = 20;
    heroes.update(aria().copyWith());
    castByBran('curse_of_mortality');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '+10 HP'))
          .onPressed,
      isNull,
    );
    await tap(tester, find.byType(BackButton).last);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Tooltip &&
            widget.message == 'A spell keeps you from regaining Health',
      ),
      findsWidgets,
    );
    expect(aria().combat.currentHealth, 20);
  });

  testWidgets('Death Hex: +3 to the attack and the damage, and stunt points '
      'without doubles', (tester) async {
    await play(tester);
    place('w', 'warden', 'Warden', 9);
    castByBran('death_hex', on: 'w');
    await tester.pumpAndSettle();
    await tap(tester, token('w'));
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));
    final attack = history.records.last;
    await tap(tester, onMap('action-damage-melee_attack'));
    final damage = history.records.last;

    map.perform(const RemoveSpellEffects('cast-death_hex'), by: gm);
    await tester.pumpAndSettle();
    await tap(tester, onMap('new-turn'));
    await tap(tester, token('w'));
    await tap(tester, onMap('action-attack-melee_attack'));
    expect(attack.total, history.records.last.total + 3);
    await tap(tester, onMap('action-damage-melee_attack'));
    expect(damage.total, history.records.last.total + 3);
  });

  testWidgets('what a spell does at once is rolled with the cast, and the rest '
      'on the turns of its target', (tester) async {
    await play(tester);
    final hurt = bran();
    hurt.combat.currentHealth = 10;
    heroes.update(hurt.copyWith());
    await fight(tester, ['t-aria', 't-bran']);
    await tap(tester, token('t-bran'));
    await openSpells(tester);
    await tap(tester, onMap('action-cast-rejuvenate'));
    await tap(tester, onMap('action-effect-roll-rejuvenate'));
    expect(bran().combat.currentHealth, 16);

    map.perform(EndTurn(map.map.encounter!.turn), by: gm);
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Healing 1d6'));
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(bran().combat.currentHealth, 22);
    expect(key('spell-turn-panel'), findsNothing);
  });

  // What the counter of the actions says, of whoever is open.
  String counter(WidgetTester tester) =>
      tester.widget<Text>(key('action-counter').last).textSpan!.toPlainText();

  testWidgets('a hero who cannot act has no actions until they are free', (
    tester,
  ) async {
    await play(tester);
    aria().combat.useAction(ActionCost.minor);
    heroes.update(aria().copyWith());
    castByBran('mass_paralysis');
    await tester.pumpAndSettle();
    expect(counter(tester), '0/1 major · 0/1 minor');
    await tap(tester, find.byType(BackButton).last);
    expect(counter(tester), '0/1 major · 0/1 minor');

    map.perform(const RemoveSpellEffects('cast-mass_paralysis'), by: gm);
    await tester.pumpAndSettle();
    expect(counter(tester), '1/1 major · 0/1 minor or 1/2 minor');
  });

  testWidgets('a hero who cannot act keeps the minor actions to climb out', (
    tester,
  ) async {
    await play(tester);
    castByBran('mass_paralysis');
    castByBran('pit');
    await tester.pumpAndSettle();
    expect(counter(tester), '0/1 major · 1/1 minor or 2/2 minor');
  });

  testWidgets('an NPC who cannot act has no actions, and its caster is awaited '
      'only once its test has failed', (tester) async {
    setSize(tester, const Size(1600, 1600));
    npcs.addAll([sampleNpc()]);
    place('w', npcs.npcs.single.id, 'Warden', 12);
    place('h', 'hero', 'Aria', 14);
    map.perform(
      PutSpellEffects([
        for (final spellId in ['petrify', 'winters_grasp'])
          _effectOf(spellId, casterId: 'h', targetId: 'w'),
      ]),
      by: gm,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: npcs,
          rollHistory: history,
          battleMap: map,
          targetTests: tests,
          spellEffects: effects,
          diceRoller: (roll) async => const [1, 1, 1],
        ),
      ),
    );
    await fight(tester, ['w', 'h']);
    expect(find.text('If Warden fails the test'), findsOne);
    await tap(
      tester,
      find
          .descendant(
            of: key('spell-turn-panel'),
            matching: find.byType(OutlinedButton),
          )
          .first,
    );
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(find.text('Waiting for the roll of Aria'), findsOne);

    final copy = npcs.copyOf(map.map.tokenById('w')!)!;
    copy.character.combat.isInEncounter = true;
    npcs.updateCopy('w', copy);
    await tap(tester, find.byTooltip('Battle map'));
    await tap(tester, token('w'));
    expect(counter(tester), '0/1 major · 0/1 minor');
  });

  testWidgets('the game master rolls for each copy apart', (tester) async {
    setSize(tester, const Size(1600, 1600));
    npcs.addAll([sampleNpc()]);
    place('w', npcs.npcs.single.id, 'Warden', 12);
    place('w2', npcs.npcs.single.id, 'Warden', 13);
    place('h', 'hero', 'Aria', 14);
    map.perform(
      PutSpellEffects([
        for (final id in ['w', 'w2'])
          _effectOf('horror', casterId: 'h', targetId: id),
      ]),
      by: gm,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: npcs,
          rollHistory: history,
          battleMap: map,
          targetTests: tests,
          spellEffects: effects,
          diceRoller: (roll) async => const [6, 6, 6],
        ),
      ),
    );
    await fight(tester, ['w', 'w2', 'h']);
    Finder rolls() => find.descendant(
      of: key('spell-turn-panel'),
      matching: find.byType(OutlinedButton),
    );
    await tap(tester, rolls().first);
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(map.map.effects.single.targetId, 'w2');
    expect(key('spell-turn-panel'), findsNothing);
    map.perform(EndTurn(map.map.encounter!.turn), by: gm);
    await tester.pumpAndSettle();
    expect(rolls(), findsWidgets);
  });

  group('a hero in the zone of an enemy mage', () {
    const refusals = {
      'entropic_cloud': 'Roll the test against the spell first: Entropic Cloud',
      'miasma': 'Roll the test against the spell first: Miasma',
    };

    // The zone of [spellId] around Bran, who is an enemy, with Aria in it.
    Future<void> surround(WidgetTester tester, String spellId) async {
      final rule = spellZoneRules[spellId]!;
      map
        ..perform(
          const SetBattleMapTokenSide(
            tokenId: 't-bran',
            side: BattleMapSide.enemies,
          ),
          by: gm,
        )
        ..perform(
          PutSpellZone(
            SpellZone(
              castId: 'zone-$spellId',
              spellId: spellId,
              casterId: 't-bran',
              casterSide: BattleMapSide.enemies,
              magic: 4,
              spellpower: 14,
              span: SpellEffectSpan.untilRemoved,
              center: rule.isAroundCaster ? null : const HexCell(11, 8),
              radius: rule.radius,
            ),
          ),
          by: gm,
        );
      await tester.pumpAndSettle();
    }

    Finder testButton(String spellId) => find.descendant(
      of: key(
        'spell-turn-test-'
        '${map.map.zoneEvents.singleWhere((event) => event.spellId == spellId).id}',
      ),
      matching: find.byType(OutlinedButton),
    );

    Future<void> attack(WidgetTester tester) async {
      if (onMap('action-attack-melee_attack').evaluate().isEmpty) {
        await tap(tester, onMap('map-actions-tab-major'));
      }
      await tap(tester, onMap('action-attack-melee_attack'));
    }

    Future<void> rollValue(WidgetTester tester, String attribute) =>
        tap(tester, onMap('compact-value-$attribute'));

    void requestTest() => tests.request(
      initiator: TestParty(
        characterId: branId,
        name: 'Bran',
        tokenId: 't-bran',
      ),
      target: TestParty(characterId: ariaId, name: 'Aria', tokenId: 't-aria'),
      focusIds: const ['constitution_stamina'],
      difficulty: const TestAgainst(14),
      source: const SpellTestSource('paralyze'),
    );

    for (final MapEntry(key: spellId, value: refusal) in refusals.entries) {
      testWidgets('makes the test against $spellId before an attack', (
        tester,
      ) async {
        await play(tester);
        await surround(tester, spellId);
        await fight(tester, ['t-aria', 't-bran']);
        await tap(tester, token('t-bran'));
        await attack(tester);
        expect(history.records, isEmpty);
        expect(find.text(refusal), findsOne);

        await tap(tester, testButton(spellId).first);
        await tester.runAsync(pumpEventQueue);
        await tester.pumpAndSettle();
        expect(history.records, hasLength(1));
        expect(map.map.zoneEvents, isEmpty);

        await attack(tester);
        expect(history.records, hasLength(2));
      });
    }

    testWidgets('makes the tests in any order, on the sheet as well', (
      tester,
    ) async {
      await play(tester);
      for (final spellId in refusals.keys) {
        await surround(tester, spellId);
      }
      await fight(tester, ['t-aria', 't-bran']);
      requestTest();
      await tester.pumpAndSettle();

      // The usual test goes by the buttons of the sheet.
      await rollValue(tester, 'DEXTERITY');
      expect(history.records, isEmpty);
      expect(
        find.text('Roll the highlighted test against Bran first'),
        findsOne,
      );
      await tap(tester, testButton('miasma').first);
      expect(history.records, hasLength(1));
      expect(tests.awaitingRollOf(ariaId), hasLength(1));
      await rollValue(tester, 'CONSTITUTION');
      expect(history.records, hasLength(2));
      expect(tests.awaitingRollOf(ariaId), isEmpty);

      await tap(tester, find.byType(BackButton).last);
      await tap(tester, key('action-attack-melee_attack'));
      expect(history.records, hasLength(2));
      expect(find.text(refusals['entropic_cloud']!), findsOne);
      await tap(tester, testButton('entropic_cloud').first);
      expect(history.records, hasLength(3));
      await tap(tester, key('action-attack-melee_attack'));
      expect(history.records, hasLength(4));
    });

    const ways = <String, BattleMapAction>{
      'they have left the zone': MoveBattleMapToken(
        tokenId: 't-aria',
        to: HexCell(0, 8),
      ),
      'the mage is on their side': SetBattleMapTokenSide(
        tokenId: 't-bran',
        side: BattleMapSide.players,
      ),
      'the zone is over': RemoveSpellEffects('zone-entropic_cloud'),
    };
    for (final MapEntry(key: way, value: action) in ways.entries) {
      testWidgets('rolls anything once $way', (tester) async {
        await play(tester);
        await surround(tester, 'entropic_cloud');
        await fight(tester, ['t-aria', 't-bran']);
        await rollValue(tester, 'DEXTERITY');
        expect(history.records, isEmpty);

        expect(map.perform(action, by: gm), isTrue);
        await tester.pumpAndSettle();
        expect(map.map.zoneEvents, isEmpty);
        await rollValue(tester, 'DEXTERITY');
        expect(history.records, hasLength(1));
      });
    }

    testWidgets('rolls anything once their turn has passed', (tester) async {
      await play(tester);
      await surround(tester, 'miasma');
      await fight(tester, ['t-aria', 't-bran']);
      await rollValue(tester, 'DEXTERITY');
      expect(history.records, isEmpty);

      map.perform(EndTurn(map.map.encounter!.turn), by: gm);
      await tester.pumpAndSettle();
      await rollValue(tester, 'DEXTERITY');
      expect(history.records, hasLength(1));
    });

    testWidgets('rolls anything before the test against another zone', (
      tester,
    ) async {
      await play(tester);
      await surround(tester, 'wrath_of_the_elvhen');
      await fight(tester, ['t-aria', 't-bran']);
      expect(testButton('wrath_of_the_elvhen'), findsWidgets);
      await rollValue(tester, 'DEXTERITY');
      expect(history.records, hasLength(1));
    });

    testWidgets('rolls anything while the test of another waits', (
      tester,
    ) async {
      await play(tester);
      place('w', 'npc', 'Warden', 12);
      map
        ..perform(
          const SetBattleMapTokenSide(
            tokenId: 't-aria',
            side: BattleMapSide.enemies,
          ),
          by: gm,
        )
        ..perform(
          const SetBattleMapTokenSide(
            tokenId: 'w',
            side: BattleMapSide.players,
          ),
          by: gm,
        );
      await surround(tester, 'entropic_cloud');
      expect(map.map.zoneEvents.single.targetId, 'w');
      await rollValue(tester, 'DEXTERITY');
      expect(history.records, hasLength(1));
    });
  });

  for (final size in const [Size(1024, 768), Size(1600, 900)]) {
    testWidgets('the sheet has room for many spells at $size', (tester) async {
      await play(tester, size: size);
      for (final spellId in const [
        'haste',
        'heroic_defense',
        'telekinetic_weapons',
        'vulnerability_hex',
        'force_field',
        'weakness',
        'daze',
      ]) {
        castByBran(spellId);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final spellId in const [
        'horror',
        'sleep',
        'winters_grasp',
        'curse_of_mortality',
        'paralyze',
        'waking_nightmare',
      ]) {
        castByBran(spellId);
      }
      await fight(tester, ['t-aria', 't-bran']);
      expect(key('spell-turn-panel'), findsOne);
      expect(tester.takeException(), isNull);
      await tap(tester, find.byType(BackButton).last);
      expect(tester.takeException(), isNull);
      expect(chip('daze'), findsOne);
    });
  }
}

SpellEffect _effectOf(
  String spellId, {
  required String casterId,
  required String targetId,
}) => SpellEffect(
  castId: 'cast-$spellId',
  spellId: spellId,
  casterId: casterId,
  targetId: targetId,
  magic: 4,
  spellpower: 14,
  span: SpellEffectSpan.untilRemoved,
);
