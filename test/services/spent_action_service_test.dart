//test/services/spent_action_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/spent_action.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/spent_action_service.dart';

void main() {
  late CharacterCombat combat;
  late TurnRolls turn;
  late Character character;

  setUp(() {
    combat = CharacterCombat(
      maxHealth: 30,
      currentHealth: 30,
      maxMana: 20,
      currentMana: 10,
      isInEncounter: true,
    )..bonusMana = 3;
    turn = TurnRolls();
    character = Character(combat: combat);
  });

  DiceRollResult rolled() => DiceRollResult(
    roll: const DiceRoll(type: DiceRollType.attack, diceCount: 3),
    diceResults: const [3, 3, 3],
  );

  // Does [change] to the sheet as one action.
  SpentAction act(
    void Function() change, {
    DiceRollResult? result,
    String? weaponId,
    String? ammunitionId,
    bool isCharge = false,
  }) {
    final made = result ?? rolled();
    final before = character.combat.copyWith();
    change();
    turn
      ..actionsMade += 1
      ..testsMade += 1;
    if (weaponId != null) {
      character.combat.unloadWeapon(weaponId);
      turn.lastShots[weaponId] = made.id;
    }
    return SpentAction(
      result: made,
      before: before,
      after: character.combat.copyWith(),
      turnNumber: turn.turnNumber,
      roundsPassed: turn.roundsPassed,
      actionsMade: turn.actionsMade,
      testsMade: turn.testsMade,
      unloadedWeaponId: weaponId,
      ammunitionId: ammunitionId,
      isCharge: isCharge,
    );
  }

  MoveAllowance allowance() =>
      CharacterActionsService.moveAllowance(character, speedOverride: 10)!;

  void walk(int meters) =>
      turn.countWalk(combat, () => combat.walk(meters, allowance()));

  void refund(SpentAction spent) {
    character = SpentActionService.refund(character, spent, turn);
    SpentActionService.refundAction(character.combat, spent, turn);
  }

  test('gives Mana to where it came from, and the action, but leaves what '
      'happened since', () {
    final spent = act(
      () => combat
        ..spendMana(7)
        ..useAction(ActionCost.major),
    );
    expect((combat.bonusMana, combat.currentMana), (0, 6));
    combat
      ..currentHealth = 12
      ..useAction(ActionCost.minor);

    refund(spent);
    expect((combat.bonusMana, combat.currentMana), (3, 10));
    expect((combat.majorActionsUsed, combat.minorActionsUsed), (0, 1));
    expect(combat.currentHealth, 12);
  });

  test('never gives more Mana than there is room for', () {
    final spent = act(() => combat.spendMana(7));
    combat.restoreAllMana();
    refund(spent);
    expect(combat.currentMana, 20);
  });

  test('gives Mana but no action in a later turn', () {
    final spent = act(
      () => combat
        ..spendMana(5)
        ..useAction(ActionCost.major),
    );
    turn.startTurn();
    combat
      ..startTurn()
      ..useAction(ActionCost.major);

    refund(spent);
    expect(combat.currentMana, 10);
    expect(combat.majorActionsUsed, 1);
  });

  test('gives the arrow to its stack and loads the weapon, unless it was shot '
      'again', () {
    AmmunitionStack stack(int quantity) => AmmunitionStack(
      id: 'arrows',
      ammunition: const Ammunition(name: 'Arrow'),
      quantity: quantity,
    );
    character = character.copyWith(
      inventory: CharacterInventory(
        ammunitionStorage: AmmunitionStorage(stacks: [stack(4)]),
      ),
    );
    int left() => character.inventory.ammunitionStorage.stacks.single.quantity;

    final first = act(() {}, weaponId: 'bow', ammunitionId: 'arrows');
    combat.reloadWeapon('bow');
    final second = act(() {}, weaponId: 'bow', ammunitionId: 'arrows');

    refund(first);
    expect(left(), 5);
    expect(combat.unloadedWeaponIds, contains('bow'));
    refund(second);
    expect(left(), 6);
    expect(combat.unloadedWeaponIds, isNot(contains('bow')));
  });

  test('gives an ended effect back only when nothing was done since', () {
    final aim = const CombatEffect(CombatEffectKind.aim);
    for (final isLast in [true, false]) {
      combat.addEffect(aim);
      final spent = act(() => combat.removeEffect(CombatEffectKind.aim));
      if (!isLast) turn.actionsMade++;

      refund(spent);
      expect(
        combat.effects.any((effect) => effect.kind == CombatEffectKind.aim),
        isLast,
      );
      combat.removeEffect(CombatEffectKind.aim);
    }
  });

  test('a test keeps an ended effect ended, but not the token of a Charge', () {
    combat.addEffect(const CombatEffect(CombatEffectKind.aim));
    final charge = act(
      () => combat
        ..useAction(ActionCost.major)
        ..payMeters(5, ActionCost.major),
      isCharge: true,
    );
    walk(4);
    turn.testsMade++;

    expect(SpentActionService.canWalkBack(combat, charge, turn), isTrue);
    refund(charge);
    expect(combat.effects, isEmpty);
  });

  test(
    'two that replaced each other leave nothing when both are taken back, in '
    'any order',
    () {
      for (final isFirstFirst in [true, false]) {
        SpentAction start() {
          final result = rolled();
          return act(() {
            combat
              ..spells.toList().forEach(combat.removeSpell)
              ..addSpell(ActiveSpell(spellId: 'levitate', castId: result.id))
              // One object for each, as a new action makes.
              // ignore: prefer_const_constructors
              ..addEffect(CombatEffect(CombatEffectKind.allOutAttack));
          }, result: result);
        }

        final spent = [start(), start()];
        for (final each in isFirstFirst ? spent : spent.reversed) {
          refund(each);
        }
        expect(combat.effects, isEmpty);
        expect(combat.spells, isEmpty);
      }
    },
  );

  test('a dying caster gets the bonus Mana back too', () {
    final spent = act(() => combat.spendMana(7));
    combat.currentHealth = 0;
    refund(spent);
    expect((combat.bonusMana, combat.currentMana), (3, 10));
  });

  test('a spell that waited for its upkeep waits for it again', () {
    for (final (left, rounds) in [(0, 0), (1, 1)]) {
      final old = ActiveSpell(spellId: 'levitate', roundsLeft: left, upkeep: 1);
      combat.addSpell(old);
      final spent = act(() => combat.removeSpell(combat.spells.single));
      for (var i = 0; i < rounds; i++) {
        turn.startTurn();
      }

      refund(spent);
      expect(combat.spells.single.roundsLeft, 0);
      combat.removeSpell(combat.spells.single);
    }
  });

  test('initiative keeps no effect of an attack before it, and takes no round '
      'off a spell', () {
    combat
      ..endEncounter()
      ..addSpell(const ActiveSpell(spellId: 'arcane_shield', roundsLeft: 1));
    final spent = act(
      () => combat
        ..removeSpell(combat.spells.single)
        ..addEffect(const CombatEffect(CombatEffectKind.allOutAttack)),
    );
    turn.startTurn(passesRound: false);
    combat.startEncounter();

    refund(spent);
    expect(combat.effects, isEmpty);
    expect(combat.spells.single.roundsLeft, 1);
  });

  test('ends the spell of the cast and gives the one it ended back, less the '
      'turns that have passed', () {
    for (final (turns, left) in [(0, 2), (1, 1), (2, null)]) {
      final old = ActiveSpell(spellId: 'arcane_shield', roundsLeft: 2);
      combat.addSpell(old);
      final result = rolled();
      final spent = act(
        () => combat
          ..removeSpell(combat.spells.single)
          ..addSpell(
            ActiveSpell(
              spellId: 'arcane_shield',
              roundsLeft: 5,
              castId: result.id,
            ),
          ),
        result: result,
      );
      for (var i = 0; i < turns; i++) {
        turn.startTurn();
      }

      refund(spent);
      expect(combat.spells.map((spell) => spell.roundsLeft), [?left]);
      combat.spells.toList().forEach(combat.removeSpell);
    }
  });

  test('ends what the stunt points of the roll bought, in a later turn too, '
      'and nothing else', () {
    final spent = act(() => combat.spendMana(5));
    turn.startTurn();
    combat.startTurn();
    for (final (kind, rollId) in [
      (CombatEffectKind.manaShield, spent.result.id),
      (CombatEffectKind.defensiveStance, 'another roll'),
    ]) {
      combat.addEffect(CombatEffect(kind));
      turn.stuntEffects[kind] = rollId;
    }

    refund(spent);
    expect(combat.effects.map((effect) => effect.kind), [
      CombatEffectKind.defensiveStance,
    ]);
  });

  test('a Charge walks back though an attack before it was taken back', () {
    final strike = act(() => combat.useAction(ActionCost.minor));
    final charge = act(
      () => combat
        ..useAction(ActionCost.major)
        ..payMeters(5, ActionCost.major),
      isCharge: true,
    );
    walk(4);

    refund(strike);
    expect((combat.majorActionsUsed, combat.minorActionsUsed), (1, 0));
    expect(SpentActionService.canWalkBack(combat, charge, turn), isTrue);

    // With the actions left, so it counts as one more.
    walk(9);
    expect(combat.minorActionsUsed, 1);
    expect(SpentActionService.canWalkBack(combat, charge, turn), isFalse);
  });

  test('a minor attack after a Move sends no one back, and leaves the Run that '
      'was walked', () {
    for (final (more, major, minor) in [(3, 0, 1), (10, 1, 0)]) {
      combat.startTurn();
      walk(4);
      final strike = act(
        () => combat
          ..useAction(ActionCost.minor)
          ..settleMove(allowance()),
      );
      expect((combat.majorActionsUsed, combat.minorActionsUsed), (1, 1));
      walk(more);

      expect(SpentActionService.canWalkBack(combat, strike, turn), isFalse);
      refund(strike);
      expect(
        (combat.majorActionsUsed, combat.minorActionsUsed),
        (major, minor),
      );
    }
  });

  group('the action of a Charge', () {
    late SpentAction charge;

    setUp(() {
      charge = act(
        () => combat
          ..useAction(ActionCost.major)
          ..payMeters(5, ActionCost.major),
        isCharge: true,
      );
    });

    test('comes back with its metres before the walk', () {
      refund(charge);
      expect((combat.majorActionsUsed, combat.metersLeft), (0, 0));
    });

    test('comes back after the walk only when the token does', () {
      combat.metersLeft = 1;
      expect(SpentActionService.canWalkBack(combat, charge, turn), isTrue);
      SpentActionService.refundAction(combat, charge, turn);
      expect((combat.majorActionsUsed, combat.metersLeft), (1, 1));

      SpentActionService.refundAction(combat, charge, turn, isBack: true);
      expect((combat.majorActionsUsed, combat.metersLeft), (0, 0));
      expect(combat.metersPaid, 0);
    });

    test('stays spent after Prepare ended the turn', () {
      combat
        ..metersLeft = 1
        ..endTurn();
      turn.actionsMade++;
      SpentActionService.refundAction(combat, charge, turn, isAway: true);
      expect(combat.majorActionsUsed, 1);
    });

    test('stays spent after another action', () {
      combat
        ..metersLeft = 1
        ..useAction(ActionCost.minor);
      turn.actionsMade++;
      expect(SpentActionService.canWalkBack(combat, charge, turn), isFalse);
      refund(charge);
      expect(combat.majorActionsUsed, 1);
    });
  });
}
