//lib/widgets/common/pulsing_highlight.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

// Makes the text of [child] pulse in [color] while [isOn], to show what to
// tap next. All [child] paints takes the colour, so it should hold text only.
// With animations turned off on the device it is lit without pulsing.
class PulsingHighlight extends StatefulWidget {
  static const Duration period = Duration(milliseconds: 700);

  final bool isOn;
  final Widget child;
  final Color color;

  const PulsingHighlight({
    super.key,
    required this.isOn,
    required this.child,
    this.color = AppColors.testRequest,
  });

  @override
  State<PulsingHighlight> createState() => _PulsingHighlightState();
}

class _PulsingHighlightState extends State<PulsingHighlight>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: PulsingHighlight.period,
  );

  bool _pulses = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(covariant PulsingHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  void _update() {
    final pulses = widget.isOn && !MediaQuery.disableAnimationsOf(context);
    if (pulses == _pulses) return;

    _pulses = pulses;
    if (pulses) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isOn) return widget.child;

    return AnimatedBuilder(
      animation: _pulse,
      child: widget.child,
      builder: (context, child) {
        final color = widget.color.withValues(alpha: 0.3 + 0.7 * _pulse.value);

        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) =>
              LinearGradient(colors: [color, color]).createShader(bounds),
          child: child,
        );
      },
    );
  }
}
