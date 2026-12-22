//lib/controllers/device_heroes.dart

import 'package:da_roller/models/character/character.dart';

// The heroes whose sheets this device holds, for the screens beside the list of
// the characters, which keeps them.
class DeviceHeroes {
  // Set by the list while it is there.
  Character? Function(String characterId)? source;

  // Null for a hero of another device.
  Character? byId(String characterId) => source?.call(characterId);
}
