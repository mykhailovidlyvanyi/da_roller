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

  /// The ranks the app applies in full.
  /// A rank applied only in part is left out, and so is one that only serves
  /// as a spell prerequisite.
  final Set<TalentLevel> implementedLevels;

  const Talent({
    required this.id,
    required this.nameId,
    this.descriptionId,
    this.classIds,
    this.prerequisites,
    this.classPrerequisites = const {},
    this.levelDescriptionIds = const {},
    this.implementedLevels = const {},
  });

  /// Whether the app applies [level] and every rank below it in full.
  bool isImplementedUpTo(TalentLevel level) => TalentLevel.values
      .take(level.index + 1)
      .every(implementedLevels.contains);
}
