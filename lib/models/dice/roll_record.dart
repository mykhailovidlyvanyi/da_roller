//lib/models/dice/roll_record.dart

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test_event.dart';

// Where a roll was made: on this device, or by another player at the table
// and received from them.
enum RollOrigin { local, remote }

// One line of the roll history: a roll, or a note of this device only.
sealed class HistoryEntry {
  // Whether the turn it was made in was taken back.
  final bool isRewound;

  const HistoryEntry({this.isRewound = false});

  HistoryEntry rewound();
}

// The Health a token lost to a hit, as its sheet or token had it with any
// bonus Health: [before] - ([damage] - [armor]) = [after], or regained:
// [before] + [healing] = [after], less when it is [isFull]. Kept on this device
// and never sent to the table. Seen by the game master and, for a hero, by
// that hero; the players never see the Health of an NPC.
class HealthNote extends HistoryEntry {
  // The label of the token at the time of the hit.
  final String name;

  // The hero who was hit or healed; null for an NPC.
  final String? characterId;

  final int before;
  final int damage;
  final int armor;
  final int after;

  // Null for damage.
  final int? healing;

  // Whether the healing has brought all the Health back.
  final bool isFull;

  const HealthNote({
    required this.name,
    this.characterId,
    required this.before,
    required this.damage,
    required this.armor,
    required this.after,
    super.isRewound,
  }) : healing = null,
       isFull = false;

  const HealthNote.healed({
    required this.name,
    this.characterId,
    required this.before,
    required int this.healing,
    required this.after,
    required this.isFull,
    super.isRewound,
  }) : damage = 0,
       armor = 0;

  @override
  HealthNote rewound() => switch (healing) {
    final healing? => HealthNote.healed(
      name: name,
      characterId: characterId,
      before: before,
      healing: healing,
      after: after,
      isFull: isFull,
      isRewound: true,
    ),
    null => HealthNote(
      name: name,
      characterId: characterId,
      before: before,
      damage: damage,
      armor: armor,
      after: after,
      isRewound: true,
    ),
  };
}

// The Health given to [name] changed nothing, and why. Kept on the device of the one
// who gave it, and does not tell the Health of the target.
class HealthRefusedNote extends HistoryEntry {
  final String name;
  final HealthRefusalReason reason;

  // The hero who cast it; null for an NPC.
  final String? casterId;

  const HealthRefusedNote({
    required this.name,
    required this.reason,
    this.casterId,
    super.isRewound,
  });

  @override
  HealthRefusedNote rewound() => HealthRefusedNote(
    name: name,
    reason: reason,
    casterId: casterId,
    isRewound: true,
  );
}

// The Mana a spell took from [name] or gave them: [before] + [change] = [after], as
// their sheet has it with any bonus Mana. Kept on the device with the sheet, as
// HealthNote.
class ManaNote extends HistoryEntry {
  final String name;

  // Null for an NPC.
  final String? characterId;

  final int before;
  final int change;
  final int after;

  const ManaNote({
    required this.name,
    this.characterId,
    required this.before,
    required this.change,
    required this.after,
    super.isRewound,
  });

  @override
  ManaNote rewound() => ManaNote(
    name: name,
    characterId: characterId,
    before: before,
    change: change,
    after: after,
    isRewound: true,
  );
}

// What else became of a cast, see [SpellNote].
enum SpellNoteKind {
  // Spell Shield of [SpellNote.name] kept the spell off them.
  shielded,

  // [SpellNote.name] has no Mana, so the spell does nothing to them.
  withoutMana,

  // [SpellNote.name] has stopped the spell.
  stopped,

  // The spell was taken off [SpellNote.name].
  dispelled,
}

// Kept on the device of the caster, or on that of the mage whose Spell Shield has paid
// for a zone.
class SpellNote extends HistoryEntry {
  final SpellNoteKind kind;
  final String name;

  // The spell that was taken off, by its id, or the name the game master gave to a
  // magical effect. Null for the other kinds.
  final String? spell;

  // The hero who cast it; null for an NPC.
  final String? casterId;

  const SpellNote({
    required this.kind,
    required this.name,
    this.spell,
    this.casterId,
    super.isRewound,
  });

  @override
  SpellNote rewound() => SpellNote(
    kind: kind,
    name: name,
    spell: spell,
    casterId: casterId,
    isRewound: true,
  );
}

