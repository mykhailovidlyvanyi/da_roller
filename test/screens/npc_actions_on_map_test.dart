//test/screens/npc_actions_on_map_test.dart

import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/services/target_stats_service.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/battle_map_view.dart';
import 'package:da_roller/widgets/character/weapons/expert_strike_picker.dart';
import 'package:da_roller/widgets/character/weapons/ranged_weapons_section.dart';
import 'package:da_roller/widgets/dm/npc_tests_panel.dart';

import '../helpers/npcs.dart';
import '../helpers/talents.dart';
import '../helpers/token_taps.dart';
import '../repositories/fake_battle_map_table.dart';

// The game master acts with copies of an NPC on the battle map as a player
// does with a hero.
void main() {
  const gameMaster = BattleMapActor.gameMaster();

  late NpcRosterController roster;
  late BattleMapController map;
  late RollHistoryController history;
  late TargetTestsController tests;
  SpellCastsController? casts;
  late List<DamageDealt> dealt;
  late List<int> dice;

  // The dice land when it completes, or at once when null.
  Future<void>? rolling;
  late Character aria;

  setUp(() {
    final warden = sampleNpc();
    roster = NpcRosterController()
      ..addAll([
        warden.copyWith(
          character: warden.character.copyWith(
            spellIds: const [
              'lightning',
              'levitate',
              'chain_lightning',
              'fireball',
            ],
          ),
        ),
      ]);
    map = BattleMapController();
    history = RollHistoryController();
    tests = TargetTestsController();
    dealt = [];
    tests.damageDealt.listen(dealt.add);
    dice = [6, 5, 6];
    rolling = null;
    aria = Character(
      info: const CharacterInfo(name: 'Aria', characterClassId: 'mage'),
      combat: CharacterCombat(maxHealth: 30, currentHealth: 30),
    );

    void add(String id, HexCell cell, {bool isHero = false}) => map
      ..perform(
        AddBattleMapToken(
          tokenId: id,
          kind: isHero ? BattleMapTokenKind.hero : BattleMapTokenKind.npc,
          sourceId: isHero ? aria.id : roster.npcs.single.id,
          name: isHero ? 'Aria' : 'Warden',
          health: isHero ? null : 60,
          maxHealth: isHero ? null : 60,
        ),
        by: gameMaster,
      )
      ..perform(
        MoveBattleMapToken(tokenId: id, to: cell),
        by: gameMaster,
      );

    // In a row, each next to the one before.
    add('w1', const HexCell(12, 8));
    add('aria', const HexCell(13, 8), isHero: true);
    add('w2', const HexCell(11, 8));
  });
  tearDown(() {
    tests.dispose();
    history.dispose();
    map.dispose();
    roster.dispose();
  });

  Finder onMap(String key) => find.descendant(
    of: find.byType(BattleMapBoard),
    matching: find.byKey(ValueKey(key)),
  );

  Finder token(String id) => find.descendant(
    of: find.byType(BattleMapView),
    matching: find.byWidgetPredicate(
      (widget) => widget is BattleMapTokenView && widget.token.id == id,
    ),
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> target(WidgetTester tester, String id) =>
      tester.targetAt(tester.getCenter(token(id)));

  Future<void> activate(WidgetTester tester, String id) =>
      tester.activateAt(tester.getCenter(token(id)));

  // The map with the list hidden and the first Warden acting, in their turn.
  // The screen of the game master with its map, nobody chosen yet.
  Future<void> openScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: roster,
          rollHistory: history,
          battleMap: map,
          targetTests: tests,
          spellCasts: casts,
          heroById: (id) => id == aria.id ? aria : null,
          diceRoller: (roll) async {
            if (rolling case final rolling?) await rolling;
            return dice.take(roll.diceCount).toList();
          },
        ),
      ),
    );
    await tap(tester, find.byTooltip('Battle map'));
    await tap(tester, find.byTooltip('Hide the list of NPCs and characters'));
  }

  Future<void> openMap(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The bars of the status card never stand still.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await openScreen(tester);
    expect(onMap('map-actions-tab-major'), findsNothing);

    await activate(tester, 'w1');
    await tap(tester, onMap('roll-initiative'));
  }

  CharacterCombat combatOf(String id) =>
      roster.copyOf(map.map.tokenById(id)!)!.character.combat;

  testWidgets('the panel asks whether an NPC stops a cast, and it pays', (
    tester,
  ) async {
    final heroes = DeviceHeroes();
    final effects = SpellEffectsController(
      battleMap: map,
      npcs: roster,
      heroes: heroes,
      tests: tests,
    );
    addTearDown(effects.dispose);
    final kept = casts = SpellCastsController(
      battleMap: map,
      npcs: roster,
      heroes: heroes,
      tests: tests,
      spellEffects: effects,
      rollHistory: history,
    );
    addTearDown(() {
      kept.dispose();
      casts = null;
    });
    await openMap(tester);
    map.perform(
      PutSpellEffects([
        const SpellEffect(
          castId: 'cleanse',
          spellId: 'mana_cleanse',
          step: 0,
          casterId: 'w2',
          targetId: 'w2',
          magic: 6,
          spellpower: 16,
          isResisted: false,
          span: SpellEffectSpan.encounter,
        ),
      ]),
      by: gameMaster,
    );
    final before = combatOf('w2').availableMana;
    tests.askCast(
      CastAsked(
        id: 'ask',
        castId: 'cast',
        kind: CastStopKind.cleanse,
        mage: const RollTarget(name: 'Warden 2', tokenId: 'w2'),
        caster: RollTarget(name: 'Aria', tokenId: 'aria', characterId: aria.id),
        cost: 4,
        turnId: map.turnId,
      ),
    );
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(find.text('Aria spends 4 MP'), findsOne);

    await tap(tester, find.byKey(const ValueKey('stop-cast-ask')));
    expect(combatOf('w2').availableMana, before - 4);
    expect(tests.castAnswerTo('ask'), isTrue);
    expect(find.text('Aria spends 4 MP'), findsNothing);
  });

  testWidgets('an attack hits the Defence of a hero and its damage goes to '
      'their sheet', (tester) async {
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));

    final attack = history.records.last;
    expect(attack.characterName, 'GM (Warden)');
    expect(attack.target?.characterId, aria.id);
    expect(attack.targetNumber, TargetStatsService.ofHero(aria).defence);
    expect(combatOf('w1').majorActionsUsed, 1);
    expect(combatOf('w2').isInEncounter, isFalse);

    await tap(tester, onMap('action-damage-melee_attack'));
    expect(dealt.single.target.characterId, aria.id);
    expect(dealt.single.damage, history.records.last.total);
  });

  testWidgets('the damage of a copy waits while another one acts, and takes '
      'the Health of its target alone', (tester) async {
    await openMap(tester);
    await target(tester, 'w2');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));

    await activate(tester, 'w2');
    expect(onMap('roll-initiative'), findsOneWidget);
    expect(roster.turnRollsOf('w2').attacks.isEmpty, isTrue);

    await activate(tester, 'w1');
    await tap(tester, onMap('action-damage-melee_attack'));

    final note = history.entries.whereType<HealthNote>().single;
    expect(note.name, 'Warden 2');
    expect(note.after, lessThan(60));
    expect(map.map.tokenById('w2')!.health, note.after);
    expect(map.map.tokenById('w1')!.health, 60);
    expect(dealt, isEmpty);
  });

  // A greatsword, whose damage Two-Handed Style (Master) lets reroll.
  void giveGreatsword() {
    final npc = roster.npcs.single;
    final greatsword = EquipmentCatalog.meleeWeapons.firstWhere(
      (weapon) => weapon.catalogId == 'greatsword',
    );
    roster.update(
      npc.copyWith(
        character: npc.character.copyWith(
          talents: talentUpTo('two_handed_style', TalentLevel.master),
          inventory: npc.character.inventory.copyWith(
            meleeWeapons: [greatsword],
          ),
          equipment: CharacterEquipment(
            equippedMeleeWeaponId: greatsword.id,
            equippedArmorId: npc.character.equipment.equippedArmorId,
          ),
        ),
      ),
    );
  }

  final reroll = find.byTooltip(RegExp('^You can reroll. The second'));

  testWidgets('a reroll of damage replaces the first one, though it took the '
      'last Health of its target and another copy acts by then', (
    tester,
  ) async {
    giveGreatsword();
    await openMap(tester);
    map.perform(
      const SetBattleMapTokenHealth(tokenId: 'w2', health: 5, maxHealth: 60),
      by: gameMaster,
    );
    await tester.pumpAndSettle();
    await target(tester, 'w2');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));
    await tap(tester, onMap('action-damage-melee_attack'));
    expect(map.map.tokenById('w2')!.health, 0);

    await activate(tester, 'w2');
    // A little more than the armour takes.
    dice = [2, 2, 2];
    await tap(tester, reroll);

    final note = history.entries.whereType<HealthNote>().last;
    final lost = note.damage - note.armor;
    expect(lost, inInclusiveRange(1, 4));
    expect((note.name, note.before, note.after), ('Warden 2', 5, 5 - lost));
    expect(map.map.tokenById('w2')!.health, 5 - lost);
    expect(map.map.tokenById('w1')!.health, 60);
    expect(history.records.last.characterName, 'GM (Warden)');
  });

  testWidgets('two hits with one weapon each deal their damage to their own '
      'target', (tester) async {
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));
    await tap(tester, onMap('map-actions-tab-major'));
    await target(tester, 'w2');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));
    final tooltip = find.byTooltip(
      RegExp(r'^Roll damage against Aria\. Attacks waiting .*: 2'),
    );
    expect(tooltip, findsOneWidget);

    await tap(tester, onMap('action-damage-melee_attack'));
    expect(dealt.single.target.characterId, aria.id);
    expect(map.map.tokenById('w2')!.health, 60);
    expect(tooltip, findsNothing);

    await tap(tester, onMap('action-damage-melee_attack'));
    expect(dealt, hasLength(1));
    final health = map.map.tokenById('w2')!.health;
    expect(health, lessThan(60));

    // Both are dealt, so one more roll takes nothing.
    await tap(tester, onMap('action-damage-melee_attack'));
    expect(dealt, hasLength(1));
    expect(map.map.tokenById('w2')!.health, health);
  });

  testWidgets('damage skips a hit on a hero who left the map', (tester) async {
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));
    await tap(tester, onMap('map-actions-tab-major'));
    await target(tester, 'w2');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));

    map.perform(const RemoveBattleMapToken('aria'), by: gameMaster);
    await tester.pumpAndSettle();
    await tap(tester, onMap('action-damage-melee_attack'));

    expect(dealt, isEmpty);
    expect(map.map.tokenById('w2')!.health, lessThan(60));
  });

  testWidgets('a reroll of damage to a hero tells which damage it replaces', (
    tester,
  ) async {
    giveGreatsword();
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('action-attack-melee_attack'));
    await tap(tester, onMap('action-damage-melee_attack'));
    dice = [1, 1, 1];
    await tap(tester, reroll);

    expect(dealt, hasLength(2));
    expect(dealt.last.replacesId, dealt.first.id);
    expect(dealt.last.damage, history.records.last.total);
    expect(dealt.last.damage, lessThan(dealt.first.damage));
  });

  testWidgets('a spell asks a hero for the test, and a new turn keeps it', (
    tester,
  ) async {
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    await tap(tester, onMap('action-cast-lightning'));

    final request = tests.awaitingRollOf(aria.id).single;
    expect(request.initiator, const TestParty(name: 'Warden', tokenId: 'w1'));
    expect(onMap('target-test-waiting-${request.id}'), findsOneWidget);
    expect(combatOf('w1').currentMana, lessThan(20));
    expect(combatOf('w2').currentMana, 20);

    await tap(tester, onMap('new-turn'));
    expect(tests.awaitingRollOf(aria.id).single.id, request.id);
  });

  testWidgets('a test asked by a copy goes when it leaves the map', (
    tester,
  ) async {
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    await tap(tester, onMap('action-cast-lightning'));
    expect(tests.awaitingRollOf(aria.id), hasLength(1));

    map.perform(const RemoveBattleMapToken('w1'), by: gameMaster);
    await tester.pumpAndSettle();

    expect(tests.awaitingRollOf(aria.id), isEmpty);
    expect(onMap('map-actions-tab-major'), findsNothing);
  });

  // Opens the spells of the copy that acts and casts [spellId].
  Future<void> cast(WidgetTester tester, String spellId) async {
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    final button = onMap('action-cast-$spellId');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tap(tester, button);
  }

  testWidgets('an opposed spell on another copy is rolled for both', (
    tester,
  ) async {
    await openMap(tester);
    await target(tester, 'w2');
    await cast(tester, 'levitate');
    expect(tester.takeException(), isNull);

    final id = tests.askedByNpcs.single.id;
    Finder rollOf(TestSide side) => find.byWidgetPredicate(
      (widget) => switch (widget.key) {
        ValueKey(:final String value) => value.startsWith(
          'npc-test-roll-$id-${side.name}-',
        ),
        _ => false,
      },
    );

    await tap(tester, rollOf(TestSide.target).first);
    expect(rollOf(TestSide.target), findsNothing);
    dice = [6, 6, 6];
    await tap(tester, rollOf(TestSide.initiator).first);

    expect(tests.outcomeOf(id), const TestWon(TestSide.initiator));
    expect(tester.takeException(), isNull);
  });

  testWidgets('an opposed spell of an NPC who rolls initiative before their '
      'side of the test comes to nothing with the encounter', (tester) async {
    await openMap(tester);
    await activate(tester, 'w2');
    await target(tester, 'w1');
    await cast(tester, 'levitate');
    final castId = roster.turnRollsOf('w2').casts['levitate']!.rollId;
    final id = tests.askedByNpcs.single.id;
    await tap(
      tester,
      find
          .byWidgetPredicate(
            (widget) => switch (widget.key) {
              ValueKey(:final String value) => value.startsWith(
                'npc-test-roll-$id-target-',
              ),
              _ => false,
            },
          )
          .first,
    );
    final cancelled = <String>[];
    tests.rollsCancelled.listen((event) => cancelled.add(event.rollId));

    await tap(tester, onMap('roll-initiative'));
    expect(tests.requestById(id), isNotNull);
    await tap(tester, onMap('end-encounter'));
    expect(cancelled, [castId]);
    expect(tests.requestById(id), isNull);
  });

  testWidgets('an area spell of a copy asks a hero and the NPCs in it, the '
      'caster among them', (tester) async {
    await openMap(tester);
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    final button = onMap('action-pick-area-fireball');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tap(tester, button);
    // Neither the target nor the active token changes.
    await tap(tester, token('aria'));
    await tap(tester, onMap('area-pick-cast'));
    // 11 and the strain of the armour.
    expect(combatOf('w1').currentMana, 4);
    expect(
      {for (final request in tests.askedByNpcs) request.target.tokenId},
      {'w1', 'w2', 'aria'},
    );

    for (final request in tests.askedByNpcs) {
      tests.submitRoll(
        request.id,
        TestSide.target,
        TestRoll(
          record: history.records.last,
          attributeValue: 0,
          focusBonus: 0,
        ),
      );
    }
    await tester.pumpAndSettle();
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    final roll = onMap('action-effect-roll-fireball');
    await tester.ensureVisible(roll);
    await tester.pumpAndSettle();
    await tap(tester, roll);

    final total = history.records.last.total;
    expect(total, 6 + 5 + 6 + 6);
    expect(dealt.single.target.characterId, aria.id);
    expect(dealt.single.damage, total);
    // Less the armour.
    final health = map.map.tokenById('w1')!.health!;
    expect(health, allOf(greaterThan(60 - total), lessThan(60)));
    expect(map.map.tokenById('w2')!.health, health);
  });

  testWidgets('a new turn of a copy gives up the area it was picking', (
    tester,
  ) async {
    await openMap(tester);
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    final button = onMap('action-pick-area-fireball');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tap(tester, button);
    await tap(tester, token('w2'));
    expect(onMap('area-pick-bar'), findsOne);

    await tap(tester, onMap('new-turn'));
    expect(onMap('area-pick-bar'), findsNothing);
  });

  testWidgets('a custom attack spell with no range hits the target', (
    tester,
  ) async {
    await openMap(tester);
    await target(tester, 'w2');
    await cast(tester, 'custom_ember_lash');
    await tap(tester, onMap('action-effect-roll-custom_ember_lash'));

    expect(history.records.last.target?.tokenId, 'w2');
    expect(map.map.tokenById('w2')!.health, lessThan(60));
  });

  testWidgets('the picked targets go quietly after their caster left the map', (
    tester,
  ) async {
    // Enough for the spell and one more target.
    roster.update(
      roster.npcs.single.withHealthAndMana(maxHealth: 60, maxMana: 60),
    );
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    final pick = onMap('action-pick-secondary-chain_lightning');
    await tester.ensureVisible(pick);
    await tester.pumpAndSettle();
    await tap(tester, pick);
    await tap(tester, token('w2'));
    expect(roster.turnRollsOf('w1').spellSteps['chain_lightning'], 1);

    map.perform(const RemoveBattleMapToken('w1'), by: gameMaster);
    await tester.pumpAndSettle();
    map.perform(const RemoveBattleMapToken('w2'), by: gameMaster);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(roster.turnRollsOf('w1').spellSteps['chain_lightning'], 0);
  });

  testWidgets('the sheets keep the NPC that rolls open until the dice land', (
    tester,
  ) async {
    final wardenId = roster.npcs.single.id;
    roster
      ..addAll([sampleNpc().withName('Ogre')])
      ..select(0);
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    final landed = Completer<void>();
    rolling = landed.future;
    await tap(tester, onMap('action-attack-melee_attack'));
    await tap(tester, find.byType(BackButton));

    await tap(tester, find.widgetWithText(InputChip, 'Ogre'));
    await tap(tester, find.byTooltip('Add NPC'));
    await tap(tester, find.byTooltip('Delete NPC').first);
    expect(find.byType(AlertDialog), findsNothing);
    expect(roster.npcs, hasLength(2));
    expect(roster.selected!.id, wardenId);

    landed.complete();
    await tester.pumpAndSettle();
    expect(combatOf('w1').majorActionsUsed, 1);
    expect(roster.turnRollsOf('w1').attacks.isEmpty, isFalse);

    await tap(tester, find.widgetWithText(InputChip, 'Ogre'));
    expect(roster.selected!.name, 'Ogre');
  });

  testWidgets('the picking of more targets ends when the first one leaves the '
      'map', (tester) async {
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    final pick = onMap('action-pick-secondary-chain_lightning');
    await tester.ensureVisible(pick);
    await tester.pumpAndSettle();
    await tap(tester, pick);

    map.perform(const RemoveBattleMapToken('aria'), by: gameMaster);
    await tester.pumpAndSettle();
    await target(tester, 'w2');

    expect(
      tester.widget<BattleMapView>(find.byType(BattleMapView)).targetTokenId,
      'w2',
    );
  });

  testWidgets('another target chosen while the dice roll does not change who '
      'the cast is on', (tester) async {
    roster.update(
      roster.npcs.single.withHealthAndMana(maxHealth: 60, maxMana: 60),
    );
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    final pick = onMap('action-pick-secondary-chain_lightning');
    await tester.ensureVisible(pick);
    await tester.pumpAndSettle();
    await tap(tester, pick);
    await tap(tester, token('w2'));
    await tap(tester, pick);

    final landed = Completer<void>();
    rolling = landed.future;
    await tap(tester, onMap('action-cast-chain_lightning'));
    await target(tester, 'w2');
    landed.complete();
    await tester.pumpAndSettle();

    expect([
      for (final request in tests.askedByNpcs) request.target.tokenId,
    ], unorderedEquals([map.map.heroToken(aria.id)!.id, 'w2']));
  });

  testWidgets('the trade of Expert Strike stays while another copy acts', (
    tester,
  ) async {
    final npc = roster.npcs.single.withClass('warrior');
    roster.update(
      npc.copyWith(
        customSpells: const [],
        character: npc.character.copyWith(level: 9, spellIds: const []),
      ),
    );
    // The font of the tests is too wide for the rows of the sheet.
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openMap(tester);

    // The trade is on the sheet, which shows the copy chosen on the map.
    Future<int> tradeOf(String id) async {
      await activate(tester, id);
      await tap(tester, find.byType(BackButton));
      final picker = find.byType(ExpertStrikePicker).first;
      await tester.ensureVisible(picker);
      await tester.pumpAndSettle();
      return tester.widget<ExpertStrikePicker>(picker).value;
    }

    Future<void> backToMap() => tap(tester, find.byTooltip('Battle map'));

    expect(await tradeOf('w1'), 0);
    await tap(tester, find.byKey(const ValueKey('expert-strike-damage')).first);
    await backToMap();
    expect(await tradeOf('w2'), 0);
    await backToMap();
    expect(await tradeOf('w1'), 1);
  });

  testWidgets('the turn of a copy starts where it did after the screen was '
      'closed', (tester) async {
    HexCell turnStart() =>
        tester.widget<BattleMapView>(find.byType(BattleMapView)).turnStart!;

    await openMap(tester);
    final start = map.map.tokenById('w1')!.cell;
    const moved = HexCell(12, 10);
    map.perform(
      const MoveBattleMapToken(tokenId: 'w1', to: moved),
      by: gameMaster,
    );
    await tester.pumpAndSettle();
    expect(turnStart(), start);

    await tester.pumpWidget(const SizedBox());
    await openScreen(tester);
    await activate(tester, 'w1');
    expect(turnStart(), start);

    await tap(tester, onMap('new-turn'));
    expect(turnStart(), moved);
  });

  testWidgets('a talent of magic makes the spells of the catalog cheaper', (
    tester,
  ) async {
    roster.update(
      roster.npcs.single.withTalent('primal_magic', TalentLevel.expert),
    );
    await openMap(tester);
    await target(tester, 'aria');
    await cast(tester, 'lightning');

    final cost = findSpellById('lightning')!.manaCost;
    final strain = roster.npcs.single.character.armorStrain;
    expect(combatOf('w1').currentMana, 20 - (cost - 1) - strain);
  });

  testWidgets('the weapons of the sheet add the same bonuses as its actions', (
    tester,
  ) async {
    final axe = EquipmentCatalog.rangedWeapons.firstWhere(
      (weapon) => weapon.catalogId == 'throwing_axe',
    );
    final npc = roster.npcs.single.withTalent(
      'thrown_weapon_style',
      TalentLevel.novice,
    );
    roster.update(
      npc.copyWith(
        customSpells: const [],
        character: npc.character.copyWith(
          spellIds: const [],
          inventory: CharacterInventory(rangedWeapons: [axe]),
          equipment: CharacterEquipment(equippedThrownWeaponId: axe.id),
        ),
      ),
    );
    // The font of the tests is too wide for the rows of the sheet.
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openScreen(tester);
    await tap(tester, find.byType(BackButton));

    Future<int> attack(Finder button) async {
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tap(tester, button);
      return history.records.last.totalModifier;
    }

    final fromWeapons = await attack(
      find.descendant(
        of: find.byType(RangedWeaponsSection),
        matching: find.byIcon(Icons.sports_martial_arts),
      ),
    );
    final fromActions = await attack(
      find.byKey(const ValueKey('action-attack-ranged_attack')).first,
    );

    // Strength 5 and the talent.
    expect(fromWeapons, 5 + axe.attackBonus + 1);
    expect(fromActions, fromWeapons);
  });

  testWidgets('only the moves of the copy that acts cost it metres', (
    tester,
  ) async {
    await openMap(tester);

    Future<void> dragDown(String id) async {
      final gesture = await tester.startGesture(tester.getCenter(token(id)));
      for (var step = 0; step < 10; step++) {
        await gesture.moveBy(const Offset(0, 12));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    final before = map.map.tokenById('w2')!.cell;
    await dragDown('w2');
    expect(map.map.tokenById('w2')!.cell, isNot(before));
    expect(combatOf('w1').minorActionsUsed, 0);
    expect(combatOf('w2').isInEncounter, isFalse);

    await dragDown('w1');
    expect(combatOf('w1').minorActionsUsed, 1);
  });

  testWidgets('a move that comes back late costs the copy that made it', (
    tester,
  ) async {
    final exchange = FakeBattleMapTable().join('gm');
    map.connect(exchange);
    await openMap(tester);

    Future<void> dragDown(String id) async {
      final gesture = await tester.startGesture(tester.getCenter(token(id)));
      for (var step = 0; step < 10; step++) {
        await gesture.moveBy(const Offset(0, 12));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    exchange.hold();
    await dragDown('w1');
    expect(combatOf('w1').minorActionsUsed, 0);
    await activate(tester, 'w2');

    exchange.release();
    await tester.pumpAndSettle();
    expect(combatOf('w1').minorActionsUsed, 1);
    expect(combatOf('w2').minorActionsUsed, 0);
  });

  testWidgets('a move that comes back in the next turn costs it nothing', (
    tester,
  ) async {
    final exchange = FakeBattleMapTable().join('gm');
    map.connect(exchange);
    await openMap(tester);

    exchange.hold();
    final gesture = await tester.startGesture(tester.getCenter(token('w1')));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, 12));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    roster.turnRollsOf('w1').startTurn();

    exchange.release();
    await tester.pumpAndSettle();
    expect(combatOf('w1').minorActionsUsed, 0);
  });

  testWidgets('lights the reach of the actions around the copy that acts', (
    tester,
  ) async {
    await openMap(tester);
    await tap(tester, onMap('map-actions-tab-major'));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(onMap('action-melee_attack')));
    await tester.pumpAndSettle();

    HexCell litAround() {
      final paint = tester.widget<CustomPaint>(onMap('map-reach'));
      return (paint.painter! as BattleMapReachPainter).hero;
    }

    expect(litAround(), map.map.tokenById('w1')!.cell);

    // The mouse is still over the action, now of the other copy.
    await activate(tester, 'w2');
    expect(litAround(), map.map.tokenById('w2')!.cell);
  });

  testWidgets('no other copy takes over while the dice roll', (tester) async {
    await openMap(tester);
    await target(tester, 'aria');
    await tap(tester, onMap('map-actions-tab-major'));

    final landed = Completer<void>();
    rolling = landed.future;
    await tap(tester, onMap('action-attack-melee_attack'));
    await activate(tester, 'w2');
    expect(onMap('status-w1'), findsOneWidget);

    landed.complete();
    await tester.pumpAndSettle();
    expect(combatOf('w1').majorActionsUsed, 1);
    await activate(tester, 'w2');
    expect(onMap('status-w2'), findsOneWidget);
  });

  testWidgets('the grimoire opens over the map and casts on no one, and '
      'Back closes it alone', (tester) async {
    await openMap(tester);
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-open-grimoire'));

    final panel = find.byKey(const ValueKey('grimoire-panel'));
    expect(panel.hitTestable(), findsOneWidget);

    final mana = combatOf('w1').currentMana!;
    await tap(tester, find.byKey(const ValueKey('spell_option_lightning')));
    await tap(tester, find.byKey(const ValueKey('grimoire-cast-lightning')));
    expect(combatOf('w1').currentMana, lessThan(mana));
    expect(history.records.whereType<RollRecord>().last.target, isNull);
    expect(panel, findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(find.byType(BattleMapBoard).hitTestable(), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(BattleMapBoard), findsNothing);
    expect(panel, findsNothing);
  });

  testWidgets('the grimoire over the map casts on the target of the map, while '
      'the spell reaches it', (tester) async {
    Finder key(String name) => find.byKey(ValueKey(name));
    bool canCast() =>
        tester
            .widget<OutlinedButton>(key('grimoire-cast-lightning'))
            .onPressed !=
        null;

    await openMap(tester);
    await target(tester, 'w2');
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-open-grimoire'));
    await tap(tester, key('spell_option_lightning'));
    expect(
      tester.widget<Text>(key('grimoire-map-target')).data,
      'Target: Warden 2',
    );

    // It goes away and comes back while the grimoire is open.
    void moveTarget(HexCell cell) => map.perform(
      MoveBattleMapToken(tokenId: 'w2', to: cell),
      by: gameMaster,
    );
    moveTarget(const HexCell(29, 8));
    await tester.pumpAndSettle();
    expect(canCast(), isFalse);
    expect(
      tester.widget<Text>(key('grimoire-cast-note')).data,
      contains('Warden 2'),
    );
    moveTarget(const HexCell(11, 8));
    await tester.pumpAndSettle();
    expect(canCast(), isTrue);

    await tap(tester, key('grimoire-cast-lightning'));
    expect(history.records.whereType<RollRecord>().last.target?.tokenId, 'w2');
    expect(tests.involving('w2'), hasLength(1));
  });

  testWidgets('a waiting test leaves the buttons of the grimoire over the map '
      'free', (tester) async {
    await openMap(tester);
    await target(tester, 'w2');
    await cast(tester, 'levitate');
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();

    final open = onMap('actions-open-grimoire');
    await tester.ensureVisible(open);
    await tester.pumpAndSettle();
    await tap(tester, open);

    expect(find.byType(NpcTestsPanel).hitTestable(), findsOneWidget);
    final castButton = find.byKey(const ValueKey('grimoire-cast-lightning'));
    await tap(tester, find.byKey(const ValueKey('spell_option_lightning')));
    expect(castButton.hitTestable(), findsOneWidget);

    await tap(tester, find.byKey(const ValueKey('close-grimoire')));
    expect(find.byKey(const ValueKey('grimoire-panel')), findsNothing);
    // Back at the top, over the map again.
    expect(tester.getTopLeft(find.byType(NpcTestsPanel)).dy, lessThan(100));
  });

  group('a Warden that heals', () {
    setUp(() {
      final npc = roster.npcs.single;
      roster.update(
        npc.copyWith(
          character: npc.character.copyWith(
            spellIds: const ['heal', 'regeneration'],
          ),
        ),
      );
    });

    Future<void> heal(WidgetTester tester, {String button = 'cast'}) async {
      await tap(tester, onMap('map-actions-tab-major'));
      await tap(tester, onMap('actions-spells'));
      dice = [6, 5, 4];
      await tap(tester, onMap('action-$button-heal'));
      dice = [5];
      await tap(tester, onMap('action-effect-roll-heal'));
    }

    int healthOf(String id) => map.map.tokenById(id)!.health!;
    void hurt(String id, int health) => map.perform(
      SetBattleMapTokenHealth(tokenId: id, health: health, maxHealth: 60),
      by: gameMaster,
    );

    testWidgets('gives Health to another copy with none left, not to '
        'itself', (tester) async {
      hurt('w1', 20);
      hurt('w2', 0);
      await openMap(tester);
      await target(tester, 'w2');
      await heal(tester);
      expect((healthOf('w1'), healthOf('w2')), (20, 5));
      expect(roster.npcs.single.character.combat.currentHealth, 60);
    });

    testWidgets('gives Health to itself, whoever the target is', (
      tester,
    ) async {
      hurt('w1', 20);
      hurt('w2', 20);
      await openMap(tester);
      await target(tester, 'w2');
      await heal(tester, button: 'cast-self');
      expect((healthOf('w1'), healthOf('w2')), (25, 20));
    });

    testWidgets('sends the Health of a hero to their sheet', (tester) async {
      final given = <HealthGiven>[];
      tests.healthGiven.listen(given.add);
      await openMap(tester);
      await target(tester, 'aria');
      await heal(tester);
      expect(given.single.target.characterId, aria.id);
      expect(given.single.amount, 5);
      expect(aria.combat.currentHealth, 30);
    });

    testWidgets('casts Regeneration from the grimoire on the copy in '
        'touch', (tester) async {
      hurt('w2', 10);
      await openMap(tester);
      await tap(tester, onMap('map-actions-tab-major'));
      await tap(tester, onMap('actions-open-grimoire'));
      Finder key(String name) => find.byKey(ValueKey(name));
      await tap(tester, key('spell_option_regeneration'));
      await tap(tester, key('grimoire-target-w2'));
      dice = [6, 5, 4];
      await tap(tester, key('grimoire-cast-regeneration'));
      dice = [1, 2, 3];
      await tap(tester, key('grimoire-effect-roll-regeneration'));
      // 6 + 6 of Magic.
      expect(healthOf('w2'), 22);
    });

    testWidgets('offers the target of the map in the grimoire first', (
      tester,
    ) async {
      await openMap(tester);
      await target(tester, 'w2');
      await tap(tester, onMap('map-actions-tab-major'));
      await tap(tester, onMap('actions-open-grimoire'));
      Finder key(String name) => find.byKey(ValueKey(name));
      await tap(tester, key('spell_option_regeneration'));
      bool isPicked(String id) =>
          tester.widget<ChoiceChip>(key('grimoire-target-$id')).selected;
      expect((isPicked('w2'), isPicked('aria')), (true, false));

      await tap(tester, key('grimoire-target-aria'));
      expect((isPicked('w2'), isPicked('aria')), (false, true));
      await tap(tester, key('grimoire-target-aria'));
      expect((isPicked('w2'), isPicked('aria')), (false, false));
    });
  });
}
