//lib/controllers/npc_roster_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dm/npc.dart';

// The game master's NPCs, one tab each, kept while the app runs.
class NpcRosterController extends ChangeNotifier {
  final List<Npc> _npcs = [];
  int _selectedIndex = 0;

  List<Npc> get npcs => List.unmodifiable(_npcs);

  // Index of the open tab; 0 when there are no NPCs.
  int get selectedIndex => _selectedIndex;

  Npc? get selected => _npcs.isEmpty ? null : _npcs[_selectedIndex];

  // Adds a blank NPC as the last tab and opens it.
  void add() {
    _npcs.add(Npc());
    _selectedIndex = _npcs.length - 1;
    notifyListeners();
  }

  // Adds [npcs] as the last tabs, like ones read from a file, and opens the
  // first of them.
  void addAll(List<Npc> npcs) {
    if (npcs.isEmpty) return;
    _selectedIndex = _npcs.length;
    _npcs.addAll(npcs);
    notifyListeners();
  }

  void select(int index) {
    if (index < 0 || index >= _npcs.length || index == _selectedIndex) return;
    _selectedIndex = index;
    notifyListeners();
  }

  // Moves the tab at [from] so it ends up at [to]. The open NPC stays open.
  void move(int from, int to) {
    if (from < 0 || from >= _npcs.length || to < 0 || to >= _npcs.length) {
      return;
    }
    if (from == to) return;

    final openId = _npcs[_selectedIndex].id;
    _npcs.insert(to, _npcs.removeAt(from));
    _selectedIndex = _npcs.indexWhere((n) => n.id == openId);
    notifyListeners();
  }

  // Replaces the NPC with the same id.
  void update(Npc npc) {
    final index = _npcs.indexWhere((n) => n.id == npc.id);
    if (index == -1) return;
    _npcs[index] = npc;
    notifyListeners();
  }

  // Shows the NPC on the hero sheet, or back in the form. Reads the NPC
  // as it is now, so a value typed just before is kept.
  void setSaved(String id, {required bool saved}) {
    final index = _npcs.indexWhere((n) => n.id == id);
    if (index == -1) return;
    _npcs[index] = _npcs[index].copyWith(isSaved: saved);
    notifyListeners();
  }

  // Removes an NPC and opens the tab that takes its place, or the one
  // before it when it was the last.
  void remove(String id) {
    final index = _npcs.indexWhere((n) => n.id == id);
    if (index == -1) return;
    _npcs.removeAt(index);

    if (_selectedIndex > index || _selectedIndex >= _npcs.length) {
      _selectedIndex = _npcs.isEmpty ? 0 : _selectedIndex - 1;
    }
    notifyListeners();
  }
}
