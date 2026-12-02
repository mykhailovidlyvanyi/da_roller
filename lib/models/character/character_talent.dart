//lib/models/character/character_talent.dart

import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';

class CharacterTalent {
  final String talentId;
  final TalentLevel level;
  final CharacterTalentSource source;

  const CharacterTalent({
    required this.talentId,
    required this.level,
    required this.source,
  });
}
