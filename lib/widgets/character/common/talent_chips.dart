//lib/widgets/character/common/talent_chips.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/talent/talent_description_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/data/talents/talents.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/talents/talent.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/widgets/character/common/talent_requirements_text.dart';

// Talents as chips, the same everywhere: the talents of a character on the
// character sheet and in the NPC form, or the talents on offer at character
// creation, level up and in the NPC form.
//
// A talent shows once, with the rank it gains or else the highest rank the
// character has. A hover, or a long press on touch screens, shows a tooltip
// with the talent name, its description and all three ranks: white the
// ranks the character has, green the rank it gains and grey the ranks out
// of reach.
//
// With a character to choose for, the talents split into the available and
// the unavailable ones, and the tooltip tells the requirements of a talent:
// green the met ones and red the others.
//
// In the tooltip an "!" marks every rank the app does not apply in full. The
// chip has an "!" when the rank it shows, or any rank below it, is one.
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

  // The character who chooses a talent and has to meet the requirements. Null
  // when requirements do not matter.
  final Character? character;

  // The talents whose requirements the character does not meet. Their chips
  // stand apart and cannot be tapped.
  final Set<String> unavailableIds;

  // A tap on a chip. Null leaves the chips without a tap.
  final ValueChanged<String>? onSelected;

  // The chosen talents, shown checked. Null for chips that keep no choice.
  final Set<String>? selectedIds;

  // Adds a delete button to the chips. Not used together with onSelected.
  final ValueChanged<String>? onDeleted;
  final String? deleteTooltip;

  // Prefix of the chip keys, followed by the talent id.
  final String keyPrefix;

  const TalentChips({
    super.key,
    required this.talents,
    this.talentIds,
    this.gainableLevels = const {},
    this.character,
    this.unavailableIds = const {},
    this.onSelected,
    this.selectedIds,
    this.onDeleted,
    this.deleteTooltip,
    this.keyPrefix = 'talent-',
  }) : assert(onSelected == null || onDeleted == null),
       assert(character != null || unavailableIds.length == 0),
       assert(selectedIds == null || onSelected != null);

  static final Map<String, Talent> _talentsById = {
    for (final talent in talentData) talent.id: talent,
  };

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

  // The width a chip needs besides its label: the paddings, and the check or
  // the delete button.
  static const double _paddingWidth = 36;
  static const double _iconWidth = 36;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxLabelWidth =
            constraints.maxWidth -
            _paddingWidth -
            (selectedIds != null || onDeleted != null ? _iconWidth : 0);
        final levels = highestLevels(talents);
        final ids = talentIds ?? levels.keys;

        if (character == null) {
          return _buildChips(context, ids, levels, maxLabelWidth);
        }

        final l10n = context.l10n;
        final groups = {
          l10n.availableTalents: ids.where(
            (talentId) => !unavailableIds.contains(talentId),
          ),
          l10n.unavailableTalents: ids.where(unavailableIds.contains),
        }..removeWhere((_, groupIds) => groupIds.isEmpty);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, MapEntry(key: title, value: groupIds))
                in groups.entries.indexed) ...[
              if (index > 0) const SizedBox(height: 16),
              Text(title, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 8),
              _buildChips(context, groupIds, levels, maxLabelWidth),
            ],
          ],
        );
      },
    );
  }

  Widget _buildChips(
    BuildContext context,
    Iterable<String> ids,
    Map<String, TalentLevel> levels,
    double maxLabelWidth,
  ) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final colors = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ids.map((talentId) {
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
            unavailableIds.contains(talentId) ? null : gainable,
            languageCode,
            context.l10n,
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
          child: _buildChip(
            context,
            talentId,
            label,
            maxLabelWidth: maxLabelWidth,
            isMarked:
                _talentsById[talentId]?.isImplementedUpTo(
                  shownLevel ?? TalentLevel.novice,
                ) !=
                true,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChip(
    BuildContext context,
    String talentId,
    String text, {
    required double maxLabelWidth,
    required bool isMarked,
  }) {
    final onSelected = this.onSelected;
    final selectedIds = this.selectedIds;
    final onDeleted = this.onDeleted;

    final labelText = Text(
      text,
      maxLines: 2,
      softWrap: true,
      overflow: TextOverflow.ellipsis,
    );

    // A chip takes its height from the label without a width limit. The limit
    // here lets a long label wrap and the chip grow, so a narrow screen does
    // not cut off the rank.
    //
    // The mark is part of the label: the check of a chosen chip would cover
    // an avatar.
    final label = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max(0, maxLabelWidth)),
      child: !isMarked
          ? labelText
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.priority_high,
                  size: 16,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 4),
                Flexible(child: labelText),
              ],
            ),
    );

    if (onSelected != null && selectedIds != null) {
      return FilterChip(
        label: label,
        selected: selectedIds.contains(talentId),
        onSelected: unavailableIds.contains(talentId)
            ? null
            : (_) => onSelected(talentId),
      );
    }

    if (onSelected != null) {
      return ActionChip(
        label: label,
        // The text color of the other chips.
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onPressed: unavailableIds.contains(talentId)
            ? null
            : () => onSelected(talentId),
      );
    }

    if (onDeleted != null) {
      return InputChip(
        label: label,
        deleteButtonTooltipMessage: deleteTooltip,
        onDeleted: () => onDeleted(talentId),
      );
    }

    return Chip(label: label);
  }

  TextSpan _tooltipText(
    String talentId,
    String name,
    TalentLevel? level,
    TalentLevel? gainable,
    String languageCode,
    AppLocalizations l10n,
  ) {
    final implemented = _talentsById[talentId]?.implementedLevels ?? const {};
    final description = _description(
      'talent.$talentId.description',
      languageCode,
    );

    final prerequisites = _talentsById[talentId]?.prerequisites;
    final character = this.character;

    return TextSpan(
      style: const TextStyle(color: gainedColor),
      children: [
        TextSpan(
          text: name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        if (description != null) TextSpan(text: '\n$description'),
        if (prerequisites != null && character != null) ...[
          TextSpan(
            text: '\n\n${l10n.talentRequirements}\n',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          talentRequirementsText(prerequisites, character, languageCode, l10n),
        ],
        for (final rank in TalentLevel.values)
          ?_rankText(
            talentId,
            rank,
            rankColor(rank, level, gainable),
            languageCode,
            isMarked: !implemented.contains(rank),
          ),
        if (!TalentLevel.values.every(implemented.contains))
          TextSpan(
            text: '\n\n! - ${l10n.talentLevelNotImplemented}',
            style: const TextStyle(color: AppColors.warning),
          ),
      ],
    );
  }

  TextSpan? _rankText(
    String talentId,
    TalentLevel rank,
    Color color,
    String languageCode, {
    required bool isMarked,
  }) {
    final text = _description('talent.$talentId.${rank.name}', languageCode);

    if (text == null) return null;

    return TextSpan(
      style: TextStyle(color: color),
      children: [
        TextSpan(
          text: '\n\n',
          style: const TextStyle(fontWeight: FontWeight.bold),
          children: [
            if (isMarked)
              const TextSpan(
                text: '! ',
                style: TextStyle(color: AppColors.warning),
              ),
            TextSpan(text: '${getTalentLevelName(rank, languageCode)}: '),
          ],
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
