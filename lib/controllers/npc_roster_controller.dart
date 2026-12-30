//lib/controllers/npc_roster_controller.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/dm/npc_copy.dart';
import 'package:da_roller/models/dm/spared_hit.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/mana_service.dart';

// The game master's NPCs, one tab each, kept while the app runs.
class NpcRosterController extends ChangeNotifier {
  final List<Npc> _npcs = [];
  int _selectedIndex = 0;

  // How the copies on the battle map are doing, by the ids of their tokens.
  // One stays after its token leaves the map, as a rewind of the turn may
  // bring it back.
  final Map<String, NpcCopy> _copies = {};
  final Map<String, TurnRolls> _turnRolls = {};

  // The last attack or cast of the NPCs and the NPC that made it, while its stunt
  // points wait for the device of its target, see TurnRolls.stuntsAwaited. One
  // for all, as the NPCs share the dice panel.
  ({String npcId, DiceRollResult result})? stuntsAwaited;

  // Hears how much bonus Health the hits of the turn [turnId] took from the copy
  // [tokenId], below 0 when a reroll gave some back.
  void Function(String tokenId, int bonusLost, String? turnId)? onBonusLost;

  // Hears of Mana that came to a copy or left it, before the copy changes. [replaced]
  // is what the change it takes the place of took.
  void Function(ManaChanged change, {ManaTook? replaced})? onManaChanged;

  // Hears of a hit of an ordinary weapon that has not hurt a spirit.
  void Function(SparedHit hit)? onHitSpared;

  // Hears of a spell that knocks a copy down, before the copy changes.
  void Function(KnockedDown knock)? onFall;

  // Set by SpellEffectsController: gives a copy what the spells on its token do, and
  // hears of every change of its sheet.
  Npc Function(Npc npc, BattleMapToken token)? prepareCopy;
  void Function(String tokenId, Character character)? onCopyKept;

  List<Npc> get npcs => List.unmodifiable(_npcs);

  // Index of the open tab; 0 when there are no NPCs.
  int get selectedIndex => _selectedIndex;

  Npc? get selected => _npcs.isEmpty ? null : _npcs[_selectedIndex];

  Npc? npcById(String id) => _npcs.firstWhereOrNull((npc) => npc.id == id);

  // Starts the copy [tokenId] with what the NPC has now. Later changes of its
  // sheet, such as spent Mana, are not those of the copy.
  void startCopy(String tokenId, Npc npc) => _copies[tokenId] = NpcCopy.of(npc);

  // The NPC as the copy that [token] is, or null when it is not here.
  Npc? copyOf(BattleMapToken token) {
    final npc = npcById(token.sourceId);
    if (npc == null) return null;

    final copy = (_copies[token.id] ??= NpcCopy.of(npc)).applyTo(npc, token);
    return prepareCopy?.call(copy, token) ?? copy;
  }

  // Keeps [changed], what [copyOf] gave for the token and the sheet changed:
  // the state for this copy alone, the rest for the NPC. The Health is that of
  // the token, so the caller sets it there.
  void updateCopy(String tokenId, Npc changed) {
    final npc = npcById(changed.id);
    if (npc == null) return;

    final split = NpcCopy.split(changed, npc: npc);
    _copies[tokenId] = split.copy;
    update(split.npc);
    onCopyKept?.call(tokenId, changed.character);
  }

  // What the copy [tokenId] rolled this turn. It stays while another one acts.
  TurnRolls turnRollsOf(String tokenId) =>
      _turnRolls.putIfAbsent(tokenId, TurnRolls.new);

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

  // Replaces the NPC with the same id. What spells add to its attributes is not its
  // own, see CharacterAttribute.effects.
  void update(Npc npc) {
    final index = _npcs.indexWhere((n) => n.id == npc.id);
    if (index == -1) return;
    final character = ActiveSpellService.withoutAttributeEffects(npc.character);
    _npcs[index] = identical(character, npc.character)
        ? npc
        : npc.copyWith(character: character);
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
    _turnRolls.removeWhere((tokenId, _) => _copies[tokenId]?.npcId == id);
    _copies.removeWhere((_, copy) => copy.npcId == id);

    if (_selectedIndex > index || _selectedIndex >= _npcs.length) {
      _selectedIndex = _npcs.isEmpty ? 0 : _selectedIndex - 1;
    }
    notifyListeners();
  }
}
