//lib/models/character/character_attribute.dart

import 'character_focus_assignment.dart';

class CharacterAttribute {
  final String name;
  final int baseValue;
  final Map<String, int> bonuses;
  final List<CharacterFocusAssignment> focuses;
  final bool isRolled;

  const CharacterAttribute({
    required this.name,
    this.baseValue = 0,
    this.bonuses = const {},
    this.focuses = const [],
    this.isRolled = false,
  });

  int get value =>
      baseValue + bonuses.values.fold(0, (sum, bonus) => sum + bonus);

  CharacterAttribute copyWith({
    String? name,
    int? baseValue,
    Map<String, int>? bonuses,
    List<CharacterFocusAssignment>? focuses,
    bool? isRolled,
  }) {
    return CharacterAttribute(
      name: name ?? this.name,
      baseValue: baseValue ?? this.baseValue,
      bonuses: bonuses ?? this.bonuses,
      focuses: focuses ?? this.focuses,
      isRolled: isRolled ?? this.isRolled,
    );
  }
}
