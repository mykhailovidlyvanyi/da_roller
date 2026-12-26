//lib/models/character/character_turn_state.dart

import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';

// What a turn may change of a character, kept to be brought back when the turn
// is taken back: Health and Mana with the most of them, the values set by hand,
// effects, spells, actions, ammunition and the bow in their hands. Notes, money,
// items, the level and the attributes stay as they are by then.
class CharacterTurnState {
  final CharacterCombat _combat;

  // By their ids.
  final Map<String, AmmunitionStack> _stacks;
  final bool _isBowInHands;

  // The combat state is changed in place, so this has its own.
  CharacterTurnState.of(Character character)
    : _combat = character.combat.copyWith(),
      _stacks = {
        for (final stack in character.inventory.ammunitionStorage.stacks)
          stack.id: stack,
      },
      _isBowInHands = character.equipment.isBowInHands;

  Character applyTo(Character character) {
    final inventory = character.inventory;

    return character.copyWith(
      combat: _combat.copyWith(),
      inventory: inventory.copyWith(
        ammunitionStorage: AmmunitionStorage(
          stacks: [
            for (final stack in inventory.ammunitionStorage.stacks)
              _stacks[stack.id] ?? stack,
          ],
        ),
      ),
      equipment: character.equipment.copyWith(isBowInHands: _isBowInHands),
    );
  }
}
