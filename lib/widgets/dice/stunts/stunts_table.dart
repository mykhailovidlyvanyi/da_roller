//lib/widgets/dice/stunts/stunts_table.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/stunts/stunt.dart';
import 'package:da_roller/models/stunts/stunt_cost_reduction.dart';
import 'package:da_roller/models/stunts/stunt_source.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';
import 'package:da_roller/widgets/common/raised_panel.dart';
import 'package:da_roller/widgets/common/tap_tooltip.dart';

// Table of stunts with their costs. Stunts that cost more than the rolled
// stunt points are greyed out. Takes only the height its rows need, up to
// the height it is given, and scrolls beyond that.
//
// A stunt the character buys cheaper shows its usual cost crossed out, the new
// one in green and an "i" that tells what lowers it when tapped. The order
// follows the usual costs. A stunt of a class power has an "i" too, which tells
// where the stunt is from.
//
// Favourite stunts have a star before the cost. The order does not depend on
// the stars, so a row stays where it is when its star is tapped.
// The stunt that changes the initiative order of the battle map.
const seizeTheInitiativeId = 'seize_the_initiative';

class StuntsTable extends StatelessWidget {
  final String title;
  final List<Stunt> stunts;
  final int stuntPoints;
  final VoidCallback onClose;

  // What is in [stuntPoints] on top of the dragon die. An "i" lists it.
  final List<StuntPointBonus> stuntPointBonuses;

  // See DiceRoll.sureStuntPoints.
  final List<StuntPointBonus> sureStuntPoints;

  // Starts the effect of a stunt that lasts, such as Defensive Stance. Null
  // when there is no hero to take it.
  final ValueChanged<CombatEffectKind>? onStartEffect;

  // The effects that last already.
  final Set<CombatEffectKind> activeEffects;

  // Puts the one who rolled first in the initiative order. Null when they are not
  // in it. [isFirst] tells that they have done it already.
  final VoidCallback? onSeizeInitiative;
  final bool isFirst;

  // Lower costs from talents and class powers, by stunt id.
  final Map<String, StuntCostReduction> costReductions;

  // What gives the stunts that are in no stunt table, by stunt id.
  final Map<String, StuntSource> stuntSources;

  final List<String> favoriteStuntIds;

  // Puts the star on a stunt or takes it off. Null when the stars cannot be
  // changed here: then only favourite stunts show one.
  final ValueChanged<String>? onToggleFavorite;

  // Whose the custom stunts are, shown next to their names.
  final String? customStuntOwner;

  const StuntsTable({
    super.key,
    required this.title,
    required this.stunts,
    required this.stuntPoints,
    required this.onClose,
    this.stuntPointBonuses = const [],
    this.sureStuntPoints = const [],
    this.onStartEffect,
    this.activeEffects = const {},
    this.onSeizeInitiative,
    this.isFirst = false,
    this.costReductions = const {},
    this.stuntSources = const {},
    this.favoriteStuntIds = const [],
    this.onToggleFavorite,
    this.customStuntOwner,
  });

  static int _sumOf(List<StuntPointBonus> bonuses) =>
      bonuses.fold(0, (sum, source) => sum + source.bonus);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onToggleFavorite = this.onToggleFavorite;

    // Without doubles the roll has only the sure ones.
    final hasDoubles = stuntPoints != _sumOf(sureStuntPoints);
    final bonuses = [if (hasDoubles) ...stuntPointBonuses, ...sureStuntPoints];

    // Without any star to show the rows need no room for them.
    final hasStars =
        onToggleFavorite != null ||
        stunts.any((stunt) => favoriteStuntIds.contains(stunt.id));

    final hasReductions = stunts.any(
      (stunt) => costReductions.containsKey(stunt.id),
    );
    final hasSources =
        hasReductions ||
        stunts.any((stunt) => stuntSources.containsKey(stunt.id));

