//lib/services/shield_defence_service.dart

import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/talents/talent_level.dart';

// The Defence bonus an equipped shield gives.
class ShieldDefenceService {
  ShieldDefenceService._();

  static const String weaponAndShieldStyleId = 'weapon_and_shield_style';

  // TODO: Check against the rulebook what a shield gives without Weapon and
  // Shield Style. The +1 cap comes from Fantasy AGE notes, not from the
  // Dragon Age RPG book; the book may instead forbid medium and heavy
  // shields without the talent.

  /// The most a shield adds to Defence without Weapon and Shield Style.
  static const int untrainedMaxBonus = 1;

  /// Defence bonus of [shield], or 0 without a shield. Without Weapon and
  /// Shield Style a shield gives at most +1. Novice gives the full bonus of
  /// the shield, and Master adds +1 to it.
  static int bonus({
    required Shield? shield,
    required List<CharacterTalent> talents,
  }) {
    if (shield == null) return 0;

    final full = shield.defenseBonus < 0 ? 0 : shield.defenseBonus;
    final level = styleLevel(talents);

    if (level == null) {
      return full < untrainedMaxBonus ? full : untrainedMaxBonus;
    }
    return level == TalentLevel.master ? full + 1 : full;
  }

  /// Highest rank of Weapon and Shield Style, or null without the talent.
  static TalentLevel? styleLevel(List<CharacterTalent> talents) {
    TalentLevel? best;

    for (final talent in talents) {
      if (talent.talentId != weaponAndShieldStyleId) continue;
      if (best == null || talent.level.index > best.index) {
        best = talent.level;
      }
    }
    return best;
  }
}
