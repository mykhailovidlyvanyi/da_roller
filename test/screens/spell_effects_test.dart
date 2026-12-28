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
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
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
    expect(CharacterStatusService.defence(bran()), before);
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
