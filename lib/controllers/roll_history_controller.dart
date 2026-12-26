//lib/controllers/roll_history_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// One feed of rolls at the table, oldest first: the rolls of the
// characters on this device and the rolls other players send, with the notes
// of this device between them.
class RollHistoryController extends ChangeNotifier {
  final List<HistoryEntry> _entries = [];

  // The turn each of [_entries] was added in, see Encounter.turnId. Null out of a
  // fight.
  final List<String?> _turnIds = [];

  // The turn that goes on in the fight on the battle map.
  String? turnId;

  // Which attacks hit, as other devices told, by TurnAttack.id. An answer may
  // come before the roll it is for.
  final Map<String, bool> _hits = {};

  // The rolls taken back, by RollRecord.id, which may come before the roll too.
  final Set<String> _cancelledIds = {};

  // Every line, oldest first: what the game master's screen shows.
  List<HistoryEntry> get entries => List.unmodifiable(_entries);

  // Every roll, oldest first.
  List<RollRecord> get records =>
      List.unmodifiable(_entries.whereType<RollRecord>());

  // What the history of a character shows: its own rolls, the rolls of
  // other players and the rolls made against it, and the notes of the
  // Health it lost. Other rolls of the other characters on this device are
  // left out.
  List<HistoryEntry> entriesFor(String characterId) => List.unmodifiable(
    _entries.where(
      (entry) => switch (entry) {
        RollRecord() =>
          entry.isRemote ||
              entry.characterId == characterId ||
              entry.target?.characterId == characterId,
        HealthNote() => entry.characterId == characterId,
      },
    ),
  );

  // The rolls of [entriesFor].
  List<RollRecord> recordsFor(String characterId) =>
      List.unmodifiable(entriesFor(characterId).whereType<RollRecord>());

  // Adds a roll made on this device or received from another player, or a
  // note of this device.
  void add(HistoryEntry entry) {
    _entries.add(_answered(entry));
    _turnIds.add(turnId);
    notifyListeners();
  }

  // The turn [turnId] was taken back, with all that was rolled in it.
  void rewindTurn(String turnId) {
    var hasChanged = false;
    for (final (index, entry) in _entries.indexed) {
      if (_turnIds[index] != turnId || entry.isRewound) continue;

      _entries[index] = entry.rewound();
      hasChanged = true;
    }
    if (hasChanged) notifyListeners();
  }

  // Whether the roll [rollId] was made in a turn that was taken back.
  bool isRewound(String rollId) =>
      records.any((record) => record.id == rollId && record.isRewound);

  // Another device told whether the attack [attackId] hit. Null is no answer:
  // the GM decides.
  void answerAttack(String attackId, bool? isHit) {
    if (isHit == null) return;

    _hits[attackId] = isHit;
    _change((record) => record.askedAttackId == attackId, _answered);
  }

  // The one who made the roll took the attack or the cast back.
  void cancelRoll(String rollId) {
    if (!_cancelledIds.add(rollId)) return;

    _change((record) => record.id == rollId, _answered);
  }

  // The attack [attackId] was moved to another target, under the id [newId].
  void moveAttack(
    String attackId, {
    required String newId,
    required RollTarget target,
  }) => _change(
    (record) => record.askedAttackId == attackId,
    (record) => _answered(record.moved(attackId: newId, target: target)),
  );

  void _change(
    bool Function(RollRecord record) test,
    HistoryEntry Function(RollRecord record) change,
  ) {
    final index = _entries.lastIndexWhere(
      (entry) => entry is RollRecord && test(entry),
    );
    if (index < 0) return;

    _entries[index] = change(_entries[index] as RollRecord);
    notifyListeners();
  }

  HistoryEntry _answered(HistoryEntry entry) => switch (entry) {
    RollRecord(:final id?) when _cancelledIds.contains(id) => entry.cancelled(),
    RollRecord(:final askedAttackId?) => switch (_hits[askedAttackId]) {
      final isHit? => entry.answered(isHit: isHit),
      null => entry,
    },
    _ => entry,
  };
}
