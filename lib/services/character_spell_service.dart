//lib/services/character_spell_service.dart

import 'package:collection/collection.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_prerequisite.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

// Rules of the mage's grimoire: which spells can be learned and how many.
class CharacterSpellService {
  const CharacterSpellService._();

  // Magic Training: a mage starts with three spells.
  static const int startingSpellCount = 3;

  static Spell? findById(String spellId) {
    return spells.firstWhereOrNull((spell) => spell.id == spellId);
  }

  // Spells in the grimoire, in the order they were added.
  static List<Spell> knownSpells(Character character) {
    return character.spellIds.map(findById).nonNulls.toList();
  }

  static bool knowsSpell(Character character, String spellId) {
    return character.spellIds.contains(spellId);
  }

  // True when the grimoire has all the starting spells.
  static bool isStepComplete(Character character) {
    return character.spellIds.length == startingSpellCount;
  }

  // Talents the character has, with the ones chosen on the Class step
  // during creation, before they are added to the character.
  static List<CharacterTalent> _talents(Character character) {
    return CharacterTalentService.syncClassTalents(
      currentTalents: character.talents,
      characterClassId: character.info.characterClassId,
      classSelection: character.classSelection,
    );
  }

  // True when the character meets every prerequisite of the spell.
  // Class specializations are not supported yet, so spells that need one
  // cannot be learned.
  static bool meetsPrerequisites(Spell spell, Character character) {
    final talents = _talents(character);

    return spell.prerequisites.every((prerequisite) {
      return switch (prerequisite) {
        SpellPrerequisiteSpell(:final spellId) => knowsSpell(
          character,
          spellId,
        ),
        SpellPrerequisiteTalent(:final talentId, :final level) => talents.any(
          (talent) =>
              talent.talentId == talentId && talent.level.index >= level.index,
        ),
        SpellPrerequisiteSpecialization() => false,
      };
    });
  }

  // Spells a mage can see in the list: those whose prerequisites are met,
  // including the ones already in the grimoire.
  static List<Spell> availableSpells(Character character) {
    if (!character.info.isMage) return const [];

    return spells
        .where((spell) => meetsPrerequisites(spell, character))
        .toList();
  }

  // Ids of the spells a mage can learn now: those whose prerequisites are
  // met and which are not in the grimoire yet.
  static List<String> learnableSpellIds(Character character) {
    return availableSpells(character)
        .where((spell) => !knowsSpell(character, spell.id))
        .map((spell) => spell.id)
        .toList();
  }

  // True when the spell can be added to the grimoire on the Grimoire step
  // of character creation, which takes the starting spells.
  static bool canAddSpell(Character character, String spellId) {
    final spell = findById(spellId);

    return spell != null &&
        character.info.isMage &&
        !knowsSpell(character, spellId) &&
        character.spellIds.length < startingSpellCount &&
        meetsPrerequisites(spell, character);
  }

  // Adds the spell to the grimoire. Null when it cannot be added.
  static Character? addSpell(Character character, String spellId) {
    if (!canAddSpell(character, spellId)) return null;

    return character.copyWith(spellIds: [...character.spellIds, spellId]);
  }

  // Removes the spell from the grimoire, with the spells that needed it.
  static Character removeSpell(Character character, String spellId) {
    if (!knowsSpell(character, spellId)) return character;

    var updated = character.copyWith(
      spellIds: character.spellIds.where((id) => id != spellId).toList(),
    );

    // A removed spell may be the prerequisite of another one, which may in
    // turn be the prerequisite of a third.
    while (true) {
      final kept = updated.spellIds.where((id) {
        final spell = findById(id);
        return spell != null && meetsPrerequisites(spell, updated);
      }).toList();

      if (kept.length == updated.spellIds.length) return updated;

      updated = updated.copyWith(spellIds: kept);
    }
  }
}
