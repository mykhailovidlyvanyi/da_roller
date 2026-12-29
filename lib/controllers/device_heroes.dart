//lib/controllers/device_heroes.dart

import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/character/character.dart';

// The heroes whose sheets this device holds, for the screens beside the list of
// the characters, which keeps them.
class DeviceHeroes {
  // Set by the list while it is there.
  Character? Function(String characterId)? source;

  // All of them, those off the battle map too. Set together with [source].
  List<Character> Function()? everyone;

  List<Character> get all => everyone?.call() ?? const [];

  // Null for a hero of another device.
  Character? byId(String characterId) => source?.call(characterId);

  // Set together with [source]: keeps the hero as they are now, and gives what
  // they rolled this turn.
  void Function(Character hero)? onChanged;
  TurnRolls Function(String characterId)? turnRolls;

  // Set by SpellEffectsController: gives a hero what the spells on their token do,
  // and hears of every change of a sheet.
  Character Function(Character hero)? prepare;
  void Function(Character hero)? onKept;

  void update(Character hero) => onChanged?.call(hero);

  TurnRolls? turnRollsOf(String characterId) => turnRolls?.call(characterId);
}
