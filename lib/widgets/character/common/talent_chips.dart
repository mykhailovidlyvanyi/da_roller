//lib/widgets/character/common/talent_chips.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/talent/talent_description_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/talents/talent_level.dart';

// Talents as chips: the talents of a character on the character sheet, or
// the talents a class power offers at level up.
//
// A talent shows once, with the rank it gains or else the highest rank the
// character has. A hover, or a long press on touch screens, shows a tooltip
// with the talent name, its description and all three ranks: white the
// ranks the character has, green the rank it gains and grey the ranks out
// of reach.
class TalentChips extends StatelessWidget {
  static const gainedColor = AppColors.foreground;
  static const gainableColor = AppColors.gainable;
  static const unavailableColor = AppColors.faint;

  // The talents the character has.
  final List<CharacterTalent> talents;

  // The talents to show, in order. Null shows the talents the character
  // has.
  final List<String>? talentIds;

  // The rank each talent can gain, shown green.
  final Map<String, TalentLevel> gainableLevels;

  // Null leaves the chips without a tap.
  final ValueChanged<String>? onSelected;

  // Prefix of the chip keys, followed by the talent id.
  final String keyPrefix;

  const TalentChips({
    super.key,
    required this.talents,
    this.talentIds,
    this.gainableLevels = const {},
    this.onSelected,
    this.keyPrefix = 'talent-',
  });

  // The highest rank of every talent, in the order the talents were gained.
  static Map<String, TalentLevel> highestLevels(List<CharacterTalent> talents) {
    final levels = <String, TalentLevel>{};

    for (final talent in talents) {
      final current = levels[talent.talentId];

      if (current == null || talent.level.index > current.index) {
        levels[talent.talentId] = talent.level;
      }
    }

    return levels;
  }

  // The color of a rank in the tooltip.
  static Color rankColor(
    TalentLevel rank,
    TalentLevel? level,
    TalentLevel? gainable,
  ) {
    if (level != null && rank.index <= level.index) return gainedColor;
    if (rank == gainable) return gainableColor;

    return unavailableColor;
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final colors = Theme.of(context).colorScheme;
    final levels = highestLevels(talents);
    final onSelected = this.onSelected;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: (talentIds ?? levels.keys).map((talentId) {
        final level = levels[talentId];
        final gainable = gainableLevels[talentId];
        final shownLevel = gainable ?? level;
        final name = getTalentName('talent.$talentId.name', languageCode);
        final label = shownLevel == null
            ? name
            : '$name: ${getTalentLevelName(shownLevel, languageCode)}';

        return Tooltip(
          key: ValueKey('$keyPrefix$talentId'),
          richMessage: _tooltipText(
            talentId,
            name,
            level,
            gainable,
            languageCode,
          ),
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.outlineVariant),
          ),
          textStyle: TextStyle(color: colors.onSurface, fontSize: 13),
          waitDuration: const Duration(milliseconds: 300),
          child: onSelected == null
              ? Chip(label: Text(label))
              : ActionChip(
                  label: Text(label),
                  onPressed: () => onSelected(talentId),
                ),
        );
      }).toList(),
    );
  }

  TextSpan _tooltipText(
    String talentId,
    String name,
    TalentLevel? level,
    TalentLevel? gainable,
    String languageCode,
  ) {
    final description = _description(
      'talent.$talentId.description',
      languageCode,
    );

    return TextSpan(
      style: const TextStyle(color: gainedColor),
      children: [
        TextSpan(
          text: name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        if (description != null) TextSpan(text: '\n$description'),
        for (final rank in TalentLevel.values)
          ?_rankText(
            talentId,
            rank,
            rankColor(rank, level, gainable),
            languageCode,
          ),
      ],
    );
  }

  TextSpan? _rankText(
    String talentId,
    TalentLevel rank,
    Color color,
    String languageCode,
  ) {
    final text = _description('talent.$talentId.${rank.name}', languageCode);

    if (text == null) return null;

    return TextSpan(
      style: TextStyle(color: color),
      children: [
        TextSpan(
          text: '\n\n${getTalentLevelName(rank, languageCode)}: ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        TextSpan(text: text),
      ],
    );
  }

  // Null when the talent has no such text: the lookup returns the id then.
  static String? _description(String id, String languageCode) {
    final text = getTalentDescription(id, languageCode);

    return text == id ? null : text;
  }
}
