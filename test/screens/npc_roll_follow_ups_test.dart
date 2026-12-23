//test/screens/npc_roll_follow_ups_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';

import '../helpers/npcs.dart';
import '../helpers/talents.dart';

// Magic mishaps, rerolls and talent reminders of two copies of one NPC: they
// are those of the copy that rolled.
void main() {
  const gameMaster = BattleMapActor.gameMaster();

  late NpcRosterController roster;
  late BattleMapController map;
  late RollHistoryController history;

  // What the rolls land on, in order.
  late List<List<int>> dice;

  setUp(() {
    final warden = sampleNpc();
    roster = NpcRosterController()
      ..addAll([
        warden.copyWith(
          character: warden.character.copyWith(
            spellIds: const ['grease'],
            talents: [
              ...talentUpTo('spirit_magic', TalentLevel.master),
              ...talentUpTo('contacts', TalentLevel.novice),
            ],
          ),
        ),
      ]);
    map = BattleMapController();
    history = RollHistoryController();
    for (final id in ['w1', 'w2']) {
      map.perform(
        AddBattleMapToken(
          tokenId: id,
          kind: BattleMapTokenKind.npc,
          sourceId: roster.npcs.single.id,
          name: 'Warden',
          health: 60,
          maxHealth: 60,
        ),
        by: gameMaster,
      );
    }
  });
  tearDown(() {
    history.dispose();
    map.dispose();
    roster.dispose();
  });

  Finder key(String value) => find.byKey(ValueKey(value));
  final panel = key('magic-mishap-panel');
  final reroll = find.byTooltip(RegExp('^You can reroll. The second'));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // The sheet of the second copy.
  Future<void> open(WidgetTester tester, List<List<int>> rolls) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    dice = [...rolls];
    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: roster,
          rollHistory: history,
          battleMap: map,
          diceRoller: (_) async => dice.removeAt(0),
        ),
      ),
    );
    await tap(tester, key('npc-copy-w2'));
  }

  Future<void> castGrease(WidgetTester tester) async {
    await tap(tester, key('actions-spells'));
    await tap(tester, key('action-cast-grease'));
  }

  CharacterCombat combatOf(String id) =>
      roster.copyOf(map.map.tokenById(id)!)!.character.combat;

  // The other copy and the NPC new copies start from.
  void expectOthersUntouched() {
    for (final combat in [
      combatOf('w1'),
      roster.npcs.single.character.combat,
    ]) {
      expect(combat.currentMana, 20);
      expect(combat.currentHealth, 60);
      expect(combat.isProne, isFalse);
    }
  }

  testWidgets('a mishap dims the screen, and only the copy that cast falls', (
    tester,
  ) async {
    await open(tester, [
      [1, 1, 1],
      [6, 6, 6],
    ]);
    await castGrease(tester);

    expect(panel, findsOne);
    expect(key('magic-mishap-badge'), findsOne);
    await tester.tap(find.byTooltip('Battle map'), warnIfMissed: false);
    await tester.tap(key('npc-copy-w1'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(CharacterSheet), findsOne);
    expect(tester.widget<ChoiceChip>(key('npc-copy-w2')).selected, isTrue);

    await tap(tester, key('magic-mishap-self-discipline'));
    expect(history.records.last.characterName, 'GM (Warden 2)');
    final mana = combatOf('w2').currentMana!;
    await tap(tester, key('magic-mishap-fall'));

    expect(panel, findsNothing);
    expect(key('magic-mishap-overlay'), findsNothing);
    expect(combatOf('w2').isProne, isTrue);
    expect(combatOf('w2').currentMana, mana);
    expectOthersUntouched();
  });

  testWidgets('paying to stay standing takes the Mana of the copy that cast', (
    tester,
  ) async {
    await open(tester, [
      [1, 1, 1],
      [6, 6, 6],
    ]);
    await castGrease(tester);
    await tap(tester, key('magic-mishap-self-discipline'));
    final mana = combatOf('w2').currentMana!;
    // The armour strain of the cast may leave less than the 7 it costs.
    expect(mana, greaterThanOrEqualTo(7));
    await tap(tester, key('magic-mishap-avoid-fall'));

    expect(combatOf('w2').currentMana, mana - 7);
    expect(combatOf('w2').isProne, isFalse);
    expectOthersUntouched();
  });

  testWidgets('Mana Burn takes the Health of the copy that cast, another one '
      'open or not', (tester) async {
    await open(tester, [
      [1, 1, 1],
      [1, 1, 2],
    ]);
    await castGrease(tester);
    await tap(tester, key('magic-mishap-self-discipline'));
    expect(key('magic-mishap-effect-manaBurn'), findsOne);

    tester.widget<ChoiceChip>(key('npc-copy-w1')).onSelected!(true);
    await tester.pumpAndSettle();
    await tap(tester, key('magic-mishap-lose-health'));

    // Twice the 7 Mana of the spell.
    expect(map.map.tokenById('w2')!.health, 46);
    expect(map.map.tokenById('w1')!.health, 60);
    expectOthersUntouched();
  });

  testWidgets('a copy that casts on the battle map falls there', (
    tester,
  ) async {
    // The bars of the status card never stand still.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    Finder onMap(String value) =>
        find.descendant(of: find.byType(BattleMapBoard), matching: key(value));

    await open(tester, [
      [3, 4, 5],
      [1, 1, 1],
      [6, 6, 6],
    ]);
    await tap(tester, find.byTooltip('Battle map'));
    await tap(tester, find.byTooltip('Hide the list of NPCs and characters'));
    await tap(tester, onMap('roll-initiative'));
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
    await tap(tester, onMap('action-cast-grease'));

    expect(key('magic-mishap-self-discipline').hitTestable(), findsOne);
    expect(find.byType(BackButton).hitTestable(), findsNothing);
    await tap(tester, key('magic-mishap-self-discipline'));
    await tap(tester, key('magic-mishap-fall'));

    expect(panel, findsNothing);
    expect(find.byType(BackButton).hitTestable(), findsOne);
    expect(combatOf('w2').isProne, isTrue);
    expectOthersUntouched();
  });

  testWidgets('a mishap goes with the token of the mage', (tester) async {
    await open(tester, [
      [1, 1, 1],
    ]);
    await castGrease(tester);
    expect(panel, findsOne);

    map.perform(const RemoveBattleMapToken('w2'), by: gameMaster);
    await tester.pumpAndSettle();

    expect(panel, findsNothing);
    expect(key('magic-mishap-overlay'), findsNothing);
    expectOthersUntouched();
  });

  testWidgets('a reroll of rest is of the copy that rested, another one open '
      'or not', (tester) async {
    await open(tester, [
      [5],
      [2],
    ]);
    final npc = roster.copyOf(map.map.tokenById('w2')!)!;
    npc.character.combat.currentMana = 0;
    roster.updateCopy('w2', npc);
    await tester.pumpAndSettle();

    await tap(tester, key('recovery_mana_hour'));
    final restored = combatOf('w2').currentMana!;
    await tap(tester, key('npc-copy-w1'));
    await tap(tester, reroll);

    expect(reroll, findsNothing);
    expect(history.records.last.characterName, 'GM (Warden 2)');
    expect(history.records.last.reroll?.talentId, 'spirit_magic');
    expect(combatOf('w2').currentMana, restored - 3);
    expectOthersUntouched();
  });

  testWidgets('reminds of a talent of the NPC until it is put away', (
    tester,
  ) async {
    await open(tester, [
      [3, 3, 5],
    ]);
    tester
        .widget<CharacterSheet>(find.byType(CharacterSheet))
        .onRoll(
          const DiceRoll(
            type: DiceRollType.attribute,
            diceCount: 3,
            subject: AttributeRollSubject('COMMUNICATION'),
          ),
        );
    await tester.pumpAndSettle();

    expect(key('talent-reminder'), findsOne);
    await tap(tester, find.byTooltip('Dismiss reminder'));
    expect(key('talent-reminder'), findsNothing);
  });
}
