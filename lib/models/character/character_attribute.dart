//lib/models/character/character_attribute.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/character/character_focus_assignment.dart';

// What one spell in effect adds to an attribute now.
typedef AttributeEffect = ({String spellId, int value});

class CharacterAttribute {
  static const _bonusesEquality = MapEquality<String, int>();
  static const _effectsEquality = ListEquality<AttributeEffect>();
  static const _focusesEquality = ListEquality<CharacterFocusAssignment>();

  final String name;
  final int? baseValue;
  final Map<String, int> bonuses;

  // Value the player added by hand on top of the rolled value and bonuses.
  final int? customValue;

  final List<CharacterFocusAssignment> focuses;

  // Level advances spent on the attribute that have not raised it yet.
  // See attributeAdvanceCosts.
  final int advanceProgress;

  // What the spells in effect add now, one entry for each. The attribute does not
  // know how long they last: the entries are worked out anew from the spells, see
  // ActiveSpellService.withAttributeEffects, and are not saved.
  final List<AttributeEffect> effects;

  const CharacterAttribute({
    required this.name,
    this.baseValue,
    this.bonuses = const {},
    this.customValue,
    this.focuses = const [],
    this.advanceProgress = 0,
    this.effects = const [],
  });

  int get value => permanentValue + effectsValue;

  // Without the spells in effect.
  int get permanentValue =>
      (baseValue ?? 0) +
      bonuses.values.fold<int>(0, (sum, bonus) => sum + bonus) +
      (customValue ?? 0);

  int get effectsValue => effects.fold(0, (sum, effect) => sum + effect.value);

  CharacterAttribute copyWith({
    String? name,
    int? baseValue,
    Map<String, int>? bonuses,
    int? customValue,
    List<CharacterFocusAssignment>? focuses,
    int? advanceProgress,
    List<AttributeEffect>? effects,
  }) {
    return CharacterAttribute(
      name: name ?? this.name,
      baseValue: baseValue ?? this.baseValue,
      bonuses: bonuses ?? this.bonuses,
      customValue: customValue ?? this.customValue,
      focuses: focuses ?? this.focuses,
      advanceProgress: advanceProgress ?? this.advanceProgress,
      effects: effects ?? this.effects,
    );
  }

  CharacterAttribute clearBaseValue() {
    return CharacterAttribute(
      name: name,
      baseValue: null,
      bonuses: bonuses,
      customValue: customValue,
      focuses: focuses,
      advanceProgress: advanceProgress,
      effects: effects,
    );
  }

  // Value equality. Bonus order is ignored; focus order matters.
  @override
  bool operator ==(Object other) =>
      other is CharacterAttribute &&
      other.name == name &&
      other.baseValue == baseValue &&
      _bonusesEquality.equals(other.bonuses, bonuses) &&
      other.customValue == customValue &&
      _focusesEquality.equals(other.focuses, focuses) &&
      other.advanceProgress == advanceProgress &&
      _effectsEquality.equals(other.effects, effects);

  @override
  int get hashCode => Object.hash(
    name,
    baseValue,
    _bonusesEquality.hash(bonuses),
    customValue,
    _focusesEquality.hash(focuses),
    advanceProgress,
    _effectsEquality.hash(effects),
  );
}
