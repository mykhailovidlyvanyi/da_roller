//lib/services/spent_action_service.dart

import 'dart:math';

import 'package:da_roller/models/actions/spent_action.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/services/active_spell_service.dart';

// Gives back what a cancelled attack or cast took. Mana, ammunition and a
// loaded weapon always come back, the action and the effects it ended only in
// the same turn. What happened since then stays as it is.
class SpentActionService {
  SpentActionService._();

  static bool _isSameTurn(
    CharacterCombat now,
    SpentAction spent,
    TurnRolls t,
  ) =>
      t.turnNumber == spent.turnNumber &&
      now.isInEncounter == spent.after.isInEncounter;

  // No other action was taken since, except for a walk with the metres it gave.
  static bool _isLast(CharacterCombat now, SpentAction spent, TurnRolls turn) =>
      _isSameTurn(now, spent, turn) && turn.actionsMade == spent.actionsMade;

  static int _walked(CharacterCombat combat) =>
      combat.metersPaid - combat.metersLeft;

  // Whether the character has walked with the metres the action gave. The action
  // comes back only together with their token then.
  static bool hasWalked(
    CharacterCombat now,
    SpentAction spent,
    TurnRolls turn,
  ) =>
      _isSameTurn(now, spent, turn) &&
      spent.chargeMeters > 0 &&
      _walked(now) != _walked(spent.after);

  // The same when the metres do not tell: the table has not confirmed the walk
  // yet, or the turn was ended since. [isAway] tells that the token stands
  // somewhere else.
  static bool _isMoved(
    CharacterCombat now,
    SpentAction spent,
    TurnRolls turn, {
    required bool isAway,
  }) =>
      hasWalked(now, spent, turn) ||
      isAway && _isSameTurn(now, spent, turn) && spent.chargeMeters > 0;

  // Whether the token may go back to where it stood.
  static bool canWalkBack(
    CharacterCombat now,
    SpentAction spent,
    TurnRolls turn, {
    bool isAway = false,
  }) => _isLast(now, spent, turn) && _isMoved(now, spent, turn, isAway: isAway);

  // Everything but the action itself, see [refundAction]. The combat state is
  // changed in place, as everywhere.
  static Character refund(
    Character character,
    SpentAction spent,
    TurnRolls turn,
  ) {
    final combat = character.combat;
    final SpentAction(:before, :after) = spent;

    combat.returnBonusMana(before.bonusMana - after.bonusMana);
    if (combat.currentMana case final mana?) {
      combat.currentMana =
          mana + (before.currentMana ?? 0) - (after.currentMana ?? 0);
    }

    _refundSpells(combat, spent, turn);
    turn.stuntEffects.removeWhere((kind, rollId) {
      if (rollId != spent.result.id) return false;

      combat.removeEffect(kind);
      return true;
    });
    _refundEffects(combat, spent, turn);

    if (spent.unloadedWeaponId case final weaponId?
        // Unless it was shot again since.
        when turn.lastShots[weaponId] == spent.result.id) {
      combat.reloadWeapon(weaponId);
    }

    final inventory = character.inventory;
    return character.copyWith(
      combat: combat,
      inventory: spent.ammunitionId == null
          ? inventory
          : inventory.copyWith(
              ammunitionStorage: AmmunitionStorage(
                stacks: [
                  for (final stack in inventory.ammunitionStorage.stacks)
                    stack.id == spent.ammunitionId
                        ? AmmunitionStack(
                            id: stack.id,
                            ammunition: stack.ammunition,
                            quantity: stack.quantity + 1,
                          )
                        : stack,
                ],
              ),
            ),
    );
  }

