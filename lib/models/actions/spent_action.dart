//lib/models/actions/spent_action.dart

import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';

// What an attack or a cast that waits for another player took from the one who
// made it, so all of it can be given back when they cancel it, see
// SpentActionService.
class SpentAction {
  final DiceRollResult result;

  // Copies of the combat state just before the action and just after it. What
  // happened later is not in them, so only their difference is given back.
  final CharacterCombat before;
  final CharacterCombat after;

  // The counters of TurnRolls just after the action.
  final int turnNumber;
  final int roundsPassed;
  final int actionsMade;
  final int testsMade;

  // The weapon the shot left unloaded and the stack its ammunition came from.
  final String? unloadedWeaponId;
  final String? ammunitionId;

  // A Charge walks after the attack is rolled, from [cell].
  final bool isCharge;
  final HexCell? cell;

  // The tests a cast asked for, by TestRequest.id.
  final List<String> testIds;

  const SpentAction({
    required this.result,
    required this.before,
    required this.after,
    required this.turnNumber,
    required this.roundsPassed,
    required this.actionsMade,
    required this.testsMade,
    this.unloadedWeaponId,
    this.ammunitionId,
    this.isCharge = false,
    this.cell,
    this.testIds = const [],
  });

  // The metres a Charge gave. Another attack may make a Run of the Move before
  // it, which gives metres too, but those are not its own.
  int get chargeMeters => isCharge ? after.metersPaid - before.metersPaid : 0;
}
