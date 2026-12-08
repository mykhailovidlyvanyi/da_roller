//lib/models/character/character_attribute.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/character/character_focus_assignment.dart';

class CharacterAttribute {
  static const _bonusesEquality = MapEquality<String, int>();
  static const _focusesEquality = ListEquality<CharacterFocusAssignment>();

  final String name;
  final int? baseValue;
  final Map<String, int> bonuses;

  // Value the player added by hand on top of the rolled value and bonuses.
  final int? customValue;

  final List<CharacterFocusAssignment> focuses;

  const CharacterAttribute({
    required this.name,
    this.baseValue,
    this.bonuses = const {},
    this.customValue,
    this.focuses = const [],
  });

  int get value =>
      (baseValue ?? 0) +
      bonuses.values.fold<int>(0, (sum, bonus) => sum + bonus) +
      (customValue ?? 0);

  CharacterAttribute copyWith({
    String? name,
    int? baseValue,
    Map<String, int>? bonuses,
    int? customValue,
    List<CharacterFocusAssignment>? focuses,
  }) {
    return CharacterAttribute(
      name: name ?? this.name,
      baseValue: baseValue ?? this.baseValue,
      bonuses: bonuses ?? this.bonuses,
      customValue: customValue ?? this.customValue,
      focuses: focuses ?? this.focuses,
    );
  }

  CharacterAttribute clearBaseValue() {
    return CharacterAttribute(
      name: name,
      baseValue: null,
      bonuses: bonuses,
      customValue: customValue,
      focuses: focuses,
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
      _focusesEquality.equals(other.focuses, focuses);

  @override
  int get hashCode => Object.hash(
    name,
    baseValue,
    _bonusesEquality.hash(bonuses),
    customValue,
    _focusesEquality.hash(focuses),
  );
}
