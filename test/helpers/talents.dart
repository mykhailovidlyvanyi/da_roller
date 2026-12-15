//test/helpers/talents.dart

import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';

/// [talentId] with every rank up to [level], as a character gains them.
List<CharacterTalent> talentUpTo(String talentId, TalentLevel level) => [
  for (final rank in TalentLevel.values.take(level.index + 1))
    CharacterTalent(
      talentId: talentId,
      level: rank,
      source: const CharacterTalentSource(
        type: CharacterTalentSourceType.other,
        id: 'test',
      ),
    ),
];
