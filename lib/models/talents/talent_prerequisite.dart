//lib/models/talents/talent_prerequisite.dart

enum TalentPrerequisiteOperator { and, or }

enum TalentConditionType {
  attribute,
  focus,
  weaponGroup,
  race,
  characterProperty,
}

enum TalentComparison { equals, greaterThanOrEqual }

sealed class TalentPrerequisite {
  const TalentPrerequisite();
}

class TalentPrerequisiteGroup extends TalentPrerequisite {
  final TalentPrerequisiteOperator operator;
  final List<TalentPrerequisite> conditions;

  const TalentPrerequisiteGroup({
    required this.operator,
    required this.conditions,
  });
}

class TalentPrerequisiteCondition extends TalentPrerequisite {
  final TalentConditionType type;
  final String id;
  final TalentComparison comparison;
  final Object? value;

  const TalentPrerequisiteCondition({
    required this.type,
    required this.id,
    required this.comparison,
    this.value,
  });
}
