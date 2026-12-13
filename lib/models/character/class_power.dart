//lib/models/character/class_power.dart

import 'package:da_roller/models/talents/talent_level.dart';

enum ClassPowerType {
  combat,
  armor,
  // A talent rank: a fixed talent (talentId), one of selectionOptions or,
  // at level up with no options, any talent of the class.
  talent,
  magic,
  resource,
  // A focus out of selectionOptions.
  focus,
  // Any weapon group the character does not know yet.
  weaponGroup,
  // A cheaper or stronger stunt. Nothing to choose.
  stunt,
  // A specialization talent rank. Specializations are not supported yet,
  // so the power is only shown.
  specialization,
  // A stunt type out of selectionOptions, see stuntTypes.
  stuntType,
  // A new spell for the grimoire: any spell whose prerequisites the
  // character meets and that they do not know yet.
  spell,
}

// Stunt types a stuntType power may choose.
const List<String> stuntTypes = ['combat', 'exploration', 'roleplaying'];

// Mages also have spell stunts.
const List<String> mageStuntTypes = [...stuntTypes, 'spell'];

class ClassPower {
  /// Key of the power, unique in the class. Selections are kept by it.
  final String id;

  /// Key for the name and description in class_power_translations.dart.
  /// Powers that repeat at several levels share it.
  final String? translationId;

  final int level;
  final ClassPowerType type;
  final TalentLevel? rank;

  /// ID of a talent granted automatically by this class power.
  final String? talentId;

  /// IDs of talents, focuses or stunt types available for selection.
  final List<String> selectionOptions;

  final int selectionCount;

  const ClassPower({
    required this.id,
    this.translationId,
    required this.level,
    required this.type,
    this.rank,
    this.talentId,
    this.selectionOptions = const [],
    this.selectionCount = 0,
  });

  String get textId => translationId ?? id;
}
