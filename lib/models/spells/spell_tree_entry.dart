//lib/models/spells/spell_tree_entry.dart

import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_prerequisite.dart';

// One row of the spell list: the spell, how deep it sits under the spells
// it needs and the prerequisites the character does not meet yet.
class SpellTreeEntry {
  final Spell spell;

  // 0 for a spell that needs no other spell, one more than its parent
  // for the others.
  final int depth;

  final List<SpellPrerequisite> missingPrerequisites;

  const SpellTreeEntry({
    required this.spell,
    this.depth = 0,
    this.missingPrerequisites = const [],
  });

  // True when the character meets every prerequisite of the spell.
  bool get isAvailable => missingPrerequisites.isEmpty;
}
