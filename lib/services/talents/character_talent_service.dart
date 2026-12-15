//lib/services/talents/character_talent_service.dart

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/talents/talent_level.dart';

class CharacterTalentService {
  /// The highest rank the character has in [talentId], or null without the
  /// talent.
  static TalentLevel? highestLevel(
    List<CharacterTalent> talents,
    String talentId,
  ) {
    TalentLevel? best;

    for (final talent in talents) {
      if (talent.talentId != talentId) continue;
      if (best == null || talent.level.index > best.index) {
        best = talent.level;
      }
    }

    return best;
  }

  /// Whether the character has [talentId] at [level] or higher.
  static bool hasLevel(
    List<CharacterTalent> talents,
    String talentId,
    TalentLevel level,
  ) {
    final best = highestLevel(talents, talentId);

    return best != null && best.index >= level.index;
  }

  static List<CharacterTalent> syncClassTalents({
    required List<CharacterTalent> currentTalents,
    required String? characterClassId,
    required CharacterClassSelection classSelection,
  }) {
    // Preserve talents obtained from sources other than class powers.
    final talents = currentTalents
        .where(
          (talent) =>
              talent.source.type != CharacterTalentSourceType.classPower,
        )
        .toList();

    if (characterClassId == null) {
      return List.unmodifiable(talents);
    }

    CharacterClass? selectedClass;

    for (final characterClass in characterClassData) {
      if (characterClass.id == characterClassId) {
        selectedClass = characterClass;
        break;
      }
    }

    if (selectedClass == null) {
      return List.unmodifiable(talents);
    }

    // Powers of higher levels come with level up, see
    // CharacterLevelService.
    for (final power in selectedClass.powersAt(1)) {
      final rank = power.rank;

      if (rank == null) {
        continue;
      }

      final grantedTalentIds = <String>[];

      if (power.talentId != null) {
        grantedTalentIds.add(power.talentId!);
      }

      if (power.selectionOptions.isNotEmpty) {
        final selectedTalentIds = classSelection
            .selectionsFor(power.id)
            .where(power.selectionOptions.contains);

        grantedTalentIds.addAll(selectedTalentIds);
      }

      for (final talentId in grantedTalentIds) {
        talents.add(
          CharacterTalent(
            talentId: talentId,
            level: rank,
            source: CharacterTalentSource(
              type: CharacterTalentSourceType.classPower,
              id: power.id,
            ),
          ),
        );
      }
    }

    return List.unmodifiable(talents);
  }
}
