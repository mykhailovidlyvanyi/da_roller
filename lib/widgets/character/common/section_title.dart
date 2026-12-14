//lib/widgets/character/common/section_title.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  // Whether the section under the title is shown. Only used with onToggle.
  final bool expanded;

  // Folds or unfolds the section. Null makes the title plain text with no
  // arrow.
  final VoidCallback? onToggle;

  const SectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.expanded = true,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final titleText = Text(
      title,
      style: const TextStyle(
        color: AppColors.foreground,
        fontSize: 14,
        letterSpacing: 2,
        fontWeight: FontWeight.w600,
      ),
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onToggle == null)
          titleText
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              titleText,
              const SizedBox(width: 6),
              Icon(
                expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.muted,
                size: 20,
              ),
            ],
          ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(color: AppColors.faint, fontSize: 12),
          ),
        ],
      ],
    );
    if (onToggle == null) return content;
    return Semantics(
      button: true,
      expanded: expanded,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(6),
        child: content,
      ),
    );
  }
}
