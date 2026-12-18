//lib/widgets/character/common/talent_requirements_text.dart

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/character_race/character_race_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/talents/talent_prerequisite.dart';
import 'package:da_roller/services/class_level_power_service.dart';

// The requirements of a talent as the player reads them, for example
// "Strength 3, Heavy Blades or Axes".
String talentRequirementsText(
  TalentPrerequisite prerequisite,
  String languageCode,
  AppLocalizations l10n,
) {
  switch (prerequisite) {
    case TalentPrerequisiteGroup(:final operator, :final conditions):
      return conditions
          .map(
            (condition) =>
                talentRequirementsText(condition, languageCode, l10n),
          )
          .join(
            operator == TalentPrerequisiteOperator.and
                ? ', '
                : ' ${l10n.requirementOr} ',
          );
    case TalentPrerequisiteCondition(:final type, :final id, :final value):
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
          return getWeaponGroupName(
            WeaponGroup.values.byName(id),
            languageCode,
          );
        case TalentConditionType.race:
          return getCharacterRaceName('race.$id.name', languageCode);
        case TalentConditionType.characterProperty:
          return id == 'isTranquil' ? l10n.tranquil : l10n.greyWarden;
      }
  }
}
