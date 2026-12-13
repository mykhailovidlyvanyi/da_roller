//test/models/dice/roll_record_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';

void main() {
  group('RollRecord', () {
    test('takes a local roll from its result', () {
      final record = RollRecord.local(
        characterId: 'a',
        characterName: 'Aria',
        result: DiceRollResult(
          roll: const DiceRoll(
            type: DiceRollType.attribute,
            diceCount: 3,
            modifier: 2,
            extraModifier: 2,
            bonusModifier: -1,
            subject: AttributeRollSubject('STRENGTH'),
          ),
          diceResults: [3, 5, 6],
        ),
      );

      expect(record.origin, RollOrigin.local);
      expect(record.isRemote, isFalse);
      expect(record.subject, isA<AttributeRollSubject>());
      expect(record.diceResults, [3, 5, 6]);
      expect(record.totalModifier, 3);
      expect(record.total, 17);
    });

    test('builds a roll of another player from what it sent', () {
      final record = RollRecord(
        characterId: 'b',
        characterName: 'Bran',
        origin: RollOrigin.remote,
        subject: const AttackRollSubject(weaponName: 'Axe'),
        diceResults: [1, 2, 3],
        totalModifier: 4,
      );

      expect(record.isRemote, isTrue);
      expect(record.total, 10);
    });

    test('takes the target number of a local roll', () {
      final record = RollRecord.local(
        characterId: 'a',
        characterName: 'Aria',
        result: DiceRollResult(
          roll: const DiceRoll(
            type: DiceRollType.spellcasting,
            diceCount: 3,
            modifier: 2,
            targetNumber: 13,
            subject: SpellcastingRollSubject('heal'),
          ),
          diceResults: [3, 4, 4],
        ),
      );

      expect(record.targetNumber, 13);
      expect(record.isSuccess, isTrue);
    });

    test('succeeds on reaching the target number and fails below it', () {
      RollRecord withModifier(int modifier, {int? targetNumber = 10}) =>
          RollRecord(
            characterId: 'b',
            characterName: 'Bran',
            origin: RollOrigin.remote,
            diceResults: [3, 3, 3],
            totalModifier: modifier,
            targetNumber: targetNumber,
          );

      expect(withModifier(1).isSuccess, isTrue);
      expect(withModifier(0).isSuccess, isFalse);
      expect(withModifier(5, targetNumber: null).isSuccess, isNull);
    });

    test('rejects dice outside 1 to 6 and rolls without dice', () {
      RollRecord withDice(List<int> dice) => RollRecord(
        characterId: 'b',
        characterName: 'Bran',
        origin: RollOrigin.remote,
        diceResults: dice,
        totalModifier: 0,
      );

      expect(() => withDice([]), throwsArgumentError);
      expect(() => withDice([0, 2, 3]), throwsArgumentError);
      expect(() => withDice([7]), throwsArgumentError);
    });
  });
}
