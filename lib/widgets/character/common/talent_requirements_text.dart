//lib/widgets/character/common/talent_requirements_text.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/character_race/character_race_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/talents/talent_prerequisite.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/talents/talent_prerequisite_evaluator.dart';
import 'package:da_roller/theme/app_colors.dart';

const _evaluator = TalentPrerequisiteEvaluator();

// The requirements of a talent as the player reads them, one on a line, for
// example "Strength 3" and "Heavy Blades or Axes". Green the ones the
// character meets and red the others. One met option is enough for an "or",
// so the options left are grey then.
TextSpan talentRequirementsText(
  TalentPrerequisite prerequisite,
  Character character,
  String languageCode,
  AppLocalizations l10n,
) {
  final requirements = switch (prerequisite) {
    TalentPrerequisiteGroup(
      operator: TalentPrerequisiteOperator.and,
      :final conditions,
    ) =>
      conditions,
    _ => [prerequisite],
  };

  return TextSpan(
    children: [
      for (final (index, requirement) in requirements.indexed) ...[
        if (index > 0) const TextSpan(text: '\n'),
        _requirementSpan(
          requirement,
          character,
          languageCode,
          l10n,
          missingColor: AppColors.requirementMissing,
        ),
      ],
    ],
  );
}

TextSpan _requirementSpan(
  TalentPrerequisite requirement,
  Character character,
  String languageCode,
  AppLocalizations l10n, {
  required Color missingColor,
}) {
  final isMet = _evaluator.meetsPrerequisite(requirement, character);

  switch (requirement) {
    case TalentPrerequisiteGroup(:final operator, :final conditions):
      final isOr = operator == TalentPrerequisiteOperator.or;
      final restColor = isOr && isMet ? AppColors.faint : missingColor;

      return TextSpan(
        style: TextStyle(color: restColor),
        children: [
          for (final (index, condition) in conditions.indexed) ...[
            if (index > 0)
              TextSpan(text: isOr ? ' ${l10n.requirementOr} ' : ', '),
            _requirementSpan(
              condition,
              character,
              languageCode,
              l10n,
              missingColor: restColor,
            ),
          ],
        ],
      );
    case TalentPrerequisiteCondition():
      return TextSpan(
        text: _conditionText(requirement, languageCode, l10n),
        style: TextStyle(
          color: isMet ? AppColors.requirementMet : missingColor,
        ),
      );
  }
}

String _conditionText(
  TalentPrerequisiteCondition condition,
  String languageCode,
  AppLocalizations l10n,
) {
  final TalentPrerequisiteCondition(:type, :id, :value) = condition;

  switch (type) {
    case TalentConditionType.attribute:
      return '${getAttributeName(id, languageCode)} $value';
    case TalentConditionType.focus:
      final attribute = ClassLevelPowerService.focusAttribute(id);
      final focus = getCharacterFocusName(id, languageCode);

      return attribute == null
          ? focus
          : '${getAttributeName(attribute, languageCode)} ($focus)';
    case TalentConditionType.weaponGroup:
      return getWeaponGroupName(WeaponGroup.values.byName(id), languageCode);
    case TalentConditionType.race:
      return getCharacterRaceName('race.$id.name', languageCode);
    case TalentConditionType.characterProperty:
      return id == 'isTranquil' ? l10n.tranquil : l10n.greyWarden;
  }
}
