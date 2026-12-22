//lib/widgets/battle_map/effects/floating_text_effect.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';

// A number that floats up over a token and fades: the Health it lost or got
// back. Its dark outline keeps it readable over the fire.
class FloatingTextEffect extends MapEffect {
  static const double _seconds = 1.6;
  static const double _fadeSeconds = 0.6;
  static const double _rise = 27;

  // Above the middle of the token.
  static const double _above = 34;

  static const damageColor = Color(0xFFFFD9A0);
  static const healingColor = Color(0xFFB6F27A);

  // How long it takes to float out of the way of the next one.
  static const double _clearSeconds = 1;

  final Offset at;
  final String text;
  final Color color;
  final double fontSize;

  // Lifts it over the texts already there, in lines.
  final int line;
  double _time = 0;

  late final TextPainter _outline = _painterOf(
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF1B1B1B),
  );
  late final TextPainter _fill = _painterOf(Paint()..color = color);

  FloatingTextEffect({
    required this.at,
    required this.text,
    this.color = damageColor,
    this.fontSize = 26,
    this.line = 0,
  });

  FloatingTextEffect.damage({
    required Offset at,
    required int amount,
    int line = 0,
  }) : this(at: at, text: '-$amount', line: line);

  FloatingTextEffect.healing({
    required Offset at,
    required int amount,
    int line = 0,
  }) : this(at: at, text: '+$amount', color: healingColor, line: line);

  TextPainter _painterOf(Paint paint) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        foreground: paint,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  // Whether another text over the same place would cover this one.
  bool covers(Offset place) => place == at && _time < _clearSeconds;

  @override
  bool get isDone => _time >= _seconds;

  @override
  void step(double dt, MapEffectScene scene) => _time += dt;

  @override
  void paintTop(Canvas canvas, MapEffectScene scene) {
    final opacity = ((_seconds - _time) / _fadeSeconds).clamp(0.0, 1.0);
    if (opacity == 0) return;

    final corner =
        at -
        Offset(
          _fill.width / 2,
          _fill.height / 2 + _above + _rise * _time + line * fontSize,
        );
    final isFading = opacity < 1;

    // Fades the outline and the text as one.
    if (isFading) {
      canvas.saveLayer(
        (corner & _fill.size).inflate(6),
        Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
      );
    }
    _outline.paint(canvas, corner);
    _fill.paint(canvas, corner);
    if (isFading) canvas.restore();
  }

  @override
  void dispose() {
    _outline.dispose();
    _fill.dispose();
  }
}
