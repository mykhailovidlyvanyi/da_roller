//lib/models/talents/talent.dart

import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/talents/talent_prerequisite.dart';

class Talent {
  final String id;
  final String nameId;

  final String? descriptionId;

  /// Null means the talent is available to all classes.
  final List<String>? classIds;

  /// Requirements shared by all eligible classes.
  final TalentPrerequisite? prerequisites;

  /// Additional or alternative requirements for specific classes.
  final Map<String, TalentPrerequisite> classPrerequisites;

  /// Description translation keys for each talent level.
  final Map<TalentLevel, String> levelDescriptionIds;

  const Talent({
    required this.id,
    required this.nameId,
    this.descriptionId,
    this.classIds,
    this.prerequisites,
    this.classPrerequisites = const {},
    this.levelDescriptionIds = const {},
  });
}
