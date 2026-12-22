//lib/widgets/common/raised_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

// A raised surface with an outline in an accent color and a deep shadow, so
// the panel stands out from the dark sheet behind it. The content is clipped
// to the rounded corners, the shadow is not.
class RaisedPanel extends StatelessWidget {
  static final shadow = [
    BoxShadow(
      color: AppColors.scrim.withValues(alpha: 0.7),
      blurRadius: 16,
      spreadRadius: 2,
    ),
  ];

  // Room the shadow takes beyond the edges of a panel.
  static const shadowRoom = 24.0;

  final Color color;
  final Color accent;
  final BorderRadius borderRadius;
  final Widget child;

  const RaisedPanel({
    super.key,
    required this.color,
    required this.accent,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(12)),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
        border: Border.all(color: accent.withValues(alpha: 0.6)),
        boxShadow: shadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
