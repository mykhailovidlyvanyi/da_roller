//test/helpers/spell_devices.dart

import 'dart:async';
import 'dart:convert';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/device_target_controller.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/roll_follow_up_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_deaths_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/spell_launcher.dart';
import 'package:da_roller/controllers/spell_turn_roller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/spells/spell_mana.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/app_localizations_en.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/spells/cast_plan.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/dice_roll_service.dart';
import 'package:da_roller/services/healing_service.dart';
import 'package:da_roller/services/hero_damage_service.dart';
import 'package:da_roller/services/mana_service.dart';
import 'package:da_roller/services/spell_effect_service.dart';
import 'package:da_roller/services/spell_turn_service.dart';
import 'package:da_roller/services/target_test_json_codec.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/character/attributes/allowed_test_rolls.dart';
import 'package:da_roller/widgets/character/attributes/attribute_rolls.dart';

import 'package:flutter_test/flutter_test.dart' show pumpEventQueue;

import '../repositories/fake_battle_map_table.dart';
import '../repositories/fake_game_table_repository.dart';
import 'talents.dart';

const gameMaster = BattleMapActor.gameMaster();

// Brings the events of the tests to all who are there, through JSON.
class SpellBus {
  static const _codec = TargetTestJsonCodec();

  final devices = <SpellBusExchange>[];

  void bring(TargetTestEvent event) {
    final json = jsonDecode(jsonEncode(_codec.encode(event)));
    for (final device in devices) {
      if (!device.isAway) device._events.add(_codec.decode(json)!);
    }
  }
}

class SpellBusExchange implements TargetTestExchange {
  final SpellBus _bus;
  final sent = <TargetTestEvent>[];
  final _events = StreamController<TargetTestEvent>.broadcast();
  final _gaps = StreamController<void>.broadcast();

  // Hears nothing.
  bool isAway = false;

  SpellBusExchange(this._bus) {
    _bus.devices.add(this);
  }

  void comeBack() {
    isAway = false;
    _gaps.add(null);
  }

  @override
  Stream<TargetTestEvent> get events => _events.stream;

  @override
  Stream<void> get gaps => _gaps.stream;

  @override
  Future<void> send(TargetTestEvent event) async {
    sent.add(event);
    _bus.bring(event);
  }

  @override
  Future<void> close() async {}
}

List<CharacterAttribute> spellAttributes({int magic = 4}) => [
  for (final attribute in Character(level: 1).attributes)
    CharacterAttribute(
      name: attribute.name,
      baseValue: attribute.name == 'MAGIC' ? magic : 1,
    ),
];

Character spellHero(String name) => Character(
  id: name.toLowerCase(),
  status: CharacterStatus.completed,
  level: 1,
  info: CharacterInfo(name: name, characterClassId: 'mage'),
  attributes: spellAttributes(),
  combat: CharacterCombat(
    maxHealth: 40,
    currentHealth: 40,
    maxMana: 60,
    currentMana: 60,
  ),
);

RollTarget targetOf(BattleMapToken token) => RollTarget(
  name: token.label,
  tokenId: token.id,
  characterId: token.kind == BattleMapTokenKind.hero ? token.sourceId : null,
);

// A device at the table with all that keeps its sheets: of a player with [hero],
// or of the game master with the Genlocks. The heroes have the ids of their tokens.
class SpellDevice {
  Character? hero;
  final rolls = TurnRolls();
  final map = BattleMapController();
  final npcs = NpcRosterController();
  final history = RollHistoryController();
  final heroes = DeviceHeroes();
  late final tests = TargetTestsController(
    isHere: (party) => party.characterId == null
        ? npcs.npcs.isNotEmpty
        : party.characterId == hero?.id,
  );
  late final table = GameTableController(
    rollHistory: history,
    repository: FakeGameTableRepository(),
  );
  late final SpellEffectsController effects;
  late final SpellCastsController casts;
  late final SpellDeathsController deaths;
  final stopped = <String>[];
  late final DeviceTargetController targets;
  late final EncounterTurnsController turns;
  late FakeBattleMapExchange mapExchange;
  late SpellBusExchange bus;
  final _hits = <String, HeroHit>{};
  final _healings = <String, Healing>{};
  final _manas = <String, ManaTook>{};
  final refusals = <HealthRefusalReason>[];

