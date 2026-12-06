//lib/models/character/class_power.dart

import 'package:da_roller/models/talents/talent_level.dart';

enum ClassPowerType { combat, armor, talent, magic, resource }

class ClassPower {
  /// Key for the name and description in class_power_translations.dart.
  final String id;
  final int level;
  final ClassPowerType type;
  final TalentLevel? rank;

  /// ID of a talent granted automatically by this class power.
  final String? talentId;

  /// IDs of talents available for selection.
  final List<String> selectionOptions;

  final int selectionCount;

  const ClassPower({
    required this.id,
    required this.level,
    required this.type,
    this.rank,
    this.talentId,
    this.selectionOptions = const [],
    this.selectionCount = 0,
  });
}
