//lib/models/spells/spell_prerequisite.dart

import 'package:da_roller/models/talents/talent_level.dart';

// What a mage must have before learning a spell.
sealed class SpellPrerequisite {
  const SpellPrerequisite();
}

// Another spell the mage must know, by Spell.id.
class SpellPrerequisiteSpell extends SpellPrerequisite {
  final String spellId;

  const SpellPrerequisiteSpell(this.spellId);
}

// A talent the mage must have at least at the given level, by Talent.id.
class SpellPrerequisiteTalent extends SpellPrerequisite {
  final String talentId;
  final TalentLevel level;

  const SpellPrerequisiteTalent(this.talentId, this.level);
}

// A class specialization the mage must have at least at the given level,
// such as shapeshifter (expert). When the rulebook names no level, the first
// one, novice, is enough.
class SpellPrerequisiteSpecialization extends SpellPrerequisite {
  final String specializationId;
  final TalentLevel level;

  const SpellPrerequisiteSpecialization(this.specializationId, this.level);

  String get nameId => 'spell_specialization.$specializationId';
}
