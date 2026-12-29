//lib/models/dm/npc_copy.dart

import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dm/npc.dart';

// How one copy of an NPC on the battle map is doing: its turn, effects and
// spells, Mana, ammunition and the weapon in its hands. The rest, what the NPC
// is and has, is shared by all its copies, and so is what the game master
// added by hand to its ratings. The Health is on the token, as the players
// change it.
class NpcCopy {
  final String npcId;
  final CharacterCombat _combat;

  // The most Mana the NPC had when this was kept. Once the NPC has another
  // one, the copy gets it too.
  final int? _npcMaxMana;

  // The quantities of the stacks, by their ids.
  final Map<String, int> _ammunition;
  final bool _isBowInHands;

  NpcCopy._(Npc npc, {required this._combat, required this._npcMaxMana})
    : npcId = npc.id,
      _ammunition = {
        for (final stack in _stacksOf(npc)) stack.id: stack.quantity,
      },
      _isBowInHands = npc.character.equipment.isBowInHands;

  // A new copy has all the NPC has now, but no encounter behind it.
  factory NpcCopy.of(Npc npc) => NpcCopy._(
    npc,
    combat: npc.character.combat.copyWith()
      ..hitsTaken = 0
      ..endEncounter(),
    npcMaxMana: npc.character.combat.maxMana,
  );

  static List<AmmunitionStack> _stacksOf(Npc npc) =>
      npc.character.inventory.ammunitionStorage.stacks;

  static Npc _with(
    Npc npc, {
    required CharacterCombat combat,
    required Map<String, int> ammunition,
    required bool isBowInHands,
  }) {
    final character = npc.character;

    return npc.copyWith(
      character: character.copyWith(
        combat: combat,
        inventory: character.inventory.copyWith(
          ammunitionStorage: AmmunitionStorage(
            stacks: [
              for (final stack in _stacksOf(npc))
                AmmunitionStack(
                  id: stack.id,
                  ammunition: stack.ammunition,
                  quantity: ammunition[stack.id] ?? stack.quantity,
                  purchasedQuantity: stack.purchasedQuantity,
                ),
            ],
          ),
        ),
        equipment: character.equipment.copyWith(isBowInHands: isBowInHands),
      ),
    );
  }

  // Its Mana, or a new most Mana of [npc] less what this copy has spent.
  ({int? max, int? current}) _manaOf(Npc npc) {
    final max = npc.character.combat.maxMana;
    final ownMax = _combat.maxMana;
    final current = _combat.currentMana;
    if (max == _npcMaxMana) return (max: ownMax, current: current);

    final spent = ownMax == null || current == null ? 0 : ownMax - current;
    return (max: max, current: max == null ? null : max - spent);
  }

  // [npc] as this copy, which stands on the map as [token].
  Npc applyTo(Npc npc, BattleMapToken token) => _with(
    npc,
    // Its own, as the sheet changes it in place.
    combat: _combat.copyWith(
      maxHealth: token.maxHealth,
      currentHealth: token.health,
      mana: _manaOf(npc),
      customValues: npc.character.combat.customValues,
    ),
    ammunition: _ammunition,
    isBowInHands: _isBowInHands,
  );

  // Takes [changed], a copy of [npc] as [applyTo] gave it and the sheet then
  // changed, apart into what all copies share and what is its own.
  static ({Npc npc, NpcCopy copy}) split(Npc changed, {required Npc npc}) => (
    npc: _with(
      changed,
      combat: npc.character.combat.copyWith(
        customValues: changed.character.combat.customValues,
      ),
      ammunition: {
        for (final stack in _stacksOf(npc)) stack.id: stack.quantity,
      },
      isBowInHands: npc.character.equipment.isBowInHands,
    ),
    copy: NpcCopy._(
      changed,
      combat: changed.character.combat.copyWith(),
      npcMaxMana: npc.character.combat.maxMana,
    ),
  );
}
