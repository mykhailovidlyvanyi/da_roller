//test/controllers/encounter_turns_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/spent_action.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_target.dart';

import '../helpers/npcs.dart';

const _gm = BattleMapActor.gameMaster();

void main() {
  late BattleMapController map;
  late NpcRosterController npcs;
  late DeviceHeroes heroes;
  late RollHistoryController history;
  late EncounterTurnsController turns;
  late Character hero;
  late TurnRolls rolls;
  late String heroToken;
  late String npcToken;

  EncounterTurnsController newTurns() => EncounterTurnsController(
    battleMap: map,
    npcs: npcs,
    heroes: heroes,
    rollHistory: history,
  );

  setUp(() {
    map = BattleMapController();
    npcs = NpcRosterController()..addAll([sampleNpc()]);
    history = RollHistoryController();
    hero = Character(info: const CharacterInfo(name: 'Aria'));
    rolls = TurnRolls();
    heroes = DeviceHeroes()
      ..source = ((id) => id == hero.id ? hero : null)
      ..onChanged = ((changed) => hero = changed)
      ..turnRolls = ((_) => rolls);
    turns = newTurns();

    map
      ..perform(
        AddBattleMapToken(
          kind: BattleMapTokenKind.hero,
          sourceId: hero.id,
          name: 'Aria',
        ),
        by: BattleMapActor.hero(hero.id),
      )
      ..perform(
        AddBattleMapToken(
          kind: BattleMapTokenKind.npc,
          sourceId: npcs.npcs.single.id,
          name: 'Warden',
          maxHealth: 30,
        ),
        by: _gm,
      );
    heroToken = map.map.heroToken(hero.id)!.id;
    npcToken = map.map.tokens.last.id;
  });
  tearDown(() {
    turns.dispose();
    npcs.dispose();
    history.dispose();
    map.dispose();
  });

  void roll(String tokenId, int die) => map.perform(
    RollInitiative(
      tokenId: tokenId,
      roll: InitiativeRoll(dice: [die, die, die], modifier: 0),
    ),
    by: _gm,
  );
  void next() => map.perform(EndTurn(map.map.encounter!.turn), by: _gm);
  // The hero, then the NPC.
  void begin() {
    roll(heroToken, 5);
    roll(npcToken, 2);
    map.perform(const BeginEncounter(), by: _gm);
  }

  CharacterCombat npcCombat() =>
      npcs.copyOf(map.map.tokenById(npcToken)!)!.character.combat;

  test('gives the actions back to each one when their turn comes', () {
    begin();
    hero.combat.useAction(ActionCost.major);
    npcCombat().useAction(ActionCost.major);
    next();

    expect(hero.combat.majorActionsUsed, 1);
    expect(npcCombat().majorActionsUsed, 0);

    next();
    expect(map.map.encounter!.round, 2);
    expect(hero.combat.majorActionsUsed, 0);
  });

  test('ends the effects of the round for everyone', () {
    final kind = CombatEffectKind.values.firstWhere(
      (kind) => kind.duration == EffectDuration.round,
    );
    begin();
    next();
    npcCombat().addEffect(CombatEffect(kind));
    hero.combat.addEffect(CombatEffect(kind));
    expect(hero.combat.effects, isNotEmpty);

    next();
    expect(hero.combat.effects, isEmpty);
    expect(npcCombat().effects, isEmpty);
  });

  test('does not start a turn again after a step back', () {
    begin();
    hero.combat.useAction(ActionCost.major);
    next();
    map.perform(StepTurnBack(map.map.encounter!.turn), by: _gm);

    expect(map.map.currentToken!.id, heroToken);
    expect(hero.combat.majorActionsUsed, 1);
  });

  test('waits for the dice of the turn before', () async {
    begin();
    next();
    hero.combat.useAction(ActionCost.major);
    final release = turns.hold();
    next();
    expect(hero.combat.majorActionsUsed, 1);

    release();
    await pumpEventQueue();
    expect(hero.combat.majorActionsUsed, 0);
  });

  test('keeps the actions of a hero whose turn went on while the app was '
      'closed', () {
    begin();
    hero.combat.useAction(ActionCost.major);
    turns.dispose();
    turns = newTurns();
    roll(npcToken, 3);
    map.perform(SetInitiative(tokenId: npcToken, total: 4), by: _gm);

    expect(hero.combat.majorActionsUsed, 1);
  });

  test('ends the encounter of everyone', () {
    begin();
    expect(hero.combat.isInEncounter, isTrue);
    expect(npcCombat().isInEncounter, isTrue);

    map.perform(const EndEncounter(), by: _gm);
    expect(hero.combat.isInEncounter, isFalse);
    expect(npcCombat().isInEncounter, isFalse);
  });

  test('gives back what an attack without an answer took when the encounter '
      'ends', () async {
    begin();
    hero.combat.currentMana = 10;
    final before = hero.combat.copyWith();
    hero.combat.currentMana = 7;
    const attack = DiceRoll(type: DiceRollType.attack, diceCount: 3);
    final result = DiceRollResult(roll: attack, diceResults: const [1, 2, 3]);
    rolls.attacks.add(
      TurnAttack.asked(
        id: 'a1',
        key: 'sword',
        target: RollTarget(tokenId: npcToken, name: 'Warden'),
        spent: SpentAction(
          result: result,
          before: before,
          after: hero.combat.copyWith(),
          turnNumber: rolls.turnNumber,
          roundsPassed: rolls.roundsPassed,
          actionsMade: rolls.actionsMade,
          testsMade: rolls.testsMade,
        ),
      ),
    );
    final cancelled = <String>[];
    turns.cancelledRolls.listen(cancelled.add);

    map.perform(const EndEncounter(), by: _gm);
    expect(hero.combat.currentMana, 10);
    expect(rolls.attacks.awaited, isEmpty);
    expect(cancelled, [result.id]);
  });

  test('tells a character how the fight stands for them', () {
    SharedTurnStage? stage() => turns.turnOf(heroToken, by: _gm).stage;

    expect(turns.turnOf(null, by: _gm).stage, SharedTurnStage.away);
    expect(stage(), SharedTurnStage.toRoll);
    roll(heroToken, 5);
    expect(stage(), SharedTurnStage.gathering);
    roll(npcToken, 2);
    map.perform(const BeginEncounter(), by: _gm);
    expect(stage(), SharedTurnStage.own);

    hero.combat.useAction(ActionCost.major);
    turns
        .turnOf(heroToken, by: BattleMapActor.hero(hero.id))
        .onEnd!
        .ask(confirm: () async => false, onFailed: () {});
    expect(stage(), SharedTurnStage.waiting);
    expect(turns.turnOf(heroToken, by: _gm).currentName, 'Warden');
  });

  group('A finished roll', () {
    DiceRollResult result(DiceRollSubject subject, {DiceReroll? reroll}) =>
        DiceRollResult(
          roll: DiceRoll(
            type: DiceRollType.attribute,
            diceCount: 3,
            modifier: 4,
            extraModifier: 2,
            subject: subject,
            reroll: reroll,
          ),
          diceResults: const [2, 3, 6],
        );
    void report(DiceRollResult result) =>
        turns.reportRoll(result, tokenId: heroToken, by: _gm);

    test('of the button or of the Initiative focus is the initiative', () {
      report(result(const AttributeRollSubject('dexterity')));
      expect(map.map.encounter, isNull);

      report(
        result(
          const FocusRollSubject(
            attributeName: 'dexterity',
            focusId: 'dexterity_initiative',
          ),
        ),
      );
      final roll = map.map.encounter!.combatantOf(heroToken)!.roll;
      expect(roll.total, 17);
      expect((roll.dragonDie, roll.focusBonus, roll.dexterity), (6, 2, 4));
      expect(hero.combat.isInEncounter, isTrue);
    });

    test('counts once, unless it is a reroll', () {
      report(result(const InitiativeRollSubject()));
      map.perform(SetInitiative(tokenId: heroToken, total: 9), by: _gm);
      report(result(const InitiativeRollSubject()));
      expect(map.map.encounter!.combatants.single.total, 9);

      report(
        result(
          const InitiativeRollSubject(),
          reroll: (talentId: 'quick_reflexes'),
        ),
      );
      expect(map.map.encounter!.combatants.single.total, 17);
    });
  });
}
