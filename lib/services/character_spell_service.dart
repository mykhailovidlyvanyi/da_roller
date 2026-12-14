//lib/services/character_spell_service.dart

import 'package:collection/collection.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_prerequisite.dart';
import 'package:da_roller/models/spells/spell_tree_entry.dart';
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

  // Prerequisites of the spell the character does not meet yet.
  // Class specializations are not supported yet, so a specialization is
  // never met.
  static List<SpellPrerequisite> missingPrerequisites(
    Spell spell,
    Character character,
  ) {
    final talents = _talents(character);

    return spell.prerequisites.where((prerequisite) {
      final isMet = switch (prerequisite) {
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

      return !isMet;
    }).toList();
  }

  // True when the character meets every prerequisite of the spell.
  static bool meetsPrerequisites(Spell spell, Character character) {
    return missingPrerequisites(spell, character).isEmpty;
  }

  // The spell a spell sits under in the spell tree: the first spell it
  // needs. Null for a spell that needs no other spell.
  static String? _parentSpellId(Spell spell) {
    return spell.prerequisites
        .whereType<SpellPrerequisiteSpell>()
        .firstOrNull
        ?.spellId;
  }

  // The spells of a mage as a tree, so the list does not change its order
  // when spells are added: every spell sits right under the spell it needs,
  // with the ones the mage cannot learn yet among them. The spells that
  // need no other spell come first when the mage can learn them, then the
  // others; spells under one spell are ordered by compare. Spells that
  // need a specialization, themselves or through the spell they need, are
  // left out, as specializations are not supported yet.
  static List<SpellTreeEntry> spellTree(
    Character character, {
    required Comparator<Spell> compare,
  }) {
    if (!character.info.isMage) return const [];

    final shownSpells = spells.where((spell) {
      return !spell.prerequisites.any(
        (prerequisite) => prerequisite is SpellPrerequisiteSpecialization,
      );
    }).toList();

    return _buildTree(
      shownSpells,
      // A spell whose spell is left out is left out too.
      parentIdOf: _parentSpellId,
      missingPrerequisitesOf: (spell) => missingPrerequisites(spell, character),
      compare: compare,
    );
  }

  // The given spells as a tree, all of them shown as available: every
  // spell under the spell it needs when that one is among them too, the
  // others at the top. Used for the spells of a grimoire.
  static List<SpellTreeEntry> treeOf(
    List<Spell> spellList, {
    required Comparator<Spell> compare,
  }) {
    final spellIds = spellList.map((spell) => spell.id).toSet();

    return _buildTree(
      spellList,
      parentIdOf: (spell) {
        final parentId = _parentSpellId(spell);

        return spellIds.contains(parentId) ? parentId : null;
      },
      missingPrerequisitesOf: (_) => const [],
      compare: compare,
    );
  }

  // Lays the spells out as a tree, each under the spell parentIdOf gives.
  // A spell whose parent is not among the spells is left out. The spells
  // with no parent come first when they are available, then the others;
  // spells under one spell are ordered by compare.
  static List<SpellTreeEntry> _buildTree(
    List<Spell> spellList, {
    required String? Function(Spell spell) parentIdOf,
    required List<SpellPrerequisite> Function(Spell spell)
    missingPrerequisitesOf,
    required Comparator<Spell> compare,
  }) {
    final childrenByParentId = <String?, List<Spell>>{};

    for (final spell in spellList) {
      childrenByParentId.putIfAbsent(parentIdOf(spell), () => []).add(spell);
    }

    SpellTreeEntry entry(Spell spell, int depth) => SpellTreeEntry(
      spell: spell,
      depth: depth,
      missingPrerequisites: missingPrerequisitesOf(spell),
    );

    final tree = <SpellTreeEntry>[];

    void addWithChildren(SpellTreeEntry parent) {
      tree.add(parent);

      final children = childrenByParentId[parent.spell.id] ?? const [];

      for (final child in children.sorted(compare)) {
        addWithChildren(entry(child, parent.depth + 1));
      }
    }

    final roots = (childrenByParentId[null] ?? const <Spell>[])
        .map((spell) => entry(spell, 0))
        .sorted((a, b) {
          if (a.isAvailable != b.isAvailable) return a.isAvailable ? -1 : 1;

          return compare(a.spell, b.spell);
        });

    roots.forEach(addWithChildren);

    return tree;
  }

  // Spells whose prerequisites the mage meets, including the ones already
  // in the grimoire.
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
