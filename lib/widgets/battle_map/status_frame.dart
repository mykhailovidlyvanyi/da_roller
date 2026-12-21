//lib/widgets/battle_map/status_frame.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

// A worn iron plate with a bronze edge, cut corners and rivets.
class StatusFrame extends StatelessWidget {
  final Widget child;

  const StatusFrame({super.key, required this.child});

  static const double thickness = 9;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: const _FramePainter(),
        child: Padding(padding: const EdgeInsets.all(thickness), child: child),
      ),
    );
  }
}

// The bronze of the edges, lit from the top left.
const _bronze = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    AppColors.frameBronzeLight,
    AppColors.frameBronze,
    AppColors.frameBronzeDark,
    AppColors.frameBronze,
    AppColors.frameBronzeDark,
  ],
  stops: [0, 0.25, 0.55, 0.75, 1],
);

// A thin bronze edge around something set into the frame.
class StatusInset extends StatelessWidget {
  final Widget child;

  const StatusInset({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: _bronze,
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.statusLost,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(1.5),
      child: ClipRRect(borderRadius: BorderRadius.circular(4), child: child),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter();

  static const double _cut = 10;

  static Path _outline(Rect rect, double cut) => Path()
    ..addPolygon([
      Offset(rect.left + cut, rect.top),
      Offset(rect.right - cut, rect.top),
      Offset(rect.right, rect.top + cut),
      Offset(rect.right, rect.bottom - cut),
      Offset(rect.right - cut, rect.bottom),
      Offset(rect.left + cut, rect.bottom),
      Offset(rect.left, rect.bottom - cut),
      Offset(rect.left, rect.top + cut),
    ], true);

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final outline = _outline(area, _cut);

    canvas
      ..drawShadow(outline, Colors.black, 6, true)
      ..drawPath(
        outline,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.frameIronLight,
              AppColors.frameIron,
              AppColors.frameGroove,
            ],
          ).createShader(area),
      );

    _paintWear(canvas, outline, size);

    canvas
      ..drawPath(
        _outline(area.deflate(1), _cut),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..shader = _bronze.createShader(area),
      )
      ..drawPath(
        _outline(area.deflate(3.5), _cut - 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.black.withValues(alpha: 0.6),
      );

    for (final corner in [
      const Offset(8.5, 8.5),
      Offset(size.width - 8.5, 8.5),
      Offset(8.5, size.height - 8.5),
      Offset(size.width - 8.5, size.height - 8.5),
    ]) {
      _paintRivet(canvas, corner);
    }
  }

  // Specks and scratches, the same on every paint.
  void _paintWear(Canvas canvas, Path outline, Size size) {
    final random = Random(11);
    canvas
      ..save()
      ..clipPath(outline);
    for (var i = 0; i < 160; i++) {
      final at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final color = (i.isEven ? AppColors.frameBronzeLight : Colors.black)
          .withValues(alpha: 0.05 + random.nextDouble() * 0.12);
      if (i % 5 == 0) {
        canvas.drawLine(
          at,
          at +
              Offset(4 + random.nextDouble() * 12, random.nextDouble() * 6 - 3),
          Paint()
            ..strokeWidth = 0.7
            ..color = color,
        );
      } else {
        canvas.drawCircle(
          at,
          random.nextDouble() * 1.4,
          Paint()..color = color,
        );
      }
    }
    canvas.restore();
  }

  void _paintRivet(Canvas canvas, Offset center) {
    final rect = Rect.fromCircle(center: center, radius: 3);
    canvas
      ..drawCircle(
        center + const Offset(0, 0.8),
        3.4,
        Paint()..color = Colors.black.withValues(alpha: 0.7),
      )
      ..drawCircle(
        center,
        2.8,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.4, -0.5),
            colors: [
              AppColors.frameBronzeLight,
              AppColors.frameBronze,
              AppColors.frameBronzeDark,
            ],
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => false;
}