// What a roll sent without its details still tells.
typedef RollSum = ({int total, int diceCount});

// One roll in the roll history. Holds only what the history shows, so rolls
// of other players can be built from what they send, without a DiceRoll.
class RollRecord extends HistoryEntry {
  // DiceRollResult.id. Null for a roll of an older version of the app.
  final String? id;

  final String characterId;

  // Name of the character at the time of the roll.
  final String characterName;

  final RollOrigin origin;

  // What the roll was for; null for a roll of the dice panel itself.
  final DiceRollSubject? subject;

  // Who the roll was made against on the battle map; null for no one.
  final RollTarget? target;

  // Empty for a roll with [sumOnly].
  final List<int> diceResults;

  // Every modifier of the roll summed into one number; 0 for a roll with
  // [sumOnly].
  final int totalModifier;

  // The total the roll had to equal or beat, such as the target number of a
  // spell. Null for a roll without one.
  final int? targetNumber;

  // See DiceRoll.hidesTargetNumber.
  final bool hidesTargetNumber;

  // Set when the roll was made again and replaces the one before it.
  final DiceReroll? reroll;

  // See DiceRoll.askedAttackId, and whether that attack hit, null until the
  // answer comes.
  final String? askedAttackId;
  final bool? isHit;

  // True for a roll whose dice and modifiers only the game master sees. It is
  // sent to the table as [withoutDetails].
  final bool hidesDetails;

  // Set in place of the dice and the modifiers when this device does not know
  // them, see [withoutDetails].
  final RollSum? sumOnly;

  // Whether the one who rolled took the attack or the cast back.
  final bool isCancelled;

  // The turn it was rolled in, see Encounter.turnId. Null out of a fight.
  final String? turnId;

  RollRecord({
    this.id,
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
    this.askedAttackId,
    this.isHit,
    this.hidesDetails = false,
    this.sumOnly,
    this.isCancelled = false,
    this.turnId,
    super.isRewound,
  }) : diceResults = List.unmodifiable(diceResults) {
    if (sumOnly case final sum?) {
      if (diceResults.isNotEmpty || totalModifier != 0 || sum.diceCount < 1) {
        throw ArgumentError('A roll without details has only a sum.');
      }
      return;
    }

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
    bool hidesDetails = false,
    String? turnId,
  }) {
    return RollRecord(
      id: result.id,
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
      askedAttackId: result.roll.askedAttackId,
      isHit: result.answer?.isHit,
      hidesDetails: hidesDetails,
      turnId: turnId,
    );
  }

  // This attack with the answer to it.
  RollRecord answered({required bool isHit}) => _copy(isHit: isHit);

  RollRecord cancelled() => _copy(isHit: isHit, isCancelled: true);

  @override
  RollRecord rewound() => _copy(isHit: isHit, isRewound: true);

  // This roll as the players get it: the dice and the modifiers do not leave
  // the device of the game master.
  RollRecord withoutDetails() =>
      _copy(isHit: isHit, sumOnly: (total: total, diceCount: diceCount));

  RollRecord _copy({
    required bool? isHit,
    RollSum? sumOnly,
    bool? isCancelled,
    bool? isRewound,
  }) => RollRecord(
    id: id,
    characterId: characterId,
    characterName: characterName,
    origin: origin,
    subject: subject,
    target: target,
    diceResults: sumOnly == null ? diceResults : const [],
    totalModifier: sumOnly == null ? totalModifier : 0,
    sumOnly: sumOnly ?? this.sumOnly,
    targetNumber: targetNumber,
    hidesTargetNumber: hidesTargetNumber,
    reroll: reroll,
    askedAttackId: askedAttackId,
    isHit: isHit,
    hidesDetails: hidesDetails,
    isCancelled: isCancelled ?? this.isCancelled,
    turnId: turnId,
    isRewound: isRewound ?? this.isRewound,
  );

  bool get isRemote => origin == RollOrigin.remote;

  int get diceCount => sumOnly?.diceCount ?? diceResults.length;

  int get total =>
      sumOnly?.total ??
      diceResults.fold(0, (sum, value) => sum + value) + totalModifier;

  // True when the total equals or beats the target number, false when it
  // falls short, null for a roll without a target number.
  bool? get isSuccess {
    final targetNumber = this.targetNumber;

    return targetNumber == null ? isHit : total >= targetNumber;
  }
}
