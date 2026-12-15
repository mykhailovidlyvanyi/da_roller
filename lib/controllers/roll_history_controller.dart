//lib/controllers/roll_history_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/roll_record.dart';

// One feed of rolls at the table, oldest first: the rolls of the
// characters on this device and the rolls other players send.
class RollHistoryController extends ChangeNotifier {
  final List<RollRecord> _records = [];

  // Every roll, oldest first: what the game master's screen shows.
  List<RollRecord> get records => List.unmodifiable(_records);

  // What the history of a character shows: its own rolls and the rolls of
  // other players. Rolls of the other characters on this device are left
  // out.
  List<RollRecord> recordsFor(String characterId) => List.unmodifiable(
    _records.where(
      (record) => record.isRemote || record.characterId == characterId,
    ),
  );

  // Adds a roll made on this device or received from another player.
  void add(RollRecord record) {
    _records.add(record);
    notifyListeners();
  }
}
