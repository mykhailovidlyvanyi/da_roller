//lib/widgets/common/tap_tooltip.dart

import 'package:material_ui/material_ui.dart';

/// A tooltip that a tap shows, with a finger or a mouse. The tap trigger of
/// [Tooltip] ignores the mouse: a click only hides the hover tooltip.
class TapTooltip extends StatefulWidget {
  final String message;
  final Widget child;

  const TapTooltip({super.key, required this.message, required this.child});

  @override
  State<TapTooltip> createState() => _TapTooltipState();
}

class _TapTooltipState extends State<TapTooltip> {
  final _tooltip = GlobalKey<TooltipState>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _tooltip.currentState?.ensureTooltipVisible(),
      child: Tooltip(
        key: _tooltip,
        message: widget.message,
        triggerMode: TooltipTriggerMode.manual,
        child: widget.child,
      ),
    );
  }
}
