//lib/models/dice/roll_record.dart

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// Where a roll was made: on this device, or by another player at the table
// and received from them.
enum RollOrigin { local, remote }

// One line of the roll history: a roll, or a note of this device only.
sealed class HistoryEntry {
  const HistoryEntry();
}

// The Health a token lost to a hit, as its sheet or token had it with any
// bonus Health: [before] - ([damage] - [armor]) = [after]. Kept on this device
// and never sent to the table. Seen by the game master and, for a hero, by
// that hero; the players never see the Health of an NPC.
class HealthNote extends HistoryEntry {
  // The label of the token at the time of the hit.
  final String name;

  // The hero who was hit; null for an NPC.
  final String? characterId;

  final int before;
  final int damage;
  final int armor;
  final int after;

  const HealthNote({
    required this.name,
    this.characterId,
    required this.before,
    required this.damage,
    required this.armor,
    required this.after,
  });
}

// One roll in the roll history. Holds only what the history shows, so rolls
// of other players can be built from what they send, without a DiceRoll.
class RollRecord extends HistoryEntry {
  final String characterId;

  // Name of the character at the time of the roll.
  final String characterName;

  final RollOrigin origin;

  // What the roll was for; null for a roll of the dice panel itself.
  final DiceRollSubject? subject;

  // Who the roll was made against on the battle map; null for no one.
  final RollTarget? target;

  final List<int> diceResults;

  // Every modifier of the roll summed into one number.
  final int totalModifier;

  // The total the roll had to equal or beat, such as the target number of a
  // spell. Null for a roll without one.
  final int? targetNumber;

  // See DiceRoll.hidesTargetNumber.
  final bool hidesTargetNumber;

  // Set when the roll was made again and replaces the one before it.
  final DiceReroll? reroll;

  // True for a roll only the game master sees: one of an NPC whose rolls
  // are hidden from the players. Such a roll is never sent to the table.
  final bool isGmOnly;

  RollRecord({
    required this.characterId,
    required this.characterName,
    required this.origin,
    this.subject,
    this.target,
    required List<int> diceResults,
    required this.totalModifier,
    this.targetNumber,
    this.hidesTargetNumber = false,
    this.reroll,
    this.isGmOnly = false,
  }) : diceResults = List.unmodifiable(diceResults) {
    if (diceResults.isEmpty) {
      throw ArgumentError('A roll needs at least one die.');
    }

    if (diceResults.any((value) => value < 1 || value > 6)) {
      throw ArgumentError('Each die result must be between 1 and 6.');
    }
  }

  // A roll made on this device.
  factory RollRecord.local({
    required String characterId,
    required String characterName,
    required DiceRollResult result,
    bool isGmOnly = false,
  }) {
    return RollRecord(
      characterId: characterId,
      characterName: characterName,
      origin: RollOrigin.local,
      subject: result.roll.subject,
      target: result.roll.target,
      diceResults: result.diceResults,
      totalModifier: result.roll.totalModifier,
      targetNumber: result.roll.targetNumber,
      hidesTargetNumber: result.roll.hidesTargetNumber,
      reroll: result.roll.reroll,
      isGmOnly: isGmOnly,
    );
  }

  bool get isRemote => origin == RollOrigin.remote;

  int get total =>
      diceResults.fold(0, (sum, value) => sum + value) + totalModifier;

  // True when the total equals or beats the target number, false when it
  // falls short, null for a roll without a target number.
  bool? get isSuccess {
    final targetNumber = this.targetNumber;

    return targetNumber == null ? null : total >= targetNumber;
  }
}