  // As the screen of this device rolls, every die falling on [die].
  late final resolver = TargetActionResolver(
    battleMap: map,
    npcs: npcs,
    heroById: heroes.byId,
    tests: tests,
    rollHistory: history,
    actorId: () => hero?.id ?? 'g1',
    isGameMaster: hero == null,
    onHealthRefused: (_, reason) => refusals.add(reason),
  );
  TargetActionResolver resolverOf(String tokenId) => TargetActionResolver(
    battleMap: map,
    npcs: npcs,
    heroById: heroes.byId,
    tests: tests,
    rollHistory: history,
    actorId: () => tokenId,
    isGameMaster: hero == null,
  );
  late final roller = SpellTurnRoller(
    battleMap: map,
    casts: casts,
    targets: resolver,
    resolvesAttacks: true,
    by: () => hero == null ? gameMaster : BattleMapActor.hero(hero!.id),
    characterOf: (token) => token.kind == BattleMapTokenKind.hero
        ? (token.sourceId == hero?.id ? heroes.byId(token.sourceId) : null)
        : npcs.copyOf(token)?.character,
    canReroll: followUps.canReroll,
    rollDie: (sides) => rounds ?? sides,
    roll: (token, roll) => _roll(token.id, roll),
    changeCombat: (token, change) =>
        this.change(token.id, (character) => change(character.combat)),
  );

  // The reroll the last roll leaves, as the screen offers it.
  late final followUps = RollFollowUpController(
    onRerolled: (first, reroll) {
      resolver.rerollHit(first, reroll);
      _settleRoll(first, reroll: reroll);
    },
    onRerollGone: _settleRoll,
  );

  void _settleRoll(DiceRollResult first, {DiceRollResult? reroll}) {
    roller.settleRoll(first, reroll: reroll);
    tests.settleRoll(
      first.id,
      reroll: reroll == null ? null : _recordOf(reroll),
    );
  }

  RollRecord _recordOf(DiceRollResult result) => RollRecord.local(
    characterId: 'roller',
    characterName: 'Roller',
    result: result,
  );

  Future<DiceRollResult?> _roll(String tokenId, DiceRoll roll) async {
    final result = DiceRollService().createResult(
      roll: roll,
      diceResults: List.filled(roll.diceCount, die),
    );
    final release = turns.hold();
    await whileRolling?.call();
    release();
    lastResult = result;
    followUps.handle(
      RollOwner(
        read: () => sheet(tokenId),
        write: (_) {},
        roll: (roll) => _roll(tokenId, roll),
      ),
      result,
    );
    return result;
  }

  int die = 1;

  // What the die of the rounds of a glyph shows. The most of it when null.
  int? rounds;
  Future<void> Function()? whileRolling;
  DiceRollResult? lastResult;
  int _casts = 0;

  // Whether [cast] takes its price, as it does in the app.
  final bool spendsMana;

