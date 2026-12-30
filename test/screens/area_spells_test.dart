//test/screens/area_spells_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/device_target_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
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
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/battle_map_zones.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';
import 'package:da_roller/widgets/character/actions_section/awaited_actions.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_table.dart';

import '../helpers/token_taps.dart';
import '../repositories/fake_game_table_repository.dart';

// The spells of Aria on several targets, picked on the battle map: Aria herself
// and Bran of this device, Cara of another one, and a Genlock of the game master.
void main() {
  const gm = BattleMapActor.gameMaster();

  // Dice of a cast that succeeds and stays without stunts.
  const success = [6, 5, 4];

  late BattleMapController map;
  late RollHistoryController history;
  late TargetTestsController tests;
  late DeviceHeroes heroes;
  SpellEffectsController? effects;
  SpellCastsController? casts;
  late List<DamageDealt> dealt;
  late List<HealthGiven> given;
  late List<int> dice;
  late String ariaId;
  late String branId;
  late HexCell ariaCell;

  setUp(() {
    map = BattleMapController();
    history = RollHistoryController();
    tests = TargetTestsController();
    heroes = DeviceHeroes();
    effects = null;
    casts = null;
    dealt = [];
    given = [];
    tests.damageDealt.listen(dealt.add);
    tests.healthGiven.listen(given.add);
    dice = success;
  });
  tearDown(() {
    casts?.dispose();
    effects?.dispose();
    map.dispose();
    history.dispose();
    tests.dispose();
  });

  Character aria() => heroes.byId(ariaId)!;
  Character bran() => heroes.byId(branId)!;
  int mana() => aria().combat.currentMana!;
  int health(Character hero) => hero.combat.currentHealth;

  Finder key(String name) => find.byKey(ValueKey(name));
  Finder onMap(String name) =>
      find.descendant(of: find.byType(BattleMapBoard), matching: key(name));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // The hexagon [columns] to the right of Aria.
  HexCell beside(int columns) =>
      HexCell(ariaCell.column + columns, ariaCell.row);

  Future<void> tapCell(WidgetTester tester, HexCell cell) async {
    final field = tester.renderObject<RenderBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is BattleMapGridPainter,
      ),
    );
    await tester.tapAt(field.localToGlobal(HexLayout.centerOf(cell)));
    await tester.pumpAndSettle();
  }

  // The tokens with a ring, by their names.
  Set<String> ringed(WidgetTester tester) => {
    for (final view in tester.widgetList<BattleMapTokenView>(
      find.descendant(
        of: find.byType(BattleMapBoard),
        matching: find.byType(BattleMapTokenView),
      ),
    ))
      if (view.isActive) view.token.name,
  };

  bool canCast(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(onMap('area-pick-cast')).onPressed !=
      null;

  Set<String> asked() => {
    for (final request in tests.involving(ariaId)) request.target.name,
  };

  // The target called [name] rolls their test.
  Future<void> answer(
    WidgetTester tester,
    String name, {
    required bool passes,
  }) async {
    final request = tests
        .involving(ariaId)
        .lastWhere((request) => request.target.name == name);
    final die = passes ? 6 : 1;
    tests.submitRoll(
      request.id,
      TestSide.target,
      TestRoll(
        record: RollRecord(
          characterId: name,
          characterName: name,
          origin: RollOrigin.local,
          diceResults: [die, die, die],
          totalModifier: 0,
        ),
        attributeValue: 0,
        focusBonus: 0,
      ),
    );
    await tester.pumpAndSettle();
  }

  // The map with Aria on it, Bran one hexagon to the right of her, Cara two and
  // the Genlock three.
  Future<void> play(
    WidgetTester tester, {
    bool isInEncounter = false,
    int magic = 2,
    List<String> spellIds = const [
      'group_heal',
      'flame_blast',
      'shock',
      'hallucination',
      'fireball',
      'fist_of_the_maker',
      'mass_rejuvenation',
      'affliction_hex',
    ],
  }) async {
    tester.view.physicalSize = const Size(1600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      UserPreferencesScope(
        controller: UserPreferencesController(),
        child: MaterialApp(
          home: CharacterSelectionScreen(
            targetTests: tests,
            heroes: heroes,
            battleMap: map,
            rollHistory: history,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final [first, second, ...] = heroes.all;
    ariaId = first.id;
    branId = second.id;
    List<CharacterAttribute> attributes({int magic = 0}) => [
      for (final name in const [
        'COMMUNICATION',
        'CONSTITUTION',
        'CUNNING',
        'DEXTERITY',
        'MAGIC',
        'PERCEPTION',
        'STRENGTH',
        'WILLPOWER',
      ])
        CharacterAttribute(name: name, baseValue: name == 'MAGIC' ? magic : 0),
    ];
    heroes
      ..update(
        first.copyWith(
          status: CharacterStatus.completed,
          info: const CharacterInfo(name: 'Aria', characterClassId: 'mage'),
          attributes: attributes(magic: magic),
          spellIds: spellIds,
          combat: CharacterCombat(
            maxHealth: 40,
            currentHealth: 20,
            maxMana: 60,
            currentMana: 60,
            isInEncounter: isInEncounter,
          ),
        ),
      )
      ..update(
        second.copyWith(
          status: CharacterStatus.completed,
          info: const CharacterInfo(name: 'Bran'),
          attributes: attributes(),
          combat: CharacterCombat(maxHealth: 40, currentHealth: 20),
        ),
      );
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
              spellCasts: casts,
              diceRoller: (roll) async => dice.take(roll.diceCount).toList(),
            ),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Battle map'));
    await tap(tester, find.text('Join the map'));

    // Clear of the buttons at the sides of the screen.
    ariaCell = const HexCell(10, 8);
    map.perform(
      MoveBattleMapToken(tokenId: map.map.tokens.single.id, to: ariaCell),
      by: gm,
    );
    for (final (index, id) in ['Bran', 'Cara', 'Genlock'].indexed) {
      final isNpc = id == 'Genlock';
      map
        ..perform(
          AddBattleMapToken(
            tokenId: id,
            kind: isNpc ? BattleMapTokenKind.npc : BattleMapTokenKind.hero,
            sourceId: id == 'Bran' ? branId : id,
            name: id,
            health: isNpc ? 20 : null,
            maxHealth: isNpc ? 20 : null,
          ),
          by: gm,
        )
        ..perform(
          MoveBattleMapToken(tokenId: id, to: beside(index + 1)),
          by: gm,
        );
    }
    await tester.pumpAndSettle();
  }

  // Opens the panel and the spells in it, unless they are open.
  Future<void> showSpell(WidgetTester tester, String button) async {
    for (final way in ['map-actions-tab-major', 'actions-spells']) {
      if (onMap(button).evaluate().isNotEmpty) return;
      if (way == 'map-actions-tab-major' &&
          onMap('actions-spells').evaluate().isNotEmpty) {
        continue;
      }
      await tap(tester, onMap(way));
    }
  }

  // Goes on to the picking on the map.
  Future<void> pick(WidgetTester tester, String spellId) async {
    await showSpell(tester, 'action-pick-area-$spellId');
    await tap(tester, onMap('action-pick-area-$spellId'));
    expect(onMap('area-pick-bar'), findsOne);
  }

  Future<void> cast(WidgetTester tester) async {
    dice = success;
    await tap(tester, onMap('area-pick-cast'));
    expect(onMap('area-pick-bar'), findsNothing);
  }

  Future<void> rollEffect(
    WidgetTester tester,
    String spellId,
    List<int> results,
  ) async {
    await showSpell(tester, 'action-effect-roll-$spellId');
    dice = results;
    await tap(tester, onMap('action-effect-roll-$spellId'));
  }

  int damageTo(String name) =>
      dealt.singleWhere((event) => event.target.name == name).damage;

  testWidgets('Flame Blast burns all in its strip, who passed by the first '
      'die alone', (tester) async {
    await play(tester);
    await pick(tester, 'flame_blast');
    expect(canCast(tester), isFalse);
    expect(mana(), 60);

    await tapCell(tester, beside(6));
    expect(ringed(tester), {'Bran', 'Cara', 'Genlock'});
    await cast(tester);
    expect(mana(), 57);
    expect(aria().combat.majorActionsUsed, 0);
    expect(asked(), {'Bran', 'Cara', 'Genlock'});

    // The damage waits for all of them.
    await answer(tester, 'Bran', passes: false);
    await answer(tester, 'Cara', passes: true);
    await rollEffect(tester, 'flame_blast', [4, 5]);
    expect(dealt, isEmpty);
    await answer(tester, 'Genlock', passes: false);
    expect(
      tester.widget<Text>(onMap('cast-results-flame_blast')).data,
      'Flame Blast: test failed - Bran, Genlock; passed - Cara',
    );

    await rollEffect(tester, 'flame_blast', [4, 5]);
    expect(damageTo('Bran'), 10);
    expect(damageTo('Cara'), 5);
    expect(damageTo('Genlock'), 10);
    expect(health(bran()), 10);
    expect(health(aria()), 20);
    expect(onMap('cast-results-flame_blast'), findsNothing);
  });

  testWidgets('Shock marks the enemies in its circle, and the mage changes '
      'whom it hits', (tester) async {
    await play(tester);
    await pick(tester, 'shock');
    await tapCell(tester, beside(2));
    expect(ringed(tester), {'Genlock'});
    await tap(tester, find.byTooltip('Bran'));
    expect(ringed(tester), {'Genlock', 'Bran'});
    await tap(tester, find.byTooltip('Genlock'));
    expect(ringed(tester), {'Bran'});
    await tap(tester, find.byTooltip('Genlock'));

    await cast(tester);
    expect(asked(), {'Bran', 'Genlock'});
    await answer(tester, 'Bran', passes: true);
    await answer(tester, 'Genlock', passes: false);
    await rollEffect(tester, 'shock', [5]);
    expect(damageTo('Bran'), 5);
    expect(damageTo('Genlock'), 7);
    expect(dealt, everyElement((DamageDealt event) => event.isPenetrating));
  });

  testWidgets('Affliction Hex tells its main target from the others, and holds '
      'by the test of that one', (tester) async {
    final npcs = NpcRosterController();
    addTearDown(npcs.dispose);
    effects = SpellEffectsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      tests: tests,
    );
    await play(tester);
    // The colours of the icons on the tokens, by their names.
    Map<String, Color> marks() => {
      for (final view in tester.widgetList<BattleMapTokenView>(
        find.descendant(
          of: find.byType(BattleMapBoard),
          matching: find.byType(BattleMapTokenView),
        ),
      ))
        if (view.mark case final mark?) view.token.name: mark.color,
    };

    await pick(tester, 'affliction_hex');
    await tap(tester, find.byTooltip('Cara'));
    await tap(tester, find.byTooltip('Bran'));
    expect(marks(), {
      'Cara': AppColors.mapTarget,
      'Bran': AppColors.mapSecondaryTarget,
      'Genlock': AppColors.mapSecondaryTarget,
    });
    // The circle goes with it.
    map.perform(
      MoveBattleMapToken(tokenId: 'Cara', to: beside(5)),
      by: gm,
    );
    await tester.pumpAndSettle();
    expect(marks().keys, unorderedEquals(['Cara', 'Bran', 'Genlock']));

    await tap(tester, find.byTooltip('Cara'));
    expect(marks(), isEmpty);
    expect(canCast(tester), isFalse);
    await tap(tester, find.byTooltip('Cara'));
    await cast(tester);
    expect(asked(), {'Cara', 'Genlock'});

    // The controllers were made before the test, outside its fake time.
    await answer(tester, 'Genlock', passes: false);
    await tester.runAsync(pumpEventQueue);
    expect(map.map.effects, isEmpty);
    await answer(tester, 'Cara', passes: false);
    await tester.runAsync(pumpEventQueue);
    expect(
      map.map.effects.map((effect) => effect.targetId),
      unorderedEquals(['Cara', 'Genlock']),
    );
  });

  testWidgets('Fireball spares nobody in its circle, the mage neither', (
    tester,
  ) async {
    await play(tester);
    await pick(tester, 'fireball');
    await tapCell(tester, beside(1));
    expect(ringed(tester), {'Aria', 'Bran', 'Cara', 'Genlock'});

    // A tap on one of them moves the circle there.
    await tap(tester, find.byTooltip('Cara'));
    expect(ringed(tester), {'Aria', 'Bran', 'Cara', 'Genlock'});
    await tap(tester, find.byTooltip('Genlock'));
    expect(ringed(tester), {'Bran', 'Cara', 'Genlock'});
    await tapCell(tester, beside(-1));
    expect(ringed(tester), {'Aria', 'Bran'});

    await cast(tester);
    expect(asked(), {'Aria', 'Bran'});
    // Her own test, on her own sheet.
    dice = [1, 1, 1];
    await tap(tester, onMap('compact-value-DEXTERITY'));
    await answer(tester, 'Bran', passes: false);
    await rollEffect(tester, 'fireball', [2, 3, 1]);
    expect((health(aria()), health(bran())), (12, 12));
  });

  testWidgets('Fist of the Maker has no damage to roll when all passed', (
    tester,
  ) async {
    await play(tester);
    await pick(tester, 'fist_of_the_maker');
    await tapCell(tester, beside(5));
    expect(ringed(tester), {'Genlock'});
    await cast(tester);
    await answer(tester, 'Genlock', passes: true);
    await rollEffect(tester, 'fist_of_the_maker', [5]);
    expect(dealt, isEmpty);
    expect(history.records, hasLength(1));
  });

  testWidgets('Group Heal gives each of the picked the whole roll, the mage '
      'among them', (tester) async {
    await play(tester);
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    await tap(tester, onMap('action-strengthen-group_heal'));
    await pick(tester, 'group_heal');
    expect(canCast(tester), isFalse);
    for (final name in ['Aria', 'Bran', 'Cara', 'Genlock']) {
      await tap(tester, find.byTooltip(name));
    }
    expect(ringed(tester), {'Aria', 'Bran', 'Cara', 'Genlock'});
    await tap(tester, find.byTooltip('Genlock'));
    expect(find.text('Targets (3): Aria, Bran, Cara'), findsOne);

    await cast(tester);
    expect(mana(), 54);
    await rollEffect(tester, 'group_heal', [3, 4]);
    expect((health(aria()), health(bran())), (27, 27));
    expect(given.singleWhere((event) => event.target.name == 'Cara').amount, 7);
  });

  testWidgets('Mass Rejuvenation costs more for each target after the first', (
    tester,
  ) async {
    await play(tester);
    await pick(tester, 'mass_rejuvenation');
    await tap(tester, find.byTooltip('Bran'));
    expect(find.text('Cast (10 Mana)'), findsOne);
    await tap(tester, find.byTooltip('Cara'));
    expect(find.text('Cast (15 Mana)'), findsOne);
    await cast(tester);
    expect(mana(), 45);
  });

  testWidgets('nothing is spent when the picking is given up', (tester) async {
    await play(tester, isInEncounter: true);
    await pick(tester, 'fireball');
    await tapCell(tester, beside(2));
    await tap(tester, onMap('area-pick-cancel'));
    expect(onMap('area-pick-bar'), findsNothing);
    expect(mana(), 60);
    expect(aria().combat.majorActionsUsed, 0);
    expect(history.records, isEmpty);
    expect(tests.involving(ariaId), isEmpty);

    // So it is when a panel rises instead, and when the turn is over.
    await pick(tester, 'fireball');
    await tap(tester, onMap('map-actions-tab-major'));
    expect(onMap('area-pick-bar'), findsNothing);
    await pick(tester, 'fireball');
    await tap(tester, onMap('new-turn'));
    expect(onMap('area-pick-bar'), findsNothing);

    // The next picking starts anew.
    await pick(tester, 'fireball');
    expect(canCast(tester), isFalse);
  });

  testWidgets('the grimoire over the map goes on to the picking', (
    tester,
  ) async {
    await play(tester, isInEncounter: true);
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-open-grimoire'));
    await tap(tester, key('spell_option_fireball'));
    await tap(tester, key('grimoire-cast-fireball'));
    expect(key('grimoire-panel'), findsNothing);
    expect(onMap('area-pick-bar'), findsOne);
    expect(mana(), 60);

    await tapCell(tester, beside(5));
    await cast(tester);
    expect(mana(), 49);
    expect(asked(), {'Genlock'});
  });

  testWidgets('Mana lost while the area is picked stops the cast and tells '
      'why, until it is back', (tester) async {
    await play(tester);
    heroes.update(aria().copyWith(combat: aria().combat..currentMana = 11));
    await tester.pumpAndSettle();
    await pick(tester, 'fireball');
    await tapCell(tester, beside(2));
    expect(canCast(tester), isTrue);
    expect(onMap('area-pick-note'), findsNothing);

    await tap(tester, find.text('-10 MP'));
    expect(mana(), 1);
    expect(canCast(tester), isFalse);
    expect(onMap('area-pick-note'), findsOne);

    await tap(tester, find.text('+10 MP'));
    expect(canCast(tester), isTrue);
    await cast(tester);
    expect(mana(), 0);
  });

  testWidgets('an area with nobody in it can be cast', (tester) async {
    await play(tester, isInEncounter: true);
    await pick(tester, 'shock');
    await tapCell(tester, beside(9));
    expect(ringed(tester), isEmpty);
    await cast(tester);
    expect(mana(), 56);
    expect(aria().combat.majorActionsUsed, 1);
    expect(tests.involving(ariaId), isEmpty);
    await rollEffect(tester, 'shock', [5]);
    expect(dealt, isEmpty);
  });

  testWidgets('a failed cast asks nobody and hurts nobody', (tester) async {
    await play(tester);
    await pick(tester, 'flame_blast');
    await tapCell(tester, beside(6));
    dice = [1, 1, 2];
    await tap(tester, onMap('area-pick-cast'));
    expect(mana(), 57);
    expect(tests.involving(ariaId), isEmpty);
    await rollEffect(tester, 'flame_blast', [6, 6]);
    expect(dealt, isEmpty);
  });

  testWidgets('those who were in the area at the cast are its targets, though '
      'they walk away', (tester) async {
    await play(tester);
    await pick(tester, 'flame_blast');
    await tapCell(tester, beside(6));
    await cast(tester);
    map
      ..perform(
        MoveBattleMapToken(tokenId: 'Cara', to: const HexCell(15, 15)),
        by: gm,
      )
      ..perform(const RemoveBattleMapToken('Genlock'), by: gm);
    // As the device of the game master does.
    tests.cancel(
      tests
          .involving(ariaId)
          .singleWhere((request) => request.target.name == 'Genlock')
          .id,
    );
    await tester.pumpAndSettle();
    expect(asked(), {'Bran', 'Cara'});
    await answer(tester, 'Bran', passes: false);
    await answer(tester, 'Cara', passes: false);
    await rollEffect(tester, 'flame_blast', [4, 5]);
    expect({for (final event in dealt) event.target.name}, {'Bran', 'Cara'});
  });

  testWidgets('Hallucination is cast in the grimoire on all who are picked, '
      'and the mage sees who believed it', (tester) async {
    await play(tester);
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-open-grimoire'));
    await tap(tester, key('spell_option_hallucination'));
    for (final name in ['Bran', 'Cara', 'Genlock']) {
      await tap(tester, key('grimoire-target-$name'));
    }
    expect(find.text('Cast (25 Mana)'), findsOne);
    dice = success;
    await tap(tester, key('grimoire-cast-hallucination'));
    expect(mana(), 35);
    expect(asked(), {'Bran', 'Cara', 'Genlock'});

    await answer(tester, 'Bran', passes: false);
    await answer(tester, 'Cara', passes: true);
    expect(key('grimoire-cast-results-hallucination'), findsNothing);
    await answer(tester, 'Genlock', passes: false);
    expect(
      tester.widget<Text>(key('grimoire-cast-results-hallucination')).data,
      'Hallucination: test failed - Bran, Genlock; passed - Cara',
    );

    await tap(tester, key('close-grimoire'));
    expect(onMap('cast-results-hallucination'), findsOne);
    await tap(tester, onMap('cast-results-close-hallucination'));
    expect(onMap('cast-results-hallucination'), findsNothing);
  });

  testWidgets('a target of the grimoire who went out of reach stops the '
      'cast', (tester) async {
    await play(tester);
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-open-grimoire'));
    await tap(tester, key('spell_option_hallucination'));
    await tap(tester, key('grimoire-target-Bran'));
    await tap(tester, key('grimoire-target-Cara'));
    map.perform(
      MoveBattleMapToken(tokenId: 'Cara', to: const HexCell(29, 8)),
      by: gm,
    );
    await tester.pumpAndSettle();
    await tap(tester, key('grimoire-cast-hallucination'));
    expect(mana(), 60);

    await tap(tester, key('grimoire-target-Cara'));
    dice = success;
    await tap(tester, key('grimoire-cast-hallucination'));
    expect(mana(), 45);
    expect(asked(), {'Bran'});
  });

  group('a spell that stays in its place', () {
    void keepEffects() {
      final npcs = NpcRosterController();
      addTearDown(npcs.dispose);
      effects = SpellEffectsController(
        battleMap: map,
        npcs: npcs,
        heroes: heroes,
        tests: tests,
      );
    }

    testWidgets(
      'the cast of an Inferno asks nobody, and only the grimoire over '
      'the map leaves its damage to the zone',
      (tester) async {
        keepEffects();
        await play(tester, magic: 4, spellIds: const ['inferno', 'fireball']);
        await showSpell(tester, 'action-pick-area-inferno');
        expect(onMap('action-effect-roll-inferno'), findsOne);
        await tap(tester, onMap('actions-open-grimoire'));
        await tap(tester, key('spell_option_fireball'));
        expect(key('grimoire-effect-roll-fireball'), findsOne);
        await tap(tester, key('spell_option_inferno'));
        expect(key('grimoire-effect-roll-inferno'), findsNothing);
        await tap(tester, key('close-grimoire'));
        await pick(tester, 'inferno');
        await tapCell(tester, beside(2));
        await cast(tester);
        await tester.runAsync(pumpEventQueue);
        await tester.pumpAndSettle();

        expect(map.map.zones.single.spellId, 'inferno');
        expect(asked(), isEmpty);
        expect(dealt, isEmpty);
        expect(health(bran()), 20);
        expect(key('spell-turn-panel'), findsNothing);

        // Back on the sheet it is there, with the zone on the map.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(BattleMapBoard), findsNothing);
        await tap(tester, key('actions-open-grimoire'));
        await tap(tester, key('spell_option_inferno'));
        expect(key('grimoire-effect-roll-inferno'), findsOne);
      },
    );

    testWidgets('Grease is on the map with its name, and is set on fire and '
        'removed there', (tester) async {
      keepEffects();
      await play(tester, spellIds: const ['grease']);
      expect(onMap('zone-controls'), findsNothing);
      await pick(tester, 'grease');
      await tapCell(tester, beside(4));
      await cast(tester);
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();

      final zone = map.map.zones.single;
      expect((zone.spellId, zone.center), ('grease', beside(4)));
      expect(onMap('map-zone-${zone.castId}'), findsOne);
      expect(
        tester.widget<Text>(onMap('map-zone-label-${zone.castId}')).data,
        'Grease',
      );

      // The panel of the spells lies over the field.
      await tap(tester, onMap('ignite-zone-${zone.castId}'));
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
      expect(map.map.zones.single.isBurning, isTrue);
      expect(onMap('ignite-zone-${zone.castId}'), findsNothing);
      expect(key('spell-turn-panel'), findsOne);
      expect(find.text('What happens in the zones'), findsOne);

      await tap(tester, onMap('remove-zone-${zone.castId}'));
      expect(map.map.zones, isEmpty);
      expect(onMap('zone-controls'), findsNothing);
    });

    testWidgets('Glyph of Paralysis is placed from the grimoire, and other '
        'heroes do not see it', (tester) async {
      keepEffects();
      await play(tester, spellIds: const ['glyph_of_paralysis']);
      await tap(tester, onMap('map-actions-tab-major'));
      await tap(tester, onMap('actions-open-grimoire'));
      await tap(tester, key('grimoire-cast-glyph_of_paralysis'));
      expect(onMap('area-pick-bar'), findsOne);
      expect(mana(), 60);
      // Out of the two metres it reaches.
      await tapCell(tester, beside(-2));
      expect(canCast(tester), isFalse);
      await tapCell(tester, beside(-1));
      await cast(tester);
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();

      expect(mana(), 57);
      final zone = map.map.zones.single;
      expect(zone.center, beside(-1));
      expect(onMap('map-zone-${zone.castId}'), findsOne);
      expect(visibleZones(map.map, BattleMapActor.hero(branId)), isEmpty);
      expect(visibleZones(map.map, gm), [zone]);
    });

    testWidgets('a move to a hidden glyph before a fight is refused, and does '
        'not tell of it', (tester) async {
      await play(tester);
      // Of the Genlock, so Aria does not see it.
      final glyph = beside(4);
      map.perform(
        PutSpellZone(
          SpellZone(
            castId: 'hidden',
            spellId: 'glyph_of_paralysis',
            casterId: 'Genlock',
            casterKind: BattleMapTokenKind.npc,
            magic: 2,
            spellpower: 12,
            span: SpellEffectSpan.untilRemoved,
            center: glyph,
            radius: 2,
          ),
        ),
        by: gm,
      );
      await tester.pumpAndSettle();
      expect(onMap('map-zone-hidden'), findsNothing);

      final own = map.map.tokens.first;
      final field = tester.renderObject<RenderBox>(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.painter is BattleMapGridPainter,
        ),
      );
      Offset at(HexCell cell) => field.localToGlobal(HexLayout.centerOf(cell));
      final gesture = await tester.startGesture(at(own.cell));
      await gesture.moveBy(const Offset(0, 40));
      await gesture.moveTo(at(HexCell(glyph.column, glyph.row + 1)));
      await tester.pump();
      final way = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<BattleMapMovePainter>()
          .single;
      expect(
        way.stretches.map((stretch) => stretch.color),
        isNot(contains(AppColors.mapTooFar)),
      );
      await gesture.up();
      await tester.pumpAndSettle();

      expect(map.map.tokenById(own.id)!.cell, own.cell);
      expect(
        find.text('You cannot stand here before the fight begins'),
        findsOne,
      );
      expect(find.textContaining('Glyph'), findsNothing);
    });
  });

  group('casts that others may stop, and those that take spells off', () {
    late List<CastAsked> questions;

    void keepCasts() {
      final npcs = NpcRosterController();
      addTearDown(npcs.dispose);
      final kept = effects = SpellEffectsController(
        battleMap: map,
        npcs: npcs,
        heroes: heroes,
        tests: tests,
      );
      casts = SpellCastsController(
        battleMap: map,
        npcs: npcs,
        heroes: heroes,
        tests: tests,
        spellEffects: kept,
        rollHistory: history,
      );
      final table = GameTableController(
        rollHistory: history,
        repository: FakeGameTableRepository(),
      );
      addTearDown(table.dispose);
      final targets = DeviceTargetController(
        battleMap: map,
        npcs: npcs,
        heroById: heroes.byId,
        tests: tests,
        rollHistory: history,
        gameTable: table,
      );
      addTearDown(targets.dispose);
      questions = [];
      tests.castsAsked.listen(questions.add);
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
    }

    // A spell of the Genlock on the token, as another device has put it.
    Future<void> enchant(
      WidgetTester tester,
      String tokenId,
      String spellId, {
      String casterId = 'Genlock',
    }) async {
      map.perform(
        PutSpellEffects([
          SpellEffect(
            castId: 'other-$spellId',
            spellId: spellId,
            step: 0,
            casterId: casterId,
            targetId: tokenId,
            magic: 2,
            spellpower: 12,
            isResisted: false,
            span: SpellEffectSpan.encounter,
          ),
        ]),
        by: gm,
      );
      await settle(tester);
    }

    testWidgets('a cast waits for the one who may stop it, and is stopped', (
      tester,
    ) async {
      keepCasts();
      await play(tester);
      await enchant(tester, 'Genlock', 'mana_cleanse');
      await pick(tester, 'flame_blast');
      await tapCell(tester, beside(6));
      await cast(tester);
      await settle(tester);

      expect(mana(), 57);
      expect(asked(), isEmpty);
      await tester.pump(AwaitedActions.delay);
      expect(
        find.text('Flame Blast: waiting whether it is stopped (Genlock)'),
        findsWidgets,
      );
      expect(questions.single.cost, 3);

      tests.answerCast(questions.single.id, isStopped: true);
      await settle(tester);
      expect(asked(), isEmpty);
      expect(mana(), 57);
      expect(find.textContaining('waiting whether'), findsNothing);
      expect(
        history.entries.whereType<SpellNote>().single.kind,
        SpellNoteKind.stopped,
      );
      expect(history.records.last.isCancelled, isTrue);
    });

    testWidgets('a cast that is let be asks its targets for their tests', (
      tester,
    ) async {
      keepCasts();
      await play(tester);
      await enchant(tester, 'Genlock', 'mana_cleanse');
      await pick(tester, 'flame_blast');
      await tapCell(tester, beside(6));
      await cast(tester);
      await settle(tester);
      tests.answerCast(questions.single.id, isStopped: false);
      await settle(tester);

      expect(asked(), {'Bran', 'Cara', 'Genlock'});
      for (final name in ['Bran', 'Cara', 'Genlock']) {
        await answer(tester, name, passes: false);
      }
      await rollEffect(tester, 'flame_blast', const [5, 2]);
      expect(damageTo('Genlock'), greaterThan(0));
    });

    testWidgets('the panel asks whether to stop the cast of another', (
      tester,
    ) async {
      keepCasts();
      await play(tester);
      final ariaToken = map.map.heroToken(ariaId)!;
      await enchant(
        tester,
        ariaToken.id,
        'mana_cleanse',
        casterId: ariaToken.id,
      );
      expect(key('spell-casts-panel'), findsNothing);
      tests.askCast(
        CastAsked(
          id: 'ask',
          castId: 'cast',
          kind: CastStopKind.cleanse,
          mage: RollTarget(
            name: 'Aria',
            tokenId: ariaToken.id,
            characterId: ariaId,
          ),
          caster: const RollTarget(name: 'Genlock', tokenId: 'Genlock'),
          cost: 8,
          turnId: map.turnId,
        ),
      );
      await settle(tester);
      expect(find.text('Genlock spends 8 MP'), findsOne);

      await tap(tester, key('stop-cast-ask'));
      await settle(tester);
      expect(mana(), 52);
      expect(tests.castAnswerTo('ask'), isTrue);
      expect(key('spell-casts-panel'), findsNothing);
      expect(history.entries.whereType<ManaNote>().single.after, 52);
      await tap(tester, find.byTooltip('Roll history'));
      expect(find.textContaining('60 - 8 = 52'), findsOne);
    });

    testWidgets('the panel asks about two casts at once, each apart', (
      tester,
    ) async {
      keepCasts();
      await play(tester);
      final token = map.map.heroToken(ariaId)!;
      await enchant(tester, token.id, 'mana_cleanse', casterId: token.id);
      for (final (id, cost) in [('one', 8), ('two', 5)]) {
        tests.askCast(
          CastAsked(
            id: id,
            castId: 'cast $id',
            kind: CastStopKind.cleanse,
            mage: RollTarget(
              name: 'Aria',
              tokenId: token.id,
              characterId: ariaId,
            ),
            caster: const RollTarget(name: 'Genlock', tokenId: 'Genlock'),
            cost: cost,
            turnId: map.turnId,
          ),
        );
      }
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Genlock spends 8 MP'), findsOne);
      expect(find.text('Genlock spends 5 MP'), findsOne);

      await tap(tester, key('stop-cast-two'));
      await settle(tester);
      expect(
        (tests.castAnswerTo('one'), tests.castAnswerTo('two')),
        (null, true),
      );
      expect(mana(), 55);
      await tap(tester, key('let-cast-one'));
      await settle(tester);
      expect(tests.castAnswerTo('one'), isFalse);
      expect(mana(), 55);
      expect(key('spell-casts-panel'), findsNothing);
    });

    testWidgets(
      'Dispel Magic goes from the grimoire to the target of the map',
      (tester) async {
        keepCasts();
        await play(tester, spellIds: const ['dispel_magic']);
        await enchant(tester, 'Genlock', 'arcane_shield');
        final genlock = find.byWidgetPredicate(
          (widget) =>
              widget is BattleMapTokenView && widget.token.id == 'Genlock',
        );
        await tester.targetAt(tester.getCenter(genlock.first));
        await tap(tester, onMap('map-actions-tab-major'));
        await tap(tester, onMap('actions-open-grimoire'));
        expect(
          tester.widget<Text>(key('grimoire-map-target')).data,
          'Target: Genlock',
        );
        dice = const [6, 6, 6];
        await tap(tester, key('grimoire-cast-dispel_magic'));
        await settle(tester);
        expect(history.records.last.target?.tokenId, 'Genlock');
        expect(find.text('Arcane Shield on Genlock, test vs 12'), findsOne);
      },
    );

    testWidgets('Dispel Magic rolls for each spell in the panel', (
      tester,
    ) async {
      keepCasts();
      await play(tester, spellIds: const ['anti_magic_burst']);
      await enchant(tester, 'Bran', 'weakness');
      await pick(tester, 'anti_magic_burst');
      // Its target number is 20.
      dice = const [6, 6, 6];
      await tap(tester, onMap('area-pick-cast'));
      await settle(tester);
      expect(mana(), 40);
      expect(find.text('Weakness on Bran, test vs 12'), findsOne);

      // Magic 2.
      dice = const [3, 3, 4];
      await tap(
        tester,
        find
            .descendant(
              of: key('spell-casts-panel'),
              matching: find.byType(OutlinedButton),
            )
            .first,
      );
      await settle(tester);
      expect(map.map.effects, isEmpty);
      expect(key('spell-casts-panel'), findsNothing);
    });

    testWidgets('Spellbloom ends for stunt points in the turn of its mage', (
      tester,
    ) async {
      keepCasts();
      await play(tester, spellIds: const ['spellbloom']);
      final ariaToken = map.map.heroToken(ariaId)!;
      map
        ..perform(
          RollInitiative(
            tokenId: ariaToken.id,
            roll: InitiativeRoll(dice: const [6, 6, 6], modifier: 0),
          ),
          by: gm,
        )
        ..perform(const BeginEncounter(), by: gm)
        ..perform(
          PutSpellZone(
            SpellZone(
              castId: 'bloom',
              spellId: 'spellbloom',
              casterId: ariaToken.id,
              casterKind: BattleMapTokenKind.hero,
              magic: 2,
              spellpower: 12,
              span: SpellEffectSpan.rounds,
              rounds: 2,
              center: beside(4),
              radius: 4,
            ),
          ),
          by: gm,
        );
      await settle(tester);
      await tap(tester, onMap('dismiss-zone-bloom'));
      await settle(tester);

      expect(map.map.zones, isEmpty);
      expect(
        find.text('2 SP for spell stunts until the end of the turn'),
        findsOne,
      );
      await tap(tester, key('bloom-stunts-${ariaToken.id}'));
      expect(
        tester.widget<StuntsTable>(find.byType(StuntsTable)).stuntPoints,
        2,
      );
    });
  });
}
