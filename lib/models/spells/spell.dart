//lib/models/spells/spell.dart

import 'package:da_roller/models/spells/spell_prerequisite.dart';

// The four schools of magic. Every spell belongs to exactly one of them.
enum SpellSchool {
  creation,
  entropy,
  spirit,
  primal;

  String get nameId => 'spell_school.$name';
}

// The four kinds of spells, shown in brackets after the school.
enum SpellType {
  attack,
  defense,
  enhancement,
  utility;

  String get nameId => 'spell_type.$name';
}

// How long it takes to cast a spell.
enum SpellCastingTime {
  majorAction('major_action'),
  oneMinute('one_minute'),
  fiveMinutes('five_minutes'),
  oneHour('one_hour');

  final String id;

  const SpellCastingTime(this.id);

  String get nameId => 'spell_casting_time.$id';
}

// A spell from the rulebook. Texts are looked up by nameId and descriptionId.
class Spell {
  final String id;
  final SpellSchool school;
  final SpellType type;

  // The lowest number of mana points the spell costs.
  final int manaCost;

  // The highest cost for spells with a range such as "3-8 MP".
  final int? maxManaCost;

  // True when more mana can be spent for a bigger effect, shown as "6+ MP".
  final bool isScalable;

  final SpellCastingTime castingTime;

  // The spellcasting roll must equal or beat this number.
  final int targetNumber;

  // Focus ids the target can test against your spellpower. Several ids mean
  // the target picks one of them, as in Perception (Hearing, Seeing or
  // Smelling). Empty when the spell has no test.
  final List<String> testFocusIds;

  // All of these are needed to learn the spell. Empty when the spell has no
  // prerequisite.
  final List<SpellPrerequisite> prerequisites;

  const Spell({
    required this.id,
    required this.school,
    required this.type,
    required this.manaCost,
    this.maxManaCost,
    this.isScalable = false,
    required this.castingTime,
    required this.targetNumber,
    this.testFocusIds = const [],
    this.prerequisites = const [],
  });

  String get nameId => 'spell.$id.name';
  String get descriptionId => 'spell.$id.description';

  bool get hasTest => testFocusIds.isNotEmpty;

  // The cost as the rulebook writes it: "15", "3-8" or "6+".
  String get manaCostLabel {
    if (maxManaCost != null) return '$manaCost-$maxManaCost';
    if (isScalable) return '$manaCost+';
    return '$manaCost';
  }
}