  static void _refundSpells(
    CharacterCombat combat,
    SpentAction spent,
    TurnRolls turn,
  ) {
    turn.cancelledCasts.add(spent.result.id);
    for (final spell in combat.spells) {
      if (spell.castId == spent.result.id) combat.removeSpell(spell);
    }

    // The spells the cast ended go on, less the rounds that have passed. One at
    // 0 waits for its upkeep.
    final rounds = turn.roundsPassed - spent.roundsPassed;
    for (final spell in spent.before.spells) {
      if (spent.after.spells.any((other) => identical(other, spell))) continue;
      if (turn.cancelledCasts.contains(spell.castId)) continue;
      if (combat.spells.any(
        (other) => ActiveSpellService.replaces(other, spell),
      )) {
        continue;
      }

      final left = spell.roundsLeft;
      if (left == null) {
        combat.addSpell(spell);
      } else if (left > rounds || left == rounds && spell.canExtend) {
        combat.addSpell(spell.copyWith(roundsLeft: left - rounds));
      }
    }
  }

  static void _refundEffects(
    CharacterCombat combat,
    SpentAction spent,
    TurnRolls turn,
  ) {
    final SpentAction(:before, :after) = spent;

    for (final effect in after.effects) {
      final isStarted = !before.effects.any((e) => identical(e, effect));
      if (isStarted) turn.cancelledEffects.add(effect);
      if (isStarted && combat.effects.any((e) => identical(e, effect))) {
        combat.removeEffect(effect.kind);
      }
    }
    // A test ends some of them too.
    if (!_isLast(combat, spent, turn) || turn.testsMade != spent.testsMade) {
      return;
    }

    for (final effect in before.effects) {
      final hasEnded = !after.effects.any((other) => identical(other, effect));
      final isAgain = combat.effects.any(
        (other) => other.kind.actionId == effect.kind.actionId,
      );
      if (hasEnded && !isAgain && !turn.cancelledEffects.contains(effect)) {
        combat.addEffect(effect);
      }
    }
  }

  // Gives the action back in the same turn. After a walk with its metres it
  // does so only when the token [isBack] where it stood. For [isAway] see
  // [_isMoved].
  static void refundAction(
    CharacterCombat combat,
    SpentAction spent,
    TurnRolls turn, {
    bool isAway = false,
    bool isBack = false,
  }) {
    if (!_isSameTurn(combat, spent, turn)) return;

    final SpentAction(:before, :after) = spent;
    if (isBack && !_isLast(combat, spent, turn)) return;
    if (!isBack && _isMoved(combat, spent, turn, isAway: isAway)) return;
    if (hasWalked(combat, spent, turn)) {
      combat
        ..metersLeft = combat.metersPaid - _walked(after)
        ..runMetersLeft =
            combat.runMetersPaid - (after.runMetersPaid - after.runMetersLeft)
        ..hasHalfMoveLeft = after.hasHalfMoveLeft;
    }

    // The attack made a Run of the Move before it, and the character has walked
    // further than the Move went. So the Run stays, and only the minor action
    // of the attack comes back.
    if (!spent.isCharge &&
        after.metersPaid > before.metersPaid &&
        _walked(combat) >
            combat.metersPaid - (after.metersPaid - before.metersPaid)) {
      combat.minorActionsUsed = max(0, combat.minorActionsUsed - 1);
      return;
    }

    int less(int now, int before, int after) => max(0, now - (after - before));
    combat
      ..majorActionsUsed = less(
        combat.majorActionsUsed,
        before.majorActionsUsed,
        after.majorActionsUsed,
      )
      ..minorActionsUsed = less(
        combat.minorActionsUsed,
        before.minorActionsUsed,
        after.minorActionsUsed,
      )
      ..metersLeft = less(
        combat.metersLeft,
        before.metersLeft,
        after.metersLeft,
      )
      ..metersPaid = less(
        combat.metersPaid,
        before.metersPaid,
        after.metersPaid,
      )
      ..runMetersLeft = less(
        combat.runMetersLeft,
        before.runMetersLeft,
        after.runMetersLeft,
      )
      ..runMetersPaid = less(
        combat.runMetersPaid,
        before.runMetersPaid,
        after.runMetersPaid,
      );
    if (before.canMoveBecomeRun && !after.canMoveBecomeRun) {
      combat.canMoveBecomeRun = true;
    }
  }
}