    return RaisedPanel(
      color: AppColors.surfaceRaised,
      accent: AppColors.stunt,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Text(
                  l10n.stuntPoints(stuntPoints),
                  style: const TextStyle(
                    color: AppColors.stunt,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (bonuses.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  TapTooltip(
                    key: const ValueKey('stunt-points-info'),
                    message: [
                      if (hasDoubles)
                        '${l10n.dragonDie}: ${stuntPoints - _sumOf(bonuses)}',
                      for (final (:name, :bonus) in bonuses)
                        '$name: ${formatSignedModifier(bonus)}',
                    ].join('\n'),
                    child: const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppColors.stunt,
                    ),
                  ),
                ],
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close, color: AppColors.secondary),
                  tooltip: l10n.closeStunts,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Flexible(
            // Not a shrink-wrapped ListView: each scroll of it lays out the
            // whole panel again, and a second wheel event before the next
            // frame would fail in the SlideTransition of the RisingDrawer.
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, stunt) in stunts.indexed) ...[
                    if (index > 0)
                      const Divider(height: 1, color: AppColors.divider),
                    _StuntRow(
                      stunt: stunt,
                      costReduction: costReductions[stunt.id],
                      source: stuntSources[stunt.id],
                      hasReductionColumn: hasReductions,
                      hasInfoColumn: hasSources,
                      isAffordable: stunt.isAffordable(
                        stuntPoints,
                        reducedCost: costReductions[stunt.id]?.cost,
                      ),
                      hasStarColumn: hasStars,
                      isFavorite: favoriteStuntIds.contains(stunt.id),
                      onToggleFavorite: onToggleFavorite == null
                          ? null
                          : () => onToggleFavorite(stunt.id),
                      owner: stunt.isCustom ? customStuntOwner : null,
                      onStartEffect: onStartEffect,
                      activeEffects: activeEffects,
                      onSeizeInitiative: onSeizeInitiative,
                      isFirst: isFirst,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StuntRow extends StatelessWidget {
  final Stunt stunt;
  final StuntCostReduction? costReduction;

  // What gives the stunt, null for a stunt of the stunt tables.
  final StuntSource? source;

  // Whether some stunt of the table is cheaper, and whether some stunt has an
  // "i": every row then leaves room for the old cost and for the "i", so the
  // costs stay in one column.
  final bool hasReductionColumn;
  final bool hasInfoColumn;
  final bool isAffordable;
  final bool hasStarColumn;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  // Whose custom stunt it is, null for a stunt of the rulebook.
  final String? owner;

  final ValueChanged<CombatEffectKind>? onStartEffect;
  final Set<CombatEffectKind> activeEffects;
  final VoidCallback? onSeizeInitiative;
  final bool isFirst;

  const _StuntRow({
    required this.stunt,
    required this.costReduction,
    required this.source,
    required this.hasReductionColumn,
    required this.hasInfoColumn,
    required this.isAffordable,
    required this.hasStarColumn,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.owner,
    required this.onStartEffect,
    required this.activeEffects,
    required this.onSeizeInitiative,
    required this.isFirst,
  });

  // Starts the effect of the stunt. Off while it lasts or costs too much.
  Widget? _buildEffectButton(AppLocalizations l10n) {
    if (!stunt.isCustom && stunt.id == seizeTheInitiativeId) {
      return onSeizeInitiative == null
          ? null
          : Tooltip(
              message: l10n.stuntSeizeTooltip,
              child: _button(
                label: isFirst ? l10n.stuntSeized : l10n.stuntApply,
                isActive: isFirst,
                onPressed: onSeizeInitiative!,
              ),
            );
    }

    final kind = stunt.isCustom ? null : CombatEffectKind.ofStunt(stunt.id);
    final onStartEffect = this.onStartEffect;
    if (kind == null || onStartEffect == null) return null;

    final isActive = activeEffects.contains(kind);

    final button = _button(
      label: isActive ? l10n.stuntInEffect : l10n.stuntApply,
      isActive: isActive,
      onPressed: () => onStartEffect(kind),
    );

    // Its bonus comes only after a test, and when the GM gives it.
    return kind == CombatEffectKind.stayAware
        ? Tooltip(message: l10n.stayAwareApplyTooltip, child: button)
        : button;
  }

  Widget _button({
    required String label,
    required bool isActive,
    required VoidCallback onPressed,
  }) => Padding(
    padding: const EdgeInsets.only(left: 8, top: 4),
    child: TextButton(
      key: ValueKey('start-effect-${stunt.id}'),
      onPressed: isActive || !isAffordable ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.action,
        disabledForegroundColor: isActive
            ? AppColors.added
            : AppColors.disabled,
      ),
      child: Text(label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    final costReduction = this.costReduction;
    final costColor = !isAffordable
        ? AppColors.disabled
        : (costReduction == null ? AppColors.stunt : AppColors.gainable);
    final nameColor = isAffordable ? AppColors.foreground : AppColors.faint;
    final descriptionColor = isAffordable
        ? AppColors.secondary
        : AppColors.disabled;

    final sources = [?source, ...?costReduction?.sources];
    final owner = this.owner;

    return Padding(
      key: ValueKey('stunt_${stunt.id}'),
      padding: EdgeInsets.only(left: hasStarColumn ? 4 : 16, right: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasStarColumn)
            _FavoriteStar(isFavorite: isFavorite, onPressed: onToggleFavorite),
          if (hasReductionColumn)
            SizedBox(
              width: 24,
              height: 40,
              child: costReduction == null
                  ? null
                  : Center(
                      child: Text(
                        stunt.costLabel,
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppColors.secondary,
                        ),
                      ),
                    ),
            ),
          Container(
            width: 32,
            height: 24,
            margin: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: costColor),
            ),
            child: Text(
              costReduction == null ? stunt.costLabel : '${costReduction.cost}',
              style: TextStyle(
                color: costColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (hasInfoColumn)
            SizedBox(
              width: 36,
              height: 40,
              child: sources.isEmpty
                  ? null
                  : _StuntSourceInfo(
                      sources: sources,
                      color: costReduction == null
                          ? AppColors.stunt
                          : AppColors.gainable,
                    ),
            )
          else
            const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        getStuntName(stunt, languageCode).toUpperCase(),
                        style: TextStyle(
                          color: nameColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (owner != null)
                        _OwnerBadge(owner: owner, isAffordable: isAffordable),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    getStuntDescription(stunt, languageCode),
                    style: TextStyle(color: descriptionColor, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          ?_buildEffectButton(context.l10n),
        ],
      ),
    );
  }
}

// The "i" beside a cost. A tap lists what gives the stunt or its lower cost:
// talents with the rank of the character, class powers with their level, spells.
class _StuntSourceInfo extends StatelessWidget {
  final List<StuntSource> sources;
  final Color color;

  const _StuntSourceInfo({required this.sources, required this.color});

  String _text(BuildContext context, StuntSource source) {
    final languageCode = Localizations.localeOf(context).languageCode;

    switch (source) {
      case TalentStuntSource(:final talentId, :final level):
        final name = getTalentName('talent.$talentId.name', languageCode);

        return '$name (${getTalentLevelName(level, languageCode)})';
      case SpellStuntSource(:final spellId):
        return getSpellText('spell.$spellId.name', languageCode);
      case ClassPowerStuntSource(:final classId, :final level):
        return context.l10n.stuntSourceClassPower(
          getCharacterClassName(classId, languageCode),
          level,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return TapTooltip(
      message: [for (final source in sources) _text(context, source)]
          .join('\n'),
      child: Icon(Icons.info_outline, size: 18, color: color),
    );
  }
}

// The star of a stunt. One that cannot be tapped is shown only when it is
// on, as an empty one would look like a button that does nothing.
class _FavoriteStar extends StatelessWidget {
  // As high as the cost with the space around it, so it is easy to tap.
  static const double _size = 40;

  final bool isFavorite;
  final VoidCallback? onPressed;

  const _FavoriteStar({required this.isFavorite, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onPressed = this.onPressed;

    if (onPressed == null && !isFavorite) return const SizedBox(width: _size);

    final star = SizedBox.square(
      dimension: _size,
      child: Icon(
        isFavorite ? Icons.star : Icons.star_border,
        size: 20,
        color: isFavorite ? AppColors.stunt : AppColors.muted,
      ),
    );

    if (onPressed == null) {
      return Tooltip(message: l10n.favoriteStunt, child: star);
    }

    return Tooltip(
      message: isFavorite ? l10n.removeFavoriteStunt : l10n.addFavoriteStunt,
      child: InkResponse(onTap: onPressed, radius: 20, child: star),
    );
  }
}

// The name of the NPC a custom stunt belongs to.
class _OwnerBadge extends StatelessWidget {
  final String owner;
  final bool isAffordable;

  const _OwnerBadge({required this.owner, required this.isAffordable});

  @override
  Widget build(BuildContext context) {
    final color = isAffordable ? AppColors.stunt : AppColors.faint;

    return Tooltip(
      message: context.l10n.customStuntOf(owner),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          color: color.withValues(alpha: 0.15),
        ),
        child: Text(
          owner,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color, fontSize: 11),
        ),
      ),
    );
  }
}
