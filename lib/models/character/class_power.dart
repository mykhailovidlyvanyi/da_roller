//lib/models/character/class_power.dart

enum ClassPowerType { combat, armor, talent, magic, resource }

class ClassPower {
  final String name;
  final String description;
  final int level;
  final ClassPowerType type;

  /// Rank of a talent, e.g. Novice.
  final String? rank;

  /// Options available when this power requires a choice.
  final List<String> selectionOptions;

  /// Number of options the player must select.
  final int selectionCount;

  const ClassPower({
    required this.name,
    required this.description,
    this.level = 1,
    this.type = ClassPowerType.combat,
    this.rank,
    this.selectionOptions = const [],
    this.selectionCount = 0,
  });
}
