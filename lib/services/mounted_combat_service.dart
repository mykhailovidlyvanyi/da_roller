//lib/services/mounted_combat_service.dart

import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/talents/talent_level.dart';

// Bonuses talents give a mounted character.
class MountedCombatService {
  MountedCombatService._();

  static const String mountedCombatStyleId = 'mounted_combat_style';
  static const String ridingId = 'riding';

  /// +1 damage on a hit while mounted, from Mounted Combat Style (Expert).
  static int damageBonus({
    required bool isMounted,
    required List<CharacterTalent> talents,
  }) {
    if (!isMounted) return 0;
    return _has(talents, mountedCombatStyleId, TalentLevel.expert) ? 1 : 0;
  }

  /// +1 Defence while mounted, from Riding (Master).
  static int defenceBonus({
    required bool isMounted,
    required List<CharacterTalent> talents,
  }) {
    if (!isMounted) return 0;
    return _has(talents, ridingId, TalentLevel.master) ? 1 : 0;
  }

  // Whether the character has the talent at [level] or higher.
  static bool _has(
    List<CharacterTalent> talents,
    String talentId,
    TalentLevel level,
  ) {
    return talents.any(
      (talent) =>
          talent.talentId == talentId && talent.level.index >= level.index,
    );
  }
}