  SpellDevice({this.hero, this.spendsMana = false}) {
    if (hero == null) {
      npcs.addAll([
        Npc(
          id: 'genlock-npc',
          character: Character(
            level: 1,
            info: const CharacterInfo(name: 'Genlock'),
            attributes: spellAttributes(),
            combat: CharacterCombat(
              maxHealth: 40,
              currentHealth: 40,
              maxMana: 60,
              currentMana: 60,
            ),
          ),
        ),
      ]);
    }
    // As the list of the characters keeps them.
    Character prepared(Character one) => heroes.prepare?.call(one) ?? one;
    heroes
      ..source = ((id) => id == hero?.id ? hero = prepared(hero!) : null)
      ..everyone = (() => [?hero])
      ..onChanged = ((changed) {
        hero = prepared(changed);
        heroes.onKept?.call(hero!);
      })
      ..turnRolls = ((_) => rolls);
    effects = SpellEffectsController(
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
      spellEffects: effects,
      rollHistory: history,
      gameTable: table,
    )..stoppedCasts.listen(stopped.add);
    targets = DeviceTargetController(
      battleMap: map,
      npcs: npcs,
      heroById: heroes.byId,
      tests: tests,
      rollHistory: history,
      gameTable: table,
    );
    deaths = SpellDeathsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      tests: tests,
    );
    turns = EncounterTurnsController(
      battleMap: map,
      npcs: npcs,
      heroes: heroes,
      rollHistory: history,
      tests: tests,
      casts: casts,
      deaths: deaths,
    );
    tests.damageDealt.listen((event) {
      final own = heroes.byId(event.target.characterId ?? '');
      if (own == null) return;

      final replaced = _hits[event.replacesId];
      turns.addToStarts(event, replaced: replaced);
      final taken = HeroDamageService.apply(own, event, replaced: replaced);
      _hits[event.id] = taken.hit;
      heroes.update(taken.hero);
      if (event.spellId case final spellId?
          when taken.hit.healthLost > 0 &&
              taken.hero.combat.currentHealth == 0) {
        effects.heroFelled(own.id, spellId);
      }
      tests.confirmDamage(event.id);
    });
    tests.healthGiven.listen((event) {
      final own = heroes.byId(event.target.characterId ?? '');
      if (own == null) return;

      final replaced = _healings[event.replacesId];
      turns.addHealthToStarts(event, replaced: replaced);
      final refusal = HealingService.refusalOf(own, event);
      final healed = HealingService.apply(own, event, replaced: replaced);
      if (healed != null) {
        _healings[event.id] = healed.healing;
        heroes.update(healed.hero);
      }
      tests.confirmHealth(event.id, refusal: refusal);
    });
    tests.manaChanged.listen((event) {
      final own = heroes.byId(event.target.characterId ?? '');
      if (own == null) return;

      final replaced = _manas[event.replacesId];
      turns.addManaToStarts(event, replaced: replaced);
      final taken = ManaService.apply(own, event, replaced: replaced);
      if (taken != null) {
        _manas[event.id] = taken.took;
        heroes.update(own.copyWith());
        history.add(taken.note, turnId: () => event.turnId);
      }
      tests.confirmMana(event.id);
    });
    tests.healthRefused.listen((refusal) => refusals.add(refusal.reason));
    tests.knockedDown.listen((event) {
      final own = heroes.byId(event.target.characterId ?? '');
      if (own == null) return;

      turns.addFallToStarts(event);
      own.combat.fall(losesPrepared: event.losesPrepared);
      heroes.update(own.copyWith());
      tests.confirmKnock(event.id);
    });
  }

  Future<void> sit(FakeBattleMapTable maps, SpellBus events, String id) async {
    await table.join(
      keys: const PubNubKeys(publishKey: 'p', subscribeKey: 's'),
      pin: '1234',
      name: id,
      isGameMaster: hero == null,
    );
    map.connect(mapExchange = maps.join(id));
    tests.connect(bus = SpellBusExchange(events));
  }

  BattleMapToken token(String id) => map.map.tokenById(id)!;

  // The sheet of a token of this device as its screen shows it.
  Character sheet(String tokenId) => tokenId == hero?.id
      ? heroes.byId(tokenId)!
      : npcs.copyOf(token(tokenId))!.character;

  void change(String tokenId, void Function(Character character) change) {
    if (tokenId == hero?.id) {
      final hero = heroes.byId(tokenId)!;
      change(hero);
      heroes.update(hero.copyWith());
    } else {
      final npc = npcs.copyOf(token(tokenId))!;
      change(npc.character);
      npcs.updateCopy(tokenId, npc);
    }
  }

  // Casts a spell as CharacterController does, once its dice have made it. Returns
  // the id of the cast.
  String cast(
    String casterId,
    String spellId, {
    String? on,
    List<String> alsoOn = const [],
    String? main,
    HexCell? place,
    int step = 0,
    int dragonDie = 3,
  }) {
    final spell = findSpellById(spellId)!;
    final caster = sheet(casterId);
    final target = on == null ? null : targetOf(token(on));
    final secondaries = [for (final id in alsoOn) targetOf(token(id))];
    final result = DiceRollResult(
      id: '$casterId-${_casts++}',
      roll: DiceRoll(
        type: DiceRollType.spellcasting,
        diceCount: 3,
        targetNumber: 10,
        subject: SpellcastingRollSubject(spellId, step: step),
      ),
      diceResults: [6, 5, dragonDie],
    );
    final baseCost = spell.manaCostAt(step);
    final cost =
        baseCost +
        ActiveSpellService.spellsInEffect(caster)
            .total((modifiers) => modifiers.castingCost);
    final plan = CastPlan(
      cast: (
        id: result.id,
        spell: spell,
        step: step,
        target: target,
        secondaries: secondaries,
        mainTargetId: main,
        place: place,
        testIds: const {},
      ),
      spellpower: 14,
      castDragonDie: dragonDie,
      cost: cost,
      baseCost: baseCost,
      revival: null,
    );
    final spells = casts.casterOf(casterId);
    spells?.forget(spellId);
    final isHeld = spells?.mayBeStopped(plan) ?? false;
    final spared = spells?.sparedBy(plan) ?? const <String>{};
    final launched = isHeld
        ? null
        : SpellLauncher.start(
            plan,
            hero == null ? npcs.turnRollsOf(casterId) : rolls,
            spared: spared,
            requestTest: resolverOf(casterId).requestSpellTest,
          );
    change(casterId, (character) {
      if (spendsMana) character.combat.spendMana(cost);
      final active = ActiveSpellService.fromCastingRoll(result, caster);
      if (active != null) ActiveSpellService.start(active, character);
    });
    spells?.onPaid(result.id);
    if (launched == null) {
      spells!.hold(plan);
      return result.id;
    }
    effects.cast(
      launched,
      casterId: casterId,
      character: sheet(casterId),
      spared: spared,
    );
    spells?.onLaunched(plan, spared);
    return result.id;
  }

  // The target [tokenId] rolls their test against the last cast.
  void answer(String tokenId, {required bool passes}) {
    final request = tests
        .involving(tokenId)
        .lastWhere(
          (request) =>
              request.target.tokenId == tokenId &&
              tests.outcomeOf(request.id) is! TestWon,
        );
    final die = passes ? 6 : 1;
    tests.submitRoll(
      request.id,
      TestSide.target,
      TestRoll(
        record: RollRecord(
          characterId: tokenId,
          characterName: tokenId,
          origin: RollOrigin.local,
          diceResults: [die, die, die],
          totalModifier: 0,
        ),
        attributeValue: 0,
      ),
    );
  }

  // The same with a roll the hero of this device may make again, see [learnToReroll].
  Future<void> answerWithReroll({required bool passes}) async {
    final request = tests.awaitingRollOf(hero!.id).last;
    die = passes ? 6 : 1;
    final result = await _roll(
      request.target.tokenId,
      TargetTestService.asTestRoll(_rerollable, request, TestSide.target),
    );
    tests.submitRoll(
      request.id,
      TestSide.target,
      TargetTestService.testRollOf(
        result!,
        _recordOf(result),
        hero!.attributes,
        canReroll: followUps.canReroll(result),
      ),
    );
  }

  // No spell asks for a test that can be made again. So the hero of this device makes
  // every test with Dexterity (Stealth), which Scouting lets them roll again.
  void learnToReroll() {
    _makesRerollableTests = true;
    heroes.update(
      heroes
          .byId(hero!.id)!
          .copyWith(talents: talentUpTo('scouting', TalentLevel.novice)),
    );
  }

  bool _makesRerollableTests = false;

  static final _rerollable = focusRoll(
    CharacterAttribute(name: 'DEXTERITY', baseValue: 1),
    const CharacterFocusAssignment(
      focusId: 'dexterity_stealth',
      source: CharacterFocusSource(
        type: CharacterFocusSourceType.custom,
        id: 'test',
      ),
    ),
    _l10n,
  );

  static final _l10n = AppLocalizationsEn();

  // What this device sees of the start of the turn: whose rolls are awaited, a "?"
  // after those that cannot be made yet.
  List<String> get awaited => [
    for (final step in roller.steps)
      '${step.spell.id} '
          '${_kindOf(step)} '
          '${step.roller.id}'
          '${_isReady(step) ? '' : '?'}',
  ];

  static String _kindOf(SpellTurnStep step) => switch (step) {
    SpellTurnTest() || SpellZoneTestStep() || SpellHoldTest() => 'test',
    SpellTurnRoll() || SpellZoneRollStep() => 'roll',
    SpellWardStep() => 'ward',
    SpellBlastStep() => 'blast',
    SpellMoveStep() => 'move',
  };

  static bool _isReady(SpellTurnStep step) => switch (step) {
    SpellTurnRoll(:final isReady) ||
    SpellZoneRollStep(:final isReady) => isReady,
    _ => true,
  };

  // -- Deaths -----------------------------------------------------------------

  // Whose death the game master is asked about, and the spells that answer to it.
  String? get askedDeath => switch (deaths.awaited) {
    final death? => [
      death.id,
      for (final reaction in death.reactions) reaction.effect.spellId,
    ].join(' '),
    null => null,
  };

  Future<void> confirmDeath({bool isDeclined = false}) async {
    isDeclined
        ? deaths.decline(deaths.awaited!)
        : deaths.confirm(deaths.awaited!, spiritNameOf: _l10n.spellSpiritName);
    await pumpEventQueue();
  }

  // Every die of the blast shows [die].
  Future<void> blast({required int die}) async {
    this.die = die;
    await roller.rollBlast(
      roller.steps.whereType<SpellBlastStep>().first,
      _l10n,
    );
    await pumpEventQueue();
  }

  Future<void> ward({required int die}) async {
    this.die = die;
    await roller.rollWard(roller.steps.whereType<SpellWardStep>().first, _l10n);
    await pumpEventQueue();
  }

  Future<void> moveOn(String tokenId) async {
    roller.moveOn(
      roller.steps.whereType<SpellMoveStep>().first,
      token(tokenId),
    );
    await pumpEventQueue();
  }

  // The one caught by a blast makes the test against it.
  Future<void> holdTest(String tokenId, {required bool passes}) async {
    die = passes ? 6 : 1;
    final step = roller.steps.whereType<SpellHoldTest>().firstWhere(
      (step) => step.target.id == tokenId,
    );
    await roller.rollHoldTest(
      step,
      _makesRerollableTests
          ? _rerollable
          : allowedTestRolls(
              step.spell.test!.focusIds,
              roller.characterOf(step.target)!,
              _l10n,
            ).first.roll,
      _l10n,
    );
    await pumpEventQueue();
  }

  // [casterId] deals [damage] of the spell to [on], as with the damage of a cast.
  Future<DiceRollResult> hitWithSpell(
    String casterId,
    String spellId, {
    required String on,
    required int damage,
  }) => _hitWith(
    casterId,
    SpellEffectRollSubject(spellId: spellId, isHealing: false),
    on: on,
    damage: damage,
  );

  Future<DiceRollResult> hitWithWeapon(
    String attackerId,
    Weapon weapon, {
    required String on,
    required int damage,
  }) => _hitWith(
    attackerId,
    DamageRollSubject(weaponName: weapon.name, weapon: weapon),
    on: on,
    damage: damage,
  );

  // The one that dealt the last of those hits, which only it can roll again.
  late TargetActionResolver lastResolver;

  DiceRollResult sameRoll(DiceRollResult first, {required int die}) =>
      DiceRollService().createResult(
        roll: first.roll,
        diceResults: List.filled(first.roll.diceCount, die),
      );

  // It pierces armour.
  Future<DiceRollResult> _hitWith(
    String attackerId,
    DiceRollSubject subject, {
    required String on,
    required int damage,
  }) async {
    final result = _damage(subject, targetOf(token(on)), damage);
    lastResolver = resolverOf(attackerId)
      ..hitTarget(result, isPenetrating: true);
    await pumpEventQueue();
    return result;
  }

  static DiceRollResult _damage(
    DiceRollSubject subject,
    RollTarget? target,
    int damage,
  ) => DiceRollResult(
    roll: DiceRoll(
      type: DiceRollType.damage,
      diceCount: 1,
      modifier: damage - 1,
      subject: subject,
      target: target,
    ),
    diceResults: const [1],
  );

  // The same hit with the dice rolled again.
  Future<void> rerollDamage(
    TargetActionResolver by,
    DiceRollResult first, {
    required int damage,
  }) async {
    by.rerollHit(
      first,
      _damage(first.roll.subject!, first.roll.target, damage),
    );
    await pumpEventQueue();
  }

  // The one in a zone makes the test against it.
  Future<void> zoneTest(String spellId, {String? by, required bool passes}) {
    die = passes ? 6 : 1;
    final step = roller.steps.whereType<SpellZoneTestStep>().firstWhere(
      (step) =>
          step.spell.id == spellId && step.target.id == (by ?? step.target.id),
    );
    final rolls = allowedTestRolls(
      step.spell.test!.focusIds,
      roller.characterOf(step.target)!,
      _l10n,
    );
    return roller.rollZoneTest(
      step,
      _makesRerollableTests ? _rerollable : rolls.first.roll,
      _l10n,
    );
  }

  // Rolls the damage of a zone of this caster, every die [die].
  Future<void> zoneRoll(String spellId, {required int die}) {
    this.die = die;
    return roller.rollZone(
      roller.steps.whereType<SpellZoneRollStep>().firstWhere(
        (step) => step.spell.id == spellId,
      ),
      _l10n,
    );
  }

  // Makes the test the target has to make at the start of their turn.
  Future<void> turnTest(String spellId, {required bool passes}) {
    final step = roller.steps.whereType<SpellTurnTest>().firstWhere(
      (step) => step.spell.id == spellId,
    );
    return _test(step.effect, passes: passes);
  }

  Future<void> _test(SpellEffect effect, {required bool passes}) {
    die = passes ? 6 : 1;
    final target = token(effect.targetId);
    final spell = findSpellById(effect.spellId)!;
    final rolls = allowedTestRolls(
      spell.test!.focusIds,
      roller.characterOf(target)!,
      _l10n,
    );
    return roller.rollTest(
      effect,
      _makesRerollableTests ? _rerollable : rolls.first.roll,
      _l10n,
    );
  }

  // Rolls what the spell of this caster does, every die [die].
  Future<void> turnRoll(String spellId, {required int die}) {
    this.die = die;
    return roller.rollEffect(
      roller.steps.whereType<SpellTurnRoll>().firstWhere(
        (step) => step.spell.id == spellId,
      ),
      _l10n,
    );
  }

  TokenEffect effectOn(String tokenId, String spellId) =>
      SpellEffectService.effectsOn(
        map.map,
        tokenId,
      ).firstWhere((one) => one.effect.spellId == spellId);

  SpellEscapeState? escapeOf(String tokenId, String spellId) =>
      roller.escapeOf(effectOn(tokenId, spellId))?.state;

  Future<void> breakFree(
    String tokenId,
    String spellId, {
    required bool passes,
  }) => _test(effectOn(tokenId, spellId).effect, passes: passes);

  // The dice of the last test fall again.
  Future<void> rerollTest({required bool passes}) {
    die = passes ? 6 : 1;
    return followUps.rollAgain();
  }

  int mana(String tokenId) => sheet(tokenId).combat.availableMana;

  // The notes of the history of this device: whose, and what of theirs.
  List<String> get notes => [
    for (final entry in history.entries)
      switch (entry) {
        SpellNote(:final kind, :final name) => '${kind.name} $name',
        _ => null,
      },
  ].nonNulls.toList();

  // The mage of this device tells whether they stop the cast they are asked about.
  Future<void> stopCast({required bool isStopped}) async {
    casts.answer(casts.questionsFor((_) => true).single, isStopped: isStopped);
    await pumpEventQueue();
  }

  // Rolls against the spells to take off whose texts are given, or all.
  Future<void> dispel(String casterId, {int die = 6, String? spellId}) async {
    final dispel = casts
        .dispelsFor((token) => token.id == casterId)
        .firstWhere((_) => true);
    this.die = die;
    await roller.rollDispel(
      dispel,
      [
        for (final item in dispel.items)
          if (spellId == null || item.spellId == spellId) item,
      ],
      _makesRerollableTests
          ? _rerollable
          : allowedTestRolls(
              const [dispelFocusId],
              sheet(casterId),
              _l10n,
            ).first.roll,
      _l10n,
    );
    await pumpEventQueue();
  }

  List<ActiveSpell> records(String tokenId) => sheet(tokenId).combat.spells;

  void next() => map.perform(EndTurn(map.map.encounter!.turn), by: gameMaster);
  void rewind() => turns.rewindOf(by: gameMaster)!.ask(() {});

  void dispose() {
    turns.dispose();
    targets.dispose();
    deaths.dispose();
    casts.dispose();
    effects.dispose();
    table.dispose();
    tests.dispose();
    history.dispose();
    npcs.dispose();
    map.dispose();
  }
}
