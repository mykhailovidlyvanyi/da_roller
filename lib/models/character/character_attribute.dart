//lib/models/character/character_attribute.dart

class CharacterAttribute {
  final String name;
  final int baseValue;
  final Map<String, int> bonuses;
  final String focus;
  final bool isRolled;

  const CharacterAttribute({
    required this.name,
    this.baseValue = 0,
    this.bonuses = const {},
    this.focus = '',
    this.isRolled = false,
  });

  int get value =>
      baseValue + bonuses.values.fold(0, (sum, bonus) => sum + bonus);

  CharacterAttribute copyWith({
    String? name,
    int? baseValue,
    Map<String, int>? bonuses,
    String? focus,
    bool? isRolled,
  }) {
    return CharacterAttribute(
      name: name ?? this.name,
      baseValue: baseValue ?? this.baseValue,
      bonuses: bonuses ?? this.bonuses,
      focus: focus ?? this.focus,
      isRolled: isRolled ?? this.isRolled,
    );
  }
}
