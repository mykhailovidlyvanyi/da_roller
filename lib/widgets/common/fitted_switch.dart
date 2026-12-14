//lib/widgets/common/fitted_switch.dart

import 'package:material_ui/material_ui.dart';

// A switch scaled down to the height of [heightOf], a line of text that is
// never shown. Rows of fields and cards keep one height when some of them
// hold a switch instead of text.
class FittedSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  // Sets the height. Laid out but invisible.
  final Widget heightOf;

  final AlignmentGeometry alignment;

  const FittedSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.heightOf,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: alignment,
      children: [
        ExcludeSemantics(child: Opacity(opacity: 0, child: heightOf)),
        Positioned.fill(
          child: FittedBox(
            alignment: alignment,
            child: Switch(
              value: value,
              onChanged: onChanged,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
      ],
    );
  }
}
