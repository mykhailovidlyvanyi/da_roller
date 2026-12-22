//test/screens/npc_copies_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';

import '../helpers/npcs.dart';

// Two copies of one NPC on the battle map, each with its own turn.
void main() {
  late NpcRosterController roster;
  late BattleMapController map;
  late RollHistoryController history;
  late TargetTestsController tests;

  setUp(() {
    roster = NpcRosterController()..addAll([sampleNpc()]);
    map = BattleMapController();
    history = RollHistoryController();
    tests = TargetTestsController();
  });
  tearDown(() {
    tests.dispose();
    history.dispose();
    map.dispose();
    roster.dispose();
  });

  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // Opens the screen with the two copies the game master adds on the map.
  Future<(BattleMapToken, BattleMapToken)> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The bars of the status card on the map never stand still.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: roster,
          rollHistory: history,
          battleMap: map,
          targetTests: tests,
          diceRoller: (roll) async => [2, 3, 4].take(roll.diceCount).toList(),
        ),
      ),
    );
    expect(key('npc-copy-template'), findsNothing);

    await tap(tester, find.byTooltip('Battle map'));
    await tap(tester, find.byTooltip('Add to the map: Warden'));
    await tap(tester, find.byTooltip('Add to the map: Warden'));
    await tap(tester, find.byType(BackButton));

    final [first, second] = map.map.tokens;
    return (first, second);
  }

  CharacterCombat combatOf(BattleMapToken token) =>
      roster.copyOf(map.map.tokenById(token.id)!)!.character.combat;

  testWidgets('a copy opened on the sheet takes its own turn', (tester) async {
    final (first, second) = await pump(tester);

    await tap(tester, key('npc-copy-${second.id}'));
    await tap(tester, find.text('Roll initiative'));
    expect(history.records.single.characterName, 'GM (Warden 2)');
    await tap(tester, key('action-perform-defend'));

    expect(combatOf(second).majorActionsUsed, 1);
    expect(combatOf(second).effects.single.kind, CombatEffectKind.defend);
    expect(key('actions-used-major'), findsOne);

    for (final other in [first.id, 'template']) {
      await tap(tester, key('npc-copy-$other'));
      expect(key('actions-used-major'), findsNothing);
    }
    expect(combatOf(first).isInEncounter, isFalse);
    expect(roster.selected!.character.combat.isInEncounter, isFalse);
    expect(roster.selected!.character.combat.effects, isEmpty);
  });

  testWidgets('the sheet and the map open the same copy', (tester) async {
    final (first, second) = await pump(tester);
    bool isOpen(String id) =>
        tester.widget<ChoiceChip>(key('npc-copy-$id')).selected;
    List<String> rollers() => [
      for (final view in tester.widgetList<BattleMapTokenView>(
        find.byType(BattleMapTokenView),
      ))
        if (view.mark == BattleMapTokenMark.roller) view.token.id,
    ];

    await tap(tester, key('npc-copy-${second.id}'));
    await tap(tester, find.byTooltip('Battle map'));
    expect(rollers().toSet(), {second.id});

    await tap(tester, find.widgetWithText(ListTile, 'Warden').last);
    await tap(tester, find.text('Select'));
    expect(rollers().toSet(), {first.id});
    await tap(tester, find.byType(BackButton));
    expect(isOpen(first.id), isTrue);

    // Another NPC acts for no copy of this one.
    roster.addAll([Npc(isSaved: true).withName('Ogre')]);
    await tester.pumpAndSettle();
    roster.select(0);
    await tester.pumpAndSettle();
    expect(isOpen('template'), isTrue);
  });

  testWidgets('a test of a copy counts and ends its own effects', (
    tester,
  ) async {
    final (first, second) = await pump(tester);
    for (final token in [first, second]) {
      final npc = roster.copyOf(token)!;
      npc.character.combat.addEffect(
        const CombatEffect(CombatEffectKind.stayAware),
      );
      roster.updateCopy(token.id, npc);
    }
    final id = tests.request(
      initiator: const TestParty(
        characterId: 'aria',
        name: 'Aria',
        tokenId: 'aria',
      ),
      target: TestParty(name: second.label, tokenId: second.id),
      focusIds: const ['willpower_morale'],
      difficulty: const TestAgainst(10),
      source: const SpellTestSource('lightning'),
    );
    await tester.pumpAndSettle();

    await tap(tester, key('npc-test-roll-$id-target-willpower_morale'));

    expect(tests.outcomeOf(id), isA<TestWon>());
    expect(combatOf(second).effects, isEmpty);
    expect(combatOf(first).effects, hasLength(1));
  });

  testWidgets('the Health of a copy on the sheet is that of its token', (
    tester,
  ) async {
    final (first, second) = await pump(tester);
    map.perform(
      SetBattleMapTokenHealth(tokenId: second.id, health: 0, maxHealth: 60),
      by: const BattleMapActor.gameMaster(),
    );
    await tester.pumpAndSettle();

    expect(key('dying_rounds_card'), findsNothing);
    await tap(tester, key('npc-copy-${second.id}'));
    expect(key('dying_rounds_card'), findsOne);
    expect(combatOf(first).currentHealth, 60);
  });
}
