//lib/widgets/battle_map/awaited_button.dart

import 'package:material_ui/material_ui.dart';

// A button that waits, as for the table: a spinner takes the place of what it
// shows, and it takes no taps. [builder] makes the same button both times, with
// its icon and text in the given colour, so its size and shape stay.
class AwaitedButton extends StatelessWidget {
  static const double _spinnerSize = 18;

  final bool isWaiting;

  // Of the icon and the text of the button, and of the spinner.
  final Color color;

  final Widget Function(Color color) builder;

  const AwaitedButton({
    super.key,
    required this.isWaiting,
    required this.color,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    if (!isWaiting) return builder(color);

    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: IgnorePointer(child: builder(Colors.transparent)),
        ),
        IgnorePointer(
          child: SizedBox.square(
            key: const ValueKey('awaited-spinner'),
            dimension: _spinnerSize,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          ),
        ),
      ],
    );
  }
}
