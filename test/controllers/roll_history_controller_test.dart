//test/controllers/roll_history_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/dice/roll_record.dart';

RollRecord _record(
  String characterId,
  List<int> dice, {
  RollOrigin origin = RollOrigin.local,
}) {
  return RollRecord(
    characterId: characterId,
    characterName: characterId,
    origin: origin,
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

    test('tells listeners about a new roll', () {
      final history = RollHistoryController();
      var notified = 0;
      history.addListener(() => notified++);

      history.add(_record('a', [1, 2, 3]));

      expect(notified, 1);
    });
  });
}
