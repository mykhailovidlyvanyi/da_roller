//lib/models/character/character_attribute.dart

import 'package:da_roller/models/character/character_focus_assignment.dart';

class CharacterAttribute {
  final String name;
  final int? baseValue;
  final Map<String, int> bonuses;
  final List<CharacterFocusAssignment> focuses;

  const CharacterAttribute({
    required this.name,
    this.baseValue,
    this.bonuses = const {},
    this.focuses = const [],
  });

  int get value =>
      (baseValue ?? 0) + bonuses.values.fold(0, (sum, bonus) => sum + bonus);

  CharacterAttribute copyWith({
    String? name,
    int? baseValue,
    Map<String, int>? bonuses,
    List<CharacterFocusAssignment>? focuses,
  }) {
    return CharacterAttribute(
      name: name ?? this.name,
      baseValue: baseValue ?? this.baseValue,
      bonuses: bonuses ?? this.bonuses,
      focuses: focuses ?? this.focuses,
    );
  }

  CharacterAttribute clearBaseValue() {
    return CharacterAttribute(
      name: name,
      baseValue: null,
      bonuses: bonuses,
      focuses: focuses,
    );
  }
}
