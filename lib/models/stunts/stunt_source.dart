//lib/models/stunts/stunt_source.dart

import 'package:da_roller/models/talents/talent_level.dart';

// What gives a character a lower cost of a stunt, or the stunt itself. Kept as
// ids rather than texts, so it follows the language of the app.
sealed class StuntSource {
  const StuntSource();
}

// A talent, with the rank the character has in it.
class TalentStuntSource extends StuntSource {
  final String talentId;
  final TalentLevel level;

  const TalentStuntSource({required this.talentId, required this.level});
}

// A spell in effect on the character.
class SpellStuntSource extends StuntSource {
  final String spellId;

  const SpellStuntSource(this.spellId);
}

// A power of the character class, with the level that gives it.
class ClassPowerStuntSource extends StuntSource {
  final String classId;
  final int level;

  const ClassPowerStuntSource({required this.classId, required this.level});
}
