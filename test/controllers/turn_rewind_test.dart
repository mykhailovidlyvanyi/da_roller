//test/controllers/turn_rewind_test.dart

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/battle_map_exchange.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/npcs.dart';
import '../repositories/fake_battle_map_table.dart';

const _gm = BattleMapActor.gameMaster();

const _attack = AttackRolled(
  attackId: 'a1',
  target: RollTarget(tokenId: 'warden', name: 'Warden'),
  total: 12,
  isMelee: true,
);

// What this device tells the others of its tests.
class _TestTable implements TargetTestExchange {
  final sent = <TargetTestEvent>[];

  @override
  Stream<TargetTestEvent> get events => const Stream.empty();

  @override
  Stream<void> get gaps => const Stream.empty();

  @override
  Future<void> send(TargetTestEvent event) async => sent.add(event);

  @override
  Future<void> close() async {}
}

RollRecord _record(String id) => RollRecord(
  id: id,
  characterId: 'aria',
  characterName: 'Aria',
  origin: RollOrigin.local,
  diceResults: const [1, 2, 3],
  totalModifier: 0,
);

void main() {
  late BattleMapController map;
  late NpcRosterController npcs;
  late RollHistoryController history;
  late TargetTestsController tests;
  late EncounterTurnsController turns;
  late Map<String, Character> characters;
  late Map<String, TurnRolls> rolls;
  late Character aria;
  late Character bran;
  late int failures;

  Character ariaNow() => characters[aria.id]!;
  CharacterCombat combat() => ariaNow().combat;
  int arrows() => ariaNow().inventory.ammunitionStorage.stacks.single.quantity;

  void add(String id, {Character? hero}) => map.perform(
    AddBattleMapToken(
      tokenId: id,
      kind: hero == null ? BattleMapTokenKind.npc : BattleMapTokenKind.hero,
      sourceId: hero?.id ?? npcs.npcs.single.id,
      name: hero?.info.name ?? 'Warden',
      health: hero == null ? 30 : null,
      maxHealth: hero == null ? 30 : null,
    ),
    by: _gm,
  );
  void roll(String tokenId, int die) => map.perform(
    RollInitiative(
      tokenId: tokenId,
      roll: InitiativeRoll(dice: [die, die, die], modifier: 0),
    ),
    by: _gm,
  );
  void next() => map.perform(EndTurn(map.map.encounter!.turn), by: _gm);
  void rewind() => turns.rewindOf(by: _gm)!.ask(() => failures++);

  setUp(() {
    failures = 0;
    map = BattleMapController();
    npcs = NpcRosterController()..addAll([sampleNpc()]);
    history = RollHistoryController();
    tests = TargetTestsController();
    aria = Character(
      status: CharacterStatus.completed,
      info: const CharacterInfo(name: 'Aria'),
      combat: CharacterCombat(maxMana: 20, currentMana: 20),
      inventory: CharacterInventory(
        ammunitionStorage: AmmunitionStorage(
          stacks: [
            AmmunitionStack(ammunition: EquipmentCatalog.arrows, quantity: 10),
          ],
        ),
      ),
    );
    bran = Character(
      status: CharacterStatus.completed,
      info: const CharacterInfo(name: 'Bran'),
    );
    characters = {aria.id: aria, bran.id: bran};
    rolls = {};
    turns = EncounterTurnsController(
      battleMap: map,
      npcs: npcs,
      heroes: DeviceHeroes()
        ..source = ((id) => characters[id])
        ..everyone = (() => [...characters.values])
        ..onChanged = ((hero) => characters[hero.id] = hero)
        ..turnRolls = ((id) => rolls.putIfAbsent(id, TurnRolls.new)),
      rollHistory: history,
      tests: tests,
    );

    add('aria', hero: aria);
    add('bran', hero: bran);
    add('warden');
    // Aria, Bran, the Warden.
    roll('aria', 5);
    roll('bran', 4);
    roll('warden', 2);
    map.perform(const BeginEncounter(), by: _gm);
  });
  tearDown(() {
    turns.dispose();
    tests.dispose();
    npcs.dispose();
    history.dispose();
    map.dispose();
  });

  // A turn of Aria that changes all it can, on her and on the others.
  void act() {
    combat()
      ..useAction(ActionCost.major)
      ..payMeters(8, ActionCost.minor)
      ..spendMana(5)
      ..bonusHealth = 4
      ..unloadWeapon('crossbow')
      ..isProne = true
      ..addEffect(const CombatEffect(CombatEffectKind.allOutAttack))
      ..addSpell(const ActiveSpell(spellId: 'rock_armor', roundsLeft: 3));
    final stack = ariaNow().inventory.ammunitionStorage.stacks.single;
    characters[aria.id] = ariaNow().copyWith(
      equipment: ariaNow().equipment.copyWith(isBowInHands: true),
      inventory: ariaNow().inventory.copyWith(
        ammunitionStorage: AmmunitionStorage(
          stacks: [
            AmmunitionStack(
              id: stack.id,
              ammunition: stack.ammunition,
              quantity: stack.quantity - 1,
            ),
          ],
        ),
      ),
    );
    rolls[aria.id]!.attacks.add(
      TurnAttack(key: 'sword', target: null, isHit: true),
    );
    characters[bran.id]!.combat.takeDamage(7);
    map
      ..perform(
        const MoveBattleMapToken(tokenId: 'aria', to: HexCell(9, 9)),
        by: _gm,
      )
      ..perform(
        const ChangeBattleMapTokenHealth(tokenId: 'warden', change: -12),
        by: _gm,
      );
  }

  test('brings back all that a turn changed, as often as it is asked', () {
    final start = map.map;
    final turnNumber = rolls[aria.id]!.turnNumber;

    for (var time = 1; time <= 2; time++) {
      act();
      rewind();

      expect(combat().majorActionsUsed, 0);
      expect(combat().metersLeft, 0);
      expect(combat().currentMana, 20);
      expect(combat().bonusHealth, 0);
      expect(combat().unloadedWeaponIds, isEmpty);
      expect(combat().isProne, isFalse);
      expect(combat().effects, isEmpty);
      expect(combat().spells, isEmpty);
      expect(ariaNow().equipment.isBowInHands, isFalse);
      expect(arrows(), 10);
      expect(rolls[aria.id]!.attacks.isEmpty, isTrue);
      // A walk of the turn taken back comes too late.
      expect(rolls[aria.id]!.turnNumber, turnNumber + time);
      expect(characters[bran.id]!.combat.currentHealth, 30);
      expect(map.map.tokens, unorderedEquals(start.tokens));
      expect(map.map.currentToken!.id, 'aria');
      expect(combat().isInEncounter, isTrue);
    }
  });

  test('does not pass a round of the spells twice', () {
    combat().addSpell(const ActiveSpell(spellId: 'rock_armor', roundsLeft: 5));
    next();
    next();
    next();
    expect(combat().spells.single.roundsLeft, 4);

    combat().useAction(ActionCost.major);
    rewind();
    expect(combat().spells.single.roundsLeft, 4);
    expect(combat().majorActionsUsed, 0);
  });

  test('leaves the turns before as they were', () {
    act();
    next();
    characters[bran.id]!.combat.useAction(ActionCost.major);
    rewind();

    expect(map.map.currentToken!.id, 'bran');
    expect(characters[bran.id]!.combat.majorActionsUsed, 0);
    expect(characters[bran.id]!.combat.currentHealth, 23);
    expect(combat().currentMana, 15);
    expect(map.map.tokenById('aria')!.cell, const HexCell(9, 9));
  });

  test('brings back an NPC with its token removed in the turn', () {
    next();
    npcs.updateCopy('warden', () {
      final npc = npcs.copyOf(map.map.tokenById('warden')!)!;
      npc.character.combat.bonusHealth = 3;
      return npc;
    }());
    map.perform(const RemoveBattleMapToken('warden'), by: _gm);
    rewind();

    final token = map.map.tokenById('warden')!;
    expect(token.health, 30);
    expect(npcs.copyOf(token)!.character.combat.bonusHealth, 0);
    expect(map.map.turnOrder.map((one) => one.token.id), [
      'aria',
      'bran',
      'warden',
    ]);
  });

  test('takes the initiative order back, with one who has just come', () {
    final cara = Character(
      status: CharacterStatus.completed,
      info: const CharacterInfo(name: 'Cara'),
    );
    characters[cara.id] = cara;
    map.perform(const SeizeInitiative('warden'), by: _gm);
    add('cara', hero: cara);
    roll('cara', 6);
    expect(cara.combat.isInEncounter, isTrue);
    rewind();

    expect(map.map.turnOrder.map((one) => one.token.id), [
      'aria',
      'bran',
      'warden',
    ]);
    expect(characters[cara.id]!.combat.isInEncounter, isFalse);

    add('cara', hero: cara);
    roll('cara', 6);
    expect(characters[cara.id]!.combat.isInEncounter, isTrue);
  });

  test('marks what was rolled in the turn, and closes its tests', () {
    history.add(_record('r1'));
    next();
    history
      ..add(_record('r2'))
      ..add(
        const HealthNote(
          name: 'Bran',
          before: 30,
          damage: 7,
          armor: 0,
          after: 23,
        ),
      );
    var rewinds = 0;
    turns.turnsRewound.listen((_) => rewinds++);
    rewind();
    history.add(_record('r3'));

    expect(
      [for (final entry in history.entries) entry.isRewound],
      [false, true, true, false],
    );
    expect(history.isRewound('r2'), isTrue);
    expect(rewinds, 1);
  });

  String askAria() => tests.request(
    initiator: const TestParty(name: 'Warden', tokenId: 'warden'),
    target: TestParty(characterId: aria.id, name: 'Aria', tokenId: 'aria'),
    focusIds: const ['willpower_self_discipline'],
    difficulty: const TestAgainst(12),
    source: const SpellTestSource('horror'),
  );

  void rollTest(String id, int die) => tests.submitRoll(
    id,
    TestSide.target,
    TestRoll(
      record: RollRecord(
        id: 'roll of $id',
        characterId: aria.id,
        characterName: 'Aria',
        origin: RollOrigin.local,
        diceResults: [die, die, die],
        totalModifier: 0,
      ),
      attributeValue: 0,
      focusBonus: 0,
    ),
  );

  test('closes the tests asked for in the turn', () async {
    next();
    askAria();
    await pumpEventQueue();
    expect(tests.awaitingRollOf(aria.id), hasLength(1));

    rewind();
    expect(tests.awaitingRollOf(aria.id), isEmpty);
  });

  test('brings back those who are not on the map, and values set by hand', () {
    final cara = Character(
      status: CharacterStatus.completed,
      info: const CharacterInfo(name: 'Cara'),
      combat: CharacterCombat(maxMana: 20, currentMana: 20),
    );
    characters[cara.id] = cara;
    next();

    // Hurt before she comes to the map, and on it.
    cara.combat.takeDamage(4);
    add('cara', hero: cara);
    roll('cara', 6);
    characters[cara.id]!.combat
      ..takeDamage(5)
      ..spendMana(5)
      ..maxMana = 40
      ..maxHealth = 50
      ..setCustomValue(CombatStat.speed, -2);
    // The NPC itself, which its copies share the values with, and a copy.
    final npc = npcs.npcs.single;
    npc.character.combat
      ..takeDamage(3)
      ..setCustomValue(CombatStat.defence, 5);
    npcs.update(npc.copyWith(defenseOverride: () => 25));
    rewind();

    final back = characters[cara.id]!.combat;
    expect((back.currentHealth, back.maxHealth), (30, 30));
    expect((back.currentMana, back.maxMana), (20, 20));
    expect(back.customValues, isEmpty);
    expect(back.isInEncounter, isFalse);
    final npcBack = npcs.npcs.single;
    expect(
      npcBack.character.combat.currentHealth,
      sampleNpc().character.combat.currentHealth,
    );
    expect(npcBack.defenseOverride, sampleNpc().defenseOverride);
    final copy = npcs.copyOf(map.map.tokenById('warden')!)!;
    expect(copy.character.combat.customValue(CombatStat.defence), 0);
  });

  test('leaves out an NPC deleted in the turn', () {
    npcs.remove(npcs.npcs.single.id);
    map.perform(
      RemoveNpcFromBattleMap(map.map.tokenById('warden')!.sourceId),
      by: _gm,
    );
    map.perform(
      const MoveBattleMapToken(tokenId: 'aria', to: HexCell(9, 9)),
      by: _gm,
    );
    rewind();

    expect(map.map.tokenById('warden'), isNull);
    expect(map.map.turnOrder.map((one) => one.token.id), ['aria', 'bran']);
  });

  group('the end of a turn', () {
    DiceRollResult result() => DiceRollResult(
      roll: const DiceRoll(type: DiceRollType.attack, diceCount: 3),
      diceResults: const [4, 4, 4],
    );

    String askBy(Character caster, String tokenId, Character target) =>
        tests.request(
          initiator: TestParty(
            characterId: caster.id,
            name: caster.info.name,
            tokenId: tokenId,
          ),
          target: TestParty(
            characterId: target.id,
            name: target.info.name,
            tokenId: target.info.name.toLowerCase(),
          ),
          focusIds: const ['willpower_self_discipline'],
          difficulty: const TestAgainst(12),
          source: const SpellTestSource('sleep'),
        );

    test('drops an attack without an answer, and gives nothing back', () {
      final attack = result();
      combat().spendMana(5);
      rolls[aria.id]!.attacks.add(
        TurnAttack.asked(
          id: 'a1',
          key: 'sword',
          target: _attack.target,
          result: attack,
        ),
      );
      tests.askAttack(_attack);
      final dropped = <String>[];
      turns.cancelledRolls.listen(dropped.add);
      next();

      expect(rolls[aria.id]!.attacks.isEmpty, isTrue);
      expect(dropped, [attack.id]);
      expect(combat().currentMana, 15);
      // The answer comes too late.
      tests.answerAttack('a1', true);
      expect(tests.answerTo('a1'), isNull);
    });

    test('drops an attack made before the fight when it begins', () {
      map.perform(const EndEncounter(), by: _gm);
      final attack = result();
      rolls[aria.id]!.attacks.add(
        TurnAttack.asked(
          id: 'a1',
          key: 'sword',
          target: _attack.target,
          result: attack,
        ),
      );
      tests.askAttack(_attack);
      final dropped = <String>[];
      turns.cancelledRolls.listen(dropped.add);
      roll('aria', 5);
      roll('bran', 4);
      roll('warden', 2);
      expect(rolls[aria.id]!.attacks.awaited, hasLength(1));

      map.perform(const BeginEncounter(), by: _gm);
      expect(rolls[aria.id]!.attacks.awaited, isEmpty);
      expect(dropped, [attack.id]);
    });

    test('leaves nothing of before the fight ready for its damage', () async {
      map.perform(const EndEncounter(), by: _gm);
      roll('bran', 5);
      roll('aria', 4);
      final id = askBy(aria, 'aria', bran);
      await pumpEventQueue();
      rollTest(id, 6);
      await pumpEventQueue();
      rolls[aria.id]!
        ..spellStages['sleep'] = EffectRollStage.ready
        ..attacks.add(TurnAttack(key: 'sword', target: null, isHit: true));

      map.perform(const BeginEncounter(), by: _gm);
      expect(map.map.currentToken!.id, 'bran');
      expect(rolls[aria.id]!.spellStages, isEmpty);
      expect(rolls[aria.id]!.attacks.isEmpty, isTrue);
    });

    for (final (name, end) in [
      ('the end of the fight', [const EndEncounter()]),
      ('the clearing of the map', [const ClearBattleMap()]),
      (
        'the end of the fight without their token',
        [const RemoveBattleMapToken('cara'), const EndEncounter()],
      ),
    ]) {
      test('$name drops what one without initiative waits for', () async {
        final cara = Character(
          status: CharacterStatus.completed,
          info: const CharacterInfo(name: 'Cara'),
        );
        characters[cara.id] = cara;
        add('cara', hero: cara);
        final attack = result();
        final cast = result();
        final testId = askBy(cara, 'cara', bran);
        await pumpEventQueue();
        rolls.putIfAbsent(cara.id, TurnRolls.new)
          ..attacks.add(
            TurnAttack.asked(
              id: 'a1',
              key: 'sword',
              target: _attack.target,
              result: attack,
            ),
          )
          ..casts['sleep'] = (rollId: cast.id, testIds: [testId]);
        cara.combat.addSpell(
          ActiveSpell(spellId: 'sleep', roundsLeft: 3, castId: cast.id),
        );
        tests.askAttack(_attack);
        final dropped = <String>[];
        turns.cancelledRolls.listen(dropped.add);

        for (final action in end) {
          map.perform(action, by: _gm);
        }
        await pumpEventQueue();
        expect(dropped, unorderedEquals([attack.id, cast.id]));
        expect(rolls[cara.id]!.attacks.awaited, isEmpty);
        expect(rolls[cara.id]!.casts, isEmpty);
        expect(characters[cara.id]!.combat.spells, isEmpty);
        expect(tests.awaitingRollOf(bran.id), isEmpty);
        tests.answerAttack('a1', true);
        expect(tests.answerTo('a1'), isNull);
      });
    }

    test('leaves no hit of one without initiative ready when the fight '
        'ends', () {
      final cara = Character(
        status: CharacterStatus.completed,
        info: const CharacterInfo(name: 'Cara'),
      );
      characters[cara.id] = cara;
      add('cara', hero: cara);
      rolls
          .putIfAbsent(cara.id, TurnRolls.new)
          .attacks
          .add(TurnAttack(key: 'sword', target: null, isHit: true));

      map.perform(const EndEncounter(), by: _gm);
      expect(rolls[cara.id]!.attacks.isEmpty, isTrue);
    });

    test('drops a cast of before the fight whose caster has not rolled, though '
        'they are the first', () async {
      map.perform(const EndEncounter(), by: _gm);
      roll('aria', 5);
      roll('bran', 4);
      final cast = result();
      final id = tests.request(
        initiator: TestParty(
          characterId: aria.id,
          name: 'Aria',
          tokenId: 'aria',
        ),
        target: TestParty(characterId: bran.id, name: 'Bran', tokenId: 'bran'),
        focusIds: const ['strength_might'],
        difficulty: const TestOpposed(['magic_primal']),
        source: const SpellTestSource('levitate'),
      );
      await pumpEventQueue();
      rollTest(id, 3);
      await pumpEventQueue();
      expect(tests.requestById(id), isNotNull);
      rolls[aria.id]!.casts['levitate'] = (rollId: cast.id, testIds: [id]);
      combat().addSpell(
        ActiveSpell(spellId: 'levitate', roundsLeft: 3, castId: cast.id),
      );
      final dropped = <String>[];
      turns.cancelledRolls.listen(dropped.add);

      map.perform(const BeginEncounter(), by: _gm);
      expect(map.map.currentToken!.id, 'aria');
      expect(dropped, [cast.id]);
      expect(combat().spells, isEmpty);
    });

    test('keeps a cast one of whose targets has rolled when the fight '
        'ends', () async {
      final cara = Character(
        status: CharacterStatus.completed,
        info: const CharacterInfo(name: 'Cara'),
      );
      final first = askBy(aria, 'aria', bran);
      final second = askBy(aria, 'aria', cara);
      await pumpEventQueue();
      rollTest(second, 1);
      await pumpEventQueue();
      rolls[aria.id]!.casts['sleep'] = (
        rollId: result().id,
        testIds: [first, second],
      );
      final dropped = <String>[];
      turns.cancelledRolls.listen(dropped.add);

      map.perform(const EndEncounter(), by: _gm);
      await pumpEventQueue();
      expect(dropped, isEmpty);
      expect(tests.awaitingRollOf(bran.id), isEmpty);
    });

    test('drops a cast nobody has rolled against', () async {
      final cast = result();
      final testId = askBy(aria, 'aria', bran);
      await pumpEventQueue();
      rolls[aria.id]!
        ..casts['sleep'] = (rollId: cast.id, testIds: [testId])
        ..spellStages['sleep'] = EffectRollStage.ready;
      combat().addSpell(
        ActiveSpell(spellId: 'sleep', roundsLeft: 3, castId: cast.id),
      );
      final dropped = <String>[];
      turns.cancelledRolls.listen(dropped.add);
      next();
      await pumpEventQueue();

      // The dice panel and the history hear of it.
      expect(dropped, [cast.id]);

      expect(tests.awaitingRollOf(bran.id), isEmpty);
      expect(rolls[aria.id]!.casts, isEmpty);
      expect(rolls[aria.id]!.spellStages, isEmpty);
      expect(combat().spells, isEmpty);
    });

    test('keeps a spell for those who have rolled', () async {
      final cara = Character(
        status: CharacterStatus.completed,
        info: const CharacterInfo(name: 'Cara'),
      );
      final first = askBy(aria, 'aria', bran);
      final second = askBy(aria, 'aria', cara);
      await pumpEventQueue();
      rollTest(second, 1);
      await pumpEventQueue();
      rolls[aria.id]!
        ..casts['sleep'] = (rollId: result().id, testIds: [first, second])
        ..spellStages['sleep'] = EffectRollStage.ready
        ..spellTargets['sleep'] = const RollTarget(
          tokenId: 'bran',
          name: 'Bran',
        )
        ..spellSecondaries['sleep'] = const [
          RollTarget(tokenId: 'cara', name: 'Cara'),
        ];
      combat().addSpell(
        ActiveSpell(
          spellId: 'sleep',
          roundsLeft: 3,
          castId: rolls[aria.id]!.casts['sleep']!.rollId,
        ),
      );
      next();
      await pumpEventQueue();

      expect(combat().spells, hasLength(1));
      // Its damage is not ready any more, for them neither.
      expect(rolls[aria.id]!.spellStages, isEmpty);
      expect(tests.requestById(first), isNull);
      expect(tests.requestById(second), isNull);
    });

    test('leaves no hit ready for its damage', () {
      rolls[aria.id]!.attacks.add(
        TurnAttack(key: 'sword', target: null, isHit: true),
      );
      rolls[bran.id]!.attacks.add(
        TurnAttack(key: 'bow', target: null, isHit: true),
      );
      next();
      expect(rolls[aria.id]!.attacks.isEmpty, isTrue);
      expect(rolls[bran.id]!.attacks.isEmpty, isTrue);

      rewind();
      expect(rolls[aria.id]!.attacks.isEmpty, isTrue);
    });

    test('drops the attack of one whose token is gone', () {
      combat().spendMana(5);
      rolls[aria.id]!.attacks.add(
        TurnAttack.asked(
          id: 'a1',
          key: 'sword',
          target: const RollTarget(tokenId: 'warden', name: 'Warden'),
          result: result(),
        ),
      );
      tests.askAttack(_attack);
      map.perform(const RemoveBattleMapToken('aria'), by: _gm);
      expect(rolls[aria.id]!.attacks.awaited, isEmpty);

      map.perform(const EndEncounter(), by: _gm);
      expect(combat().currentMana, 15);
    });

    // Whether it asks, with "no" for an answer. The turn is over when it does not.
    Future<bool> asks() async {
      var isAsked = false;
      turns
          .endOf(by: _gm)!
          .ask(
            confirm: () async {
              isAsked = true;
              return false;
            },
            onFailed: () => failures++,
          );
      await pumpEventQueue();
      return isAsked;
    }

    test(
      'is asked about while the major action is left or one waits',
      () async {
        expect(await asks(), isTrue);

        combat().useAction(ActionCost.major);
        final id = askBy(aria, 'aria', bran);
        await pumpEventQueue();
        expect(await asks(), isTrue);
        expect(map.map.currentToken!.id, 'aria');

        tests.cancel(id);
        await pumpEventQueue();
        expect(await asks(), isFalse);
        expect(map.map.currentToken!.id, 'bran');

        final own = characters[bran.id]!.combat;
        own.useAction(ActionCost.minor);
        expect(await asks(), isTrue);
        own.useAction(ActionCost.minor);
        expect(await asks(), isFalse);
        expect(map.map.currentToken!.id, 'warden');
      },
    );

    test('waits for the dice, whose damage belongs to the turn', () async {
      combat().useAction(ActionCost.major);
      final release = turns.hold();
      expect(await asks(), isFalse);
      expect(map.map.currentToken!.id, 'aria');
      expect(turns.endOf(by: _gm)!.isWaiting, isTrue);

      map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'warden', change: -8),
        by: _gm,
      );
      release();
      await pumpEventQueue();
      expect(map.map.currentToken!.id, 'bran');
      expect(turns.endOf(by: _gm)!.isWaiting, isFalse);

      rewind();
      expect(map.map.tokenById('warden')!.health, 22);
    });
  });

  group('at a table', () {
    late FakeBattleMapTable table;
    late FakeBattleMapExchange exchange;

    Future<void> sit() async {
      table = FakeBattleMapTable();
      exchange = table.join('aria');
      map.connect(exchange);
      await pumpEventQueue();
      // The start of the turn it came in is not known, that of the next one is.
      for (var turn = 1; turn <= 3; turn++) {
        next();
        await pumpEventQueue();
      }
      expect(map.map.currentToken!.id, 'aria');
    }

    void end() => turns
        .endOf(by: _gm)!
        .ask(confirm: () async => true, onFailed: () => failures++);

    test('changes nothing until the table has it', () async {
      await sit();
      act();
      await pumpEventQueue();
      exchange.hold();
      rewind();
      await pumpEventQueue();

      expect(turns.rewindOf(by: _gm)!.isWaiting, isTrue);
      expect(combat().currentMana, 15);
      expect(map.map.tokenById('aria')!.cell, const HexCell(9, 9));
      // It would count in the turn that starts anew.
      expect(
        map.perform(
          const MoveBattleMapToken(tokenId: 'aria', to: HexCell(4, 4)),
          by: _gm,
        ),
        isFalse,
      );

      exchange.release();
      await pumpEventQueue();
      expect(turns.rewindOf(by: _gm)!.isWaiting, isFalse);
      expect(combat().currentMana, 20);
      expect(map.map.tokenById('aria')!.cell, isNot(const HexCell(9, 9)));
      expect(failures, 0);
    });

    test(
      'fails whole when the table is out of reach, and may be tried again',
      () async {
        await sit();
        act();
        await pumpEventQueue();
        exchange.isBroken = true;
        rewind();
        await pumpEventQueue();

        expect(failures, 1);
        expect(turns.rewindOf(by: _gm)!.isWaiting, isFalse);
        expect(combat().currentMana, 15);
        expect(map.map.tokenById('aria')!.cell, const HexCell(9, 9));

        exchange.isBroken = false;
        combat().spendMana(3);
        rewind();
        await pumpEventQueue();
        expect(failures, 1);
        expect(combat().currentMana, 20);
        expect(map.map.tokenById('warden')!.health, 30);
      },
    );

    test('fails when the turn was ended first', () async {
      await sit();
      final other = BattleMapController(exchange: table.join('gm'));
      addTearDown(other.dispose);
      await pumpEventQueue();
      combat().spendMana(5);

      exchange.hold();
      other.perform(EndTurn(other.map.encounter!.turn), by: _gm);
      await pumpEventQueue();
      rewind();
      exchange.release();
      await pumpEventQueue();

      expect(failures, 1);
      expect(map.map.currentToken!.id, 'bran');
      expect(combat().currentMana, 15);
    });

    test(
      'does not fail when another one has taken the same turn back',
      () async {
        await sit();
        final other = BattleMapController(exchange: table.join('gm'));
        addTearDown(other.dispose);
        await pumpEventQueue();
        next();
        await pumpEventQueue();

        exchange.hold();
        expect(other.rewindTurn(by: _gm), isTrue);
        await pumpEventQueue();
        rewind();
        exchange.release();
        await pumpEventQueue();
        expect(failures, 0);
        expect(map.map.encounter!.rewoundTurns, hasLength(1));
      },
    );

    test('brings back the sheets of a device whose dice roll', () async {
      await sit();
      final other = BattleMapController(exchange: table.join('gm'));
      addTearDown(other.dispose);
      await pumpEventQueue();
      next();
      await pumpEventQueue();

      final release = turns.hold();
      expect(other.rewindTurn(by: _gm), isTrue);
      await pumpEventQueue();
      combat().spendMana(5);
      release();
      await pumpEventQueue();
      expect(combat().currentMana, 20);
    });

    test('does not bring back what came to nothing before the turn', () async {
      await sit();
      rolls[aria.id]!.attacks.add(
        TurnAttack.asked(
          id: 'a1',
          key: 'sword',
          target: const RollTarget(tokenId: 'warden', name: 'Warden'),
        ),
      );
      tests.askAttack(_attack);
      // The next turn starts here before the table knows of it.
      map.perform(const RemoveBattleMapToken('aria'), by: _gm);
      expect(map.map.currentToken!.id, 'bran');
      expect(rolls[aria.id]!.attacks.awaited, hasLength(1));
      await pumpEventQueue();
      expect(rolls[aria.id]!.attacks.awaited, isEmpty);

      rewind();
      await pumpEventQueue();
      expect(map.map.encounter!.rewoundTurns, hasLength(1));
      expect(rolls[aria.id]!.attacks.awaited, isEmpty);
    });

    test('knows the start of a turn after others that never came', () async {
      await sit();
      // The turn passes with the token, and comes back when it is not sent.
      exchange.isBroken = true;
      for (var time = 1; time <= 2; time++) {
        combat().spendMana(5);
        map.perform(const RemoveBattleMapToken('aria'), by: _gm);
        expect(map.map.currentToken!.id, 'bran');
        await pumpEventQueue();
        expect(map.map.currentToken!.id, 'aria');
      }
      exchange.isBroken = false;
      rewind();
      await pumpEventQueue();
      expect(combat().currentMana, 20);

      combat().spendMana(5);
      exchange.isBroken = true;
      map.perform(const RemoveBattleMapToken('aria'), by: _gm);
      await pumpEventQueue();
      exchange.isBroken = false;
      combat().spendMana(3);
      next();
      await pumpEventQueue();
      rewind();
      await pumpEventQueue();
      expect(map.map.currentToken!.id, 'bran');
      expect(combat().currentMana, 12);
    });

    test('ends a turn only once the table has it', () async {
      await sit();
      exchange.isBroken = true;
      end();
      await pumpEventQueue();
      expect(failures, 1);
      expect(map.map.currentToken!.id, 'aria');

      exchange
        ..isBroken = false
        ..hold();
      end();
      await pumpEventQueue();
      expect(turns.endOf(by: _gm)!.isWaiting, isTrue);
      expect(map.map.currentToken!.id, 'aria');
      // Only one of them at a time.
      rewind();
      exchange.release();
      await pumpEventQueue();
      expect(failures, 1);
      expect(map.map.currentToken!.id, 'bran');
      expect(map.map.encounter!.rewoundTurns, isEmpty);
    });

    test('leaves the sheets in a fight whose end was not sent', () async {
      await sit();
      combat().spendMana(5);
      exchange.isBroken = true;
      map.perform(const EndEncounter(), by: _gm);
      expect(map.map.encounter, isNotNull);
      await pumpEventQueue();
      expect(combat().isInEncounter, isTrue);

      exchange.isBroken = false;
      rewind();
      await pumpEventQueue();
      expect(combat().currentMana, 20);
    });

    test('knows no start of the turn it came to the table in', () async {
      exchange = FakeBattleMapTable().join('aria');
      map.connect(exchange);
      await pumpEventQueue();
      final block = turns.rewindOf(by: _gm)!.block;
      expect(block, isA<StartUnknownBlock>());
      expect(turns.endOf(by: _gm)!.block, isNull);

      next();
      await pumpEventQueue();
      expect(turns.rewindOf(by: _gm)!.block, isNull);
    });

    test('takes back a turn that it took back alone before', () async {
      await sit();
      final other = BattleMapController(exchange: table.join('gm'));
      addTearDown(other.dispose);
      await pumpEventQueue();
      // Each of them sees the start.
      next();
      await pumpEventQueue();

      map.connect(LocalBattleMapExchange());
      rewind();
      expect(map.map.encounter!.rewoundTurns, hasLength(1));
      map.connect(table.join('aria again'));
      // The other one answers after a while.
      await Future<void>.delayed(BattleMapController.answerDelay * 2);
      expect(map.map.encounter!.rewoundTurns, isEmpty);

      combat().spendMana(5);
      expect(other.rewindTurn(by: _gm), isTrue);
      await pumpEventQueue();
      expect(combat().currentMana, 20);
    });

    test('tells the others that the tests of the turn are over', () async {
      await sit();
      final others = _TestTable();
      tests.connect(others);
      final id = askAria();
      await pumpEventQueue();
      rewind();
      await pumpEventQueue();
      expect(
        others.sent.whereType<TestCancelled>().map((event) => event.requestId),
        [id],
      );
    });

    test('keeps what waits while the end of the turn is not sent', () async {
      await sit();
      tests.askAttack(_attack);
      exchange.isBroken = true;
      next();
      await pumpEventQueue();
      expect(map.map.currentToken!.id, 'aria');
      tests.answerAttack('a1', true);
      await pumpEventQueue();
      expect(tests.answerTo('a1'), (isHit: true));
    });
  });

  test('waits for the dice that roll', () async {
    final release = turns.hold();
    rewind();
    expect(map.map.encounter!.rewoundTurns, isEmpty);

    // What the roll does comes first.
    act();
    release();
    await pumpEventQueue();
    expect(map.map.encounter!.rewoundTurns, hasLength(1));
    expect(combat().currentMana, 20);
    expect(map.map.tokenById('warden')!.health, 30);
  });

  test('only one change of the turn waits at a time', () async {
    final exchange = FakeBattleMapTable().join('gm');
    map.connect(exchange);
    await pumpEventQueue();
    next();
    await pumpEventQueue();
    TurnEnd end() => turns.endOf(by: _gm)!;
    TurnRewind back() => turns.rewindOf(by: _gm)!;
    void askEnd() =>
        end().ask(confirm: () async => true, onFailed: () => failures++);
    expect((end().block, back().block), (null, null));

    // For the dice, then for the table.
    exchange.hold();
    final release = turns.hold();
    askEnd();
    for (var step = 1; step <= 2; step++) {
      expect((end().isWaiting, end().block), (true, null));
      expect(back().block, isA<AwaitedBlock>());
      if (step == 1) {
        release();
        await pumpEventQueue();
        expect(map.awaited, isA<EndTurn>());
      }
    }
    exchange.release();
    await pumpEventQueue();
    expect((end().block, back().block), (null, null));

    exchange.hold();
    rewind();
    expect((back().isWaiting, back().block), (true, null));
    expect(end().block, isA<AwaitedBlock>());
    exchange.release();
    await pumpEventQueue();

    exchange.hold();
    map.perform(const EndEncounter(), by: _gm);
    expect(end().block, isA<AwaitedBlock>());
    expect(back().block, isA<AwaitedBlock>());
    exchange.release();
    await pumpEventQueue();
    expect(map.map.encounter, isNull);
  });

  test('of another one is for the game master alone', () {
    TurnBlock? blockOf(Character hero) =>
        turns.rewindOf(by: BattleMapActor.hero(hero.id))!.block;
    Matcher isTurnOf(String name) =>
        isA<OtherTurnBlock>().having((one) => one.currentName, 'name', name);

    expect(blockOf(aria), isNull);
    expect(blockOf(bran), isTurnOf('Aria'));
    next();
    expect(blockOf(aria), isTurnOf('Bran'));
    expect(
      turns.endOf(by: BattleMapActor.hero(aria.id))!.block,
      isTurnOf('Bran'),
    );
    expect(turns.rewindOf(by: _gm)!.block, isNull);
    // Nor on the sheet of somebody else.
    final sheet = turns.turnOf('aria', by: _gm);
    expect(sheet.onEnd!.block, isNotNull);
    expect(sheet.onRewind!.block, isNotNull);

    map.perform(const EndEncounter(), by: _gm);
    expect(turns.rewindOf(by: _gm), isNull);
  });

  test('leaves the undo of the game master with the steps before the turn', () {
    final first = map.map.tokenById('bran')!.cell;
    map.perform(
      const MoveBattleMapToken(tokenId: 'bran', to: HexCell(12, 12)),
      by: _gm,
    );
    next();
    act();
    rewind();
    expect(map.map.tokenById('bran')!.cell, const HexCell(12, 12));

    map.undo(by: _gm);
    expect(map.map.tokenById('bran')!.cell, first);
    expect(map.map.currentToken!.id, 'bran');
  });
}
