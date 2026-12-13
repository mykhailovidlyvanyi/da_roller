//lib/widgets/character/combat/recovery_action_card.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

/// A tappable card for a rest that restores Health or Mana. Shows what the
/// rest gives as [value] in a pill of [color]: green for Health, blue for Mana. An
/// emoji value keeps its own colors. Dimmed and inactive while [onTap] is
/// null.
///
/// [tooltip] explains the card: how much the rest restores and why, or why
/// it is off. Screen readers read it with the title and the value.
class RecoveryActionCard extends StatelessWidget {
  static const Color healthColor = AppColors.health;
  static const Color manaColor = AppColors.mana;

  final String title;
  final String value;
  final Color color;
  final String tooltip;
  final VoidCallback? onTap;

  const RecoveryActionCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    required this.tooltip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;
    final color = isEnabled ? this.color : AppColors.disabled;

    final card = Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isEnabled ? AppColors.faint : AppColors.disabled,
                    fontSize: 9,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              // The pill marks the card as a button, unlike the stat cards
              // around it.
              Container(
                key: const ValueKey('recovery_action_pill'),
                width: 52,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isEnabled ? 0.15 : 0.05),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: color.withValues(alpha: isEnabled ? 0.7 : 0.3),
                  ),
                ),
                child: Opacity(
                  opacity: isEnabled ? 1 : 0.4,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: isEnabled,
        label: '$title, $value',
        hint: tooltip,
        excludeSemantics: true,
        onTap: onTap,
        child: card,
      ),
    );
  }
}
