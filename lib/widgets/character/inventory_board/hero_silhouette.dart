//lib/widgets/character/inventory_board/hero_silhouette.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A hero in a hooded, billowing cape behind the equipment slots. The figure carries no
/// weapon and shows no race, class or gender, so it suits any character.
class HeroSilhouette extends StatelessWidget {
  final Color color;

  /// Lines between the parts of the armour, the color of what is behind.
  final Color lineColor;

  const HeroSilhouette({
    super.key,
    required this.color,
    required this.lineColor,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(painter: _SilhouettePainter(color, lineColor)),
  );
}

class _SilhouettePainter extends CustomPainter {
  // The board the figure is drawn on, scaled to fit. Its middle is x = 0.
  static const Size _board = Size(140, 200);

  final Color color;
  final Color lineColor;

  const _SilhouettePainter(this.color, this.lineColor);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = min(size.width / _board.width, size.height / _board.height);

    canvas
      ..translate(size.width / 2, (size.height - _board.height * scale) / 2)
      ..scale(scale);

    final fill = Paint()..color = color;
    final line = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(_cape, Paint()..color = Color.lerp(lineColor, color, 0.5)!);
    for (final fold in _capeFolds) {
      canvas.drawPath(fold, line);
    }
    // Back to front, so that each part covers the one it lies on.
    for (final part in [_leg, _boot, _arm, _gauntlet, _torso, _pauldron]) {
      for (final side in [part, _mirrored(part)]) {
        canvas
          ..drawPath(side, fill)
          ..drawPath(side, line);
      }
    }
    for (final part in [_belt, _hood]) {
      canvas
        ..drawPath(part, fill)
        ..drawPath(part, line);
    }
    canvas.drawPath(_face, Paint()..color = lineColor);
  }

  static Path _mirrored(Path path) =>
      path.transform(Matrix4.diagonal3Values(-1, 1, 1).storage);

  // Blown to the right, so the figure is not a mirror image of itself.
  static final Path _cape = Path()
    ..moveTo(-20, 36)
    ..cubicTo(-38, 70, -38, 120, -46, 172)
    ..quadraticBezierTo(-36, 178, -28, 170)
    ..quadraticBezierTo(-16, 180, -4, 170)
    ..quadraticBezierTo(12, 182, 26, 170)
    ..quadraticBezierTo(44, 178, 66, 158)
    ..cubicTo(50, 130, 44, 80, 20, 36)
    ..close();

  static final List<Path> _capeFolds = [
    Path()
      ..moveTo(-26, 90)
      ..quadraticBezierTo(-28, 130, -34, 174),
    Path()
      ..moveTo(26, 90)
      ..quadraticBezierTo(32, 135, 46, 172),
    Path()
      ..moveTo(4, 110)
      ..quadraticBezierTo(4, 140, 8, 174),
  ];

  // The hood of the cape, lying on the shoulders.
  static final Path _hood = Path()
    ..moveTo(0, 1)
    ..cubicTo(9, 3, 14, 10, 13, 20)
    ..quadraticBezierTo(13, 29, 22, 36)
    ..quadraticBezierTo(12, 45, 0, 47)
    ..quadraticBezierTo(-12, 45, -22, 36)
    ..quadraticBezierTo(-13, 29, -13, 20)
    ..cubicTo(-14, 10, -9, 3, 0, 1)
    ..close();

  // The face is lost in its shadow.
  static final Path _face = Path()
    ..moveTo(0, 8)
    ..cubicTo(6, 10, 9, 15, 8.5, 21)
    ..quadraticBezierTo(7, 29, 0, 33)
    ..quadraticBezierTo(-7, 29, -8.5, 21)
    ..cubicTo(-9, 15, -6, 10, 0, 8)
    ..close();

  // The parts below are the right half of the body.

  // Wide at the chest, narrow at the waist.
  static final Path _torso = Path()
    ..moveTo(0, 26)
    ..lineTo(6, 26)
    ..quadraticBezierTo(7, 33, 16, 35)
    ..quadraticBezierTo(27, 40, 26, 52)
    ..quadraticBezierTo(24, 68, 16, 84)
    ..lineTo(18, 98)
    ..lineTo(0, 106)
    ..close();

  static final Path _belt = Path()
    ..moveTo(-16.5, 86)
    ..quadraticBezierTo(0, 92, 16.5, 86)
    ..lineTo(17.5, 93)
    ..quadraticBezierTo(0, 99, -17.5, 93)
    ..close();

  static final Path _pauldron = Path()
    ..moveTo(15, 36)
    ..quadraticBezierTo(30, 28, 39, 42)
    ..quadraticBezierTo(42, 49, 40, 55)
    ..quadraticBezierTo(30, 47, 19, 51)
    ..quadraticBezierTo(15, 44, 15, 36)
    ..close();

  static final Path _arm = Path()
    ..moveTo(26, 46)
    ..lineTo(38, 48)
    ..quadraticBezierTo(44, 62, 43, 76)
    ..lineTo(34, 78)
    ..quadraticBezierTo(30, 64, 25, 58)
    ..close();

  // The forearm with a clenched fist.
  static final Path _gauntlet = Path()
    ..moveTo(32, 73)
    ..lineTo(46, 71)
    ..quadraticBezierTo(48, 86, 45, 98)
    ..quadraticBezierTo(48, 105, 43, 110)
    ..quadraticBezierTo(36, 112, 34, 105)
    ..quadraticBezierTo(33, 101, 36, 97)
    ..quadraticBezierTo(35, 84, 32, 73)
    ..close();

  static final Path _leg = Path()
    ..moveTo(0, 96)
    ..lineTo(18, 94)
    ..quadraticBezierTo(27, 116, 29, 146)
    ..lineTo(15, 148)
    ..quadraticBezierTo(11, 126, 0, 110)
    ..close();

  static final Path _boot = Path()
    ..moveTo(12, 140)
    ..quadraticBezierTo(22, 133, 31, 139)
    ..quadraticBezierTo(35, 156, 32, 180)
    ..quadraticBezierTo(42, 187, 43, 194)
    ..lineTo(20, 194)
    ..quadraticBezierTo(20, 164, 12, 140)
    ..close();

  @override
  bool shouldRepaint(_SilhouettePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.lineColor != lineColor;
}
