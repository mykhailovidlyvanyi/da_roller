//lib/widgets/battle_map/area_pick_bar.dart

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/area_pick.dart';
import 'package:da_roller/widgets/common/raised_panel.dart';
import 'package:material_ui/material_ui.dart';

// Over the bottom of the battle map while the caster picks where a spell works:
// what to tap, whom it covers now, and the buttons that cast it or give it up.
class AreaPickBar extends StatelessWidget {
  static const double maxWidth = 720;

  final AreaPick pick;
  final BattleMap map;
  final BattleMapToken caster;
  final VoidCallback onCancel;
  final VoidCallback onCast;

  const AreaPickBar({
    super.key,
    required this.pick,
    required this.map,
    required this.caster,
    required this.onCancel,
    required this.onCast,
  });

  String? _hint(AppLocalizations l10n, {required bool isReady}) {
    final area = pick.area;
    final canChange = area.affects.canBeChanged;

    return switch (area) {
      PickedTargets() => l10n.areaPickTargets(pick.request.maxTargets() ?? 0),
      CircleAtPoint(isAroundTarget: true) when !isReady =>
        l10n.areaPickTargetPlace,
      CircleAtPoint() when !isReady => l10n.areaPickPlace,
      StripFromCaster() when !isReady => l10n.areaPickDirection,
      CircleAtPoint(isAroundTarget: true) => l10n.areaPickChangeSecondary,
      _ when canChange => l10n.areaPickChangeTargets,
      CircleAtPoint() || StripFromCaster() => l10n.areaPickMove,
      CircleAroundCaster() => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final request = pick.request;
    final isReady = pick.isReady(map, caster);
    final targets = pick.targetsOn(map, caster);
    final names = [for (final target in targets) target.label].join(', ');
    final hint = _hint(l10n, isReady: isReady);
    final terms = request.termsOf(targets.length);
    final canCast = isReady && !terms.isBlocked;
    final castColor = !canCast || terms.isLate
        ? AppColors.disabled
        : AppColors.mana;

    return DecoratedBox(
      key: const ValueKey('area-pick-bar'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: RaisedPanel.shadow,
      ),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      request.spellName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (hint != null)
                      Text(
                        hint,
                        key: const ValueKey('area-pick-hint'),
                        style: TextStyle(
                          color: isReady ? AppColors.muted : AppColors.warning,
                          fontSize: 12,
                        ),
                      ),
                    if (isReady)
                      Text(
                        '${l10n.spellSecondaryTargets(targets.length)}'
                        '${names.isEmpty ? '' : ': $names'}',
                        key: const ValueKey('area-pick-targets'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 13,
                        ),
                      ),
                    if (terms.note case final note?)
                      Text(
                        note,
                        key: const ValueKey('area-pick-note'),
                        style: const TextStyle(
                          color: AppColors.warning,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              TextButton(
                key: const ValueKey('area-pick-cancel'),
                onPressed: onCancel,
                child: Text(l10n.cancel),
              ),
              OutlinedButton.icon(
                key: const ValueKey('area-pick-cast'),
                onPressed: canCast ? onCast : null,
                icon: Icon(Icons.auto_fix_high, size: 18, color: castColor),
                label: Text(
                  '${l10n.spellCast} '
                  '(${l10n.actionManaCost(terms.cost)})',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: castColor,
                  disabledForegroundColor: castColor,
                  side: BorderSide(color: castColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
