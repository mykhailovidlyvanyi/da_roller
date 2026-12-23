//lib/controllers/roll_history_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/roll_record.dart';

// One feed of rolls at the table, oldest first: the rolls of the
// characters on this device and the rolls other players send, with the notes
// of this device between them.
class RollHistoryController extends ChangeNotifier {
  final List<HistoryEntry> _entries = [];

  // Which attacks hit, as other devices told, by TurnAttack.id. An answer may
  // come before the roll it is for.
  final Map<String, bool> _hits = {};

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
              (!entry.isGmOnly && entry.target?.characterId == characterId),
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
    notifyListeners();
  }

  // Another device told whether the attack [attackId] hit. Null is no answer:
  // the GM decides.
  void answerAttack(String attackId, bool? isHit) {
    if (isHit == null) return;

    _hits[attackId] = isHit;
    final index = _entries.lastIndexWhere(
      (entry) => entry is RollRecord && entry.askedAttackId == attackId,
    );
    if (index < 0) return;

    _entries[index] = _answered(_entries[index]);
    notifyListeners();
  }

  HistoryEntry _answered(HistoryEntry entry) => switch (entry) {
    RollRecord(:final askedAttackId?) => switch (_hits[askedAttackId]) {
      final isHit? => entry.answered(isHit: isHit),
      null => entry,
    },
    _ => entry,
  };
}
