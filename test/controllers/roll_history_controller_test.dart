//test/controllers/roll_history_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';

RollRecord _record(
  String characterId,
  List<int> dice, {
  RollOrigin origin = RollOrigin.local,
  RollTarget? target,
  String? id,
  String? askedAttackId,
  bool hidesDetails = false,
}) {
  return RollRecord(
    id: id,
    askedAttackId: askedAttackId,
    hidesDetails: hidesDetails,
    characterId: characterId,
    characterName: characterId,
    origin: origin,
    target: target,
    diceResults: dice,
    totalModifier: 0,
  );
}

void main() {
  group('RollHistoryController', () {
    test('shows a character its own rolls, oldest first', () {
      final history = RollHistoryController();

      history.add(_record('a', [1, 2, 3]));
      history.add(_record('b', [4, 4, 4]));
      history.add(_record('a', [6, 5, 4]));

      expect(history.recordsFor('a').map((record) => record.diceResults), [
        [1, 2, 3],
        [6, 5, 4],
      ]);
      expect(history.recordsFor('b').single.diceResults, [4, 4, 4]);
    });

    test('shows every character the rolls of other players in order', () {
      final history = RollHistoryController();

      history.add(_record('a', [1, 2, 3]));
      history.add(_record('remote', [2, 2, 2], origin: RollOrigin.remote));
      history.add(_record('b', [4, 4, 4]));

      expect(history.recordsFor('a').map((record) => record.characterId), [
        'a',
        'remote',
      ]);
      expect(history.recordsFor('b').map((record) => record.characterId), [
        'remote',
        'b',
      ]);
    });

    test('shows a character the rolls of this device made against them', () {
      final history = RollHistoryController();
      const b = RollTarget(name: 'B', tokenId: 'token-b', characterId: 'b');
      const npc = RollTarget(name: 'Genlock', tokenId: 'genlock');

      history.add(_record('a', [1, 2, 3], target: b));
      history.add(_record('a', [4, 4, 4], target: npc));
      history.add(_record('npc', [5, 5, 5], target: b, hidesDetails: true));

      expect(history.recordsFor('b').map((record) => record.characterId), [
        'a',
        'npc',
      ]);
      expect(history.records, hasLength(3));
    });

    test('answers, moves and takes back an attack without details', () {
      final history = RollHistoryController();
      const b = RollTarget(name: 'B', tokenId: 'token-b', characterId: 'b');

      history.add(
        _record(
          'npc',
          [6, 6, 5],
          id: 'roll',
          askedAttackId: 'first',
          origin: RollOrigin.remote,
          hidesDetails: true,
        ).withoutDetails(),
      );
      history.moveAttack('first', newId: 'second', target: b);
      history.answerAttack('second', true);

      expect(history.records.single.target, b);
      expect(history.records.single.isSuccess, isTrue);
      expect(history.records.single.total, 17);

      history.cancelRoll('roll');
      expect(history.records.single.isCancelled, isTrue);
      expect(history.records.single.total, 17);
    });

    test('shows a note of lost Health to the hero who lost it and the GM', () {
      final history = RollHistoryController();
      const bran = HealthNote(
        name: 'Bran',
        characterId: 'b',
        before: 20,
        damage: 8,
        armor: 3,
        after: 15,
      );
      const genlock = HealthNote(
        name: 'Genlock',
        before: 20,
        damage: 8,
        armor: 3,
        after: 15,
      );

      history.add(bran);
      history.add(genlock);

      expect(history.entriesFor('b'), [bran]);
      expect(history.entriesFor('a'), isEmpty);
      expect(history.entries, [bran, genlock]);
    });

    test('tells listeners about a new roll', () {
      final history = RollHistoryController();
      var notified = 0;
      history.addListener(() => notified++);

      history.add(_record('a', [1, 2, 3]));

      expect(notified, 1);
    });
  });
}
