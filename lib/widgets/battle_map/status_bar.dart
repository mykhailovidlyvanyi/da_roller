//lib/widgets/battle_map/status_bar.dart

import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/status_bar_change.dart';

// A part of a bar: its colour and its share of the bar, from 0 to 1.
typedef StatusBarPart = ({Color color, double share});

enum StatusBarKind {
  // Parts next to each other in one tube.
  liquid,

  // A plate two thirds wide for the first part and one a third wide for the
  // second, see CharacterStatusService.turnLeft.
  plates,
}

// A bar of the status card. What it loses glows for a moment before it is
// gone, and what it gains shows where it is going to rise to.
class StatusBar extends StatefulWidget {
  final StatusBarKind kind;

  // Always as many of them for one bar.
  final List<StatusBarPart> parts;

  // How much the whole bar stands for, such as max Health with the bonus.
  final double scale;

  // How strongly the liquid moves, from 0 to 1.
  final double flow;

  // Dims and lights up slowly, as a heartbeat.
  final bool pulses;

  const StatusBar.liquid({
    super.key,
    required this.parts,
    this.scale = 1,
    this.flow = 0,
    this.pulses = false,
  }) : kind = StatusBarKind.liquid;

  const StatusBar.plates({super.key, required this.parts})
    : kind = StatusBarKind.plates,
      scale = 1,
      flow = 0,
      pulses = false;

  @override
  State<StatusBar> createState() => _StatusBarState();
}

class _StatusBarState extends State<StatusBar> with TickerProviderStateMixin {
  late final AnimationController _change = AnimationController(
    vsync: this,
    value: 1,
  );
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  late List<double> _from = _sharesOf(widget);
  late double _fromScale = widget.scale;

  static List<double> _sharesOf(StatusBar bar) => [
    for (final part in bar.parts) part.share,
  ];

  bool get _isStill => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateIdle();
  }

  @override
  void didUpdateWidget(StatusBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateIdle();

    final old = _sharesOf(oldWidget);
    final isRescaled = oldWidget.scale != widget.scale;
    if (listEquals(old, _sharesOf(widget)) && !isRescaled) return;

    _from = old;
    _fromScale = oldWidget.scale;
    _change.duration = Duration(milliseconds: isRescaled ? 1400 : 900);
    _isStill ? _change.value = 1 : _change.forward(from: 0);
  }

  void _updateIdle() {
    final moves = (widget.flow > 0 || widget.pulses) && !_isStill;
    if (moves == _idle.isAnimating) return;

    moves ? _idle.repeat() : _idle.reset();
  }

  @override
  void dispose() {
    _change.dispose();
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final change = StatusBarChange(
      from: _from,
      to: _sharesOf(widget),
      fromScale: _fromScale,
      toScale: widget.scale,
      progress: _change,
    );
    final colors = [for (final part in widget.parts) part.color];

    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: switch (widget.kind) {
          StatusBarKind.liquid => _LiquidPainter(
            colors: colors,
            change: change,
            idle: _idle,
            flow: widget.flow,
            pulses: widget.pulses,
          ),
          StatusBarKind.plates => _PlatesPainter(
            colors: colors,
            change: change,
          ),
        },
      ),
    );
  }
}

Color _lighter(Color color, double by) => Color.lerp(color, Colors.white, by)!;
Color _darker(Color color, double by) => Color.lerp(color, Colors.black, by)!;

// The accent colours of the app are pale for a deep liquid.
Color _deep(Color color) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withSaturation(min(1, hsl.saturation * 0.9))
      .withLightness(min(hsl.lightness, 0.46))
      .toColor();
}

// The empty groove under a bar.
void _paintGroove(Canvas canvas, RRect groove) {
  canvas
    ..drawRRect(
      groove,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.statusLost, AppColors.frameGroove],
        ).createShader(groove.outerRect),
    )
    ..drawRRect(
      groove,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppColors.statusLost,
    );
}

// What has just been lost: hot in the middle, dark at the edges.
Paint _emberPaint(Size size, double strength) =>
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _darker(AppColors.statusHit, 0.45).withValues(alpha: strength),
          _lighter(AppColors.statusHit, 0.35).withValues(alpha: strength),
          _darker(AppColors.statusHit, 0.6).withValues(alpha: strength),
        ],
        stops: const [0, 0.45, 1],
      ).createShader(Offset.zero & size);

void _paintGlint(Canvas canvas, Rect area, double at) {
  final band = Rect.fromLTWH(
    area.left - 40 + (area.width + 40) * at,
    area.top,
    40,
    area.height,
  );
  canvas.drawRect(
    band,
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.5),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(band),
  );
}

class _LiquidPainter extends CustomPainter {
  final List<Color> colors;
  final StatusBarChange change;
  final Animation<double> idle;
  final double flow;
  final bool pulses;

  _LiquidPainter({
    required this.colors,
    required this.change,
    required this.idle,
    required this.flow,
    required this.pulses,
  }) : super(repaint: Listenable.merge([change.progress, idle]));

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final tube = RRect.fromRectAndRadius(area, const Radius.circular(4));

    canvas
      ..save()
      ..clipRRect(tube);
    _paintGroove(canvas, tube);

    var left = 0.0;
    final shares = change.shares;
    for (var i = 0; i < shares.length; i++) {
      final width = size.width * shares[i];
      if (width > 0.5) {
        // The first part is the lasting one, the bonus shimmers more.
        _paintLiquid(
          canvas,
          Rect.fromLTWH(left, 0, width, size.height),
          _deep(colors[i]),
          i == 0 ? flow : max(flow, 0.8),
        );
      }
      left += width;
    }

    if (change.trail case final trail?) {
      canvas.drawRect(
        Rect.fromLTRB(
          trail.start * size.width,
          0,
          trail.end * size.width,
          size.height,
        ),
        change.isGain
            ? (Paint()
                ..color = _lighter(
                  colors.first,
                  0.4,
                ).withValues(alpha: trail.strength))
            : _emberPaint(size, trail.strength),
      );
    }

    if (left > 1) _paintSurface(canvas, left, size, colors[_lastPart(shares)]);

    if (pulses) {
      final beat = 0.5 - 0.5 * cos(idle.value * 2 * pi * 6);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, left, size.height),
        Paint()..color = Colors.black.withValues(alpha: 0.55 * beat),
      );
    }

    // The glass over it all.
    final gloss = Rect.fromLTWH(0, 1, size.width, size.height * 0.38);
    canvas.drawRect(
      gloss,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.24),
            Colors.white.withValues(alpha: 0.02),
          ],
        ).createShader(gloss),
    );
    if (change.glint case final glint?) _paintGlint(canvas, area, glint);
    canvas.restore();
  }

  static int _lastPart(List<double> shares) =>
      max(0, shares.lastIndexWhere((share) => share > 0.001));

  void _paintLiquid(Canvas canvas, Rect rect, Color color, double strength) {
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _darker(color, 0.15),
              color,
              _darker(color, 0.4),
              _darker(color, 0.72),
            ],
            stops: const [0, 0.35, 0.75, 1],
          ).createShader(rect),
      );

    // Layers of light and dark that drift against each other. Each goes a
    // whole number of waves in a cycle, so the cycle has no seam.
    for (final (index, wave) in const [
      (length: 74.0, turns: 1, height: 0.52, light: true),
      (length: 47.0, turns: -2, height: 0.7, light: false),
      (length: 31.0, turns: 2, height: 0.34, light: true),
    ].indexed) {
      final path = Path()..moveTo(rect.left, rect.bottom);
      for (var x = rect.left; x <= rect.right + 3; x += 3) {
        final angle =
            (x / wave.length - idle.value * wave.turns) * 2 * pi + index;
        path.lineTo(
          x,
          rect.height * (wave.height + sin(angle) * 0.14 * (0.4 + strength)),
        );
      }
      path
        ..lineTo(rect.right + 3, rect.bottom)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = (wave.light ? _lighter(color, 0.35) : _darker(color, 0.6))
              .withValues(alpha: 0.1 + 0.14 * strength),
      );
    }

    // Sparks that rise through a strong flow.
    if (strength > 0.5) {
      final random = Random(7);
      for (var i = 0; i < rect.width / 14; i++) {
        final x = rect.left + random.nextDouble() * rect.width;
        final start = random.nextDouble();
        final risen = (start + idle.value * (1 + i % 2)) % 1;
        canvas.drawCircle(
          Offset(
            x + sin((risen + start) * 2 * pi) * 2,
            rect.height * (1 - risen),
          ),
          0.6 + random.nextDouble() * 0.8,
          Paint()
            ..color = _lighter(
              color,
              0.7,
            ).withValues(alpha: 0.7 * sin(risen * pi)),
        );
      }
    }
    canvas.restore();
  }

  // The bright edge where the liquid ends.
  void _paintSurface(Canvas canvas, double at, Size size, Color color) {
    if (at > size.width - 1) return;

    final glow = Rect.fromLTWH(at - 10, 0, 10, size.height);
    canvas
      ..drawRect(
        glow,
        Paint()
          ..shader = LinearGradient(
            colors: [
              _lighter(color, 0.5).withValues(alpha: 0),
              _lighter(color, 0.5).withValues(alpha: 0.55),
            ],
          ).createShader(glow),
      )
      ..drawRect(
        Rect.fromLTWH(at - 1.5, 0, 1.5, size.height),
        Paint()..color = _lighter(color, 0.7),
      );
  }

  @override
  bool shouldRepaint(_LiquidPainter oldDelegate) => true;
}

class _PlatesPainter extends CustomPainter {
  final List<Color> colors;
  final StatusBarChange change;

  _PlatesPainter({required this.colors, required this.change})
    : super(repaint: change.progress);

  static const double _firstShare = 2 / 3;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final split = size.width * _firstShare;
    final slots = [
      Rect.fromLTRB(0, 0, split - _gap / 2, size.height),
      Rect.fromLTRB(split + _gap / 2, 0, size.width, size.height),
    ];

    final now = _fill(change.shares);
    // The lost plates fade, the gained ones grow.
    final before = _fill(change.from);
    final trail = change.isGain ? null : change.trail;

    for (var i = 0; i < slots.length; i++) {
      final slot = RRect.fromRectAndRadius(slots[i], const Radius.circular(3));
      canvas
        ..save()
        ..clipRRect(slot);
      _paintGroove(canvas, slot);
      _paintPlate(canvas, slots[i], now[i].share, now[i].color, seed: i);

      if (trail != null && before[i].share > now[i].share) {
        canvas.drawRect(
          Rect.fromLTRB(
            slots[i].left + slots[i].width * now[i].share,
            0,
            slots[i].left + slots[i].width * before[i].share,
            size.height,
          ),
          _emberPaint(size, trail.strength),
        );
      }
      canvas.restore();
    }

    if (change.glint case final glint?) {
      canvas
        ..save()
        ..clipRRect(
          RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(3)),
        );
      _paintGlint(canvas, Offset.zero & size, glint);
      canvas.restore();
    }
  }

  // How full each slot is.
  List<({double share, Color color})> _fill(List<double> shares) => [
    (share: min(1, shares.first / _firstShare), color: colors.first),
    (share: min(1, shares.last / (1 - _firstShare)), color: colors.last),
  ];

  void _paintPlate(
    Canvas canvas,
    Rect slot,
    double share,
    Color color, {
    required int seed,
  }) {
    if (share <= 0.005) return;

    final plate = Rect.fromLTWH(
      slot.left,
      slot.top,
      slot.width * share,
      slot.height,
    );
    canvas
      ..save()
      ..clipRect(plate)
      ..drawRect(
        plate,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _lighter(color, 0.35),
              _darker(color, 0.1),
              _darker(color, 0.45),
              _darker(color, 0.2),
              _darker(color, 0.6),
            ],
            stops: const [0, 0.3, 0.55, 0.8, 1],
          ).createShader(plate),
      );

    // Brushed metal with a few deeper scratches.
    final random = Random(seed + 3);
    for (var i = 0; i < 26; i++) {
      final y = slot.top + random.nextDouble() * slot.height;
      final x = slot.left + random.nextDouble() * slot.width;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 10 + random.nextDouble() * 40, y),
        Paint()
          ..strokeWidth = 0.6
          ..color = (i.isEven ? Colors.white : Colors.black).withValues(
            alpha: 0.14,
          ),
      );
    }
    for (var i = 0; i < 4; i++) {
      final from = Offset(
        slot.left + random.nextDouble() * slot.width,
        slot.top + random.nextDouble() * slot.height,
      );
      final way = Offset(6 + random.nextDouble() * 10, 5);
      canvas
        ..drawLine(
          from,
          from + way,
          Paint()..color = Colors.black.withValues(alpha: 0.4),
        )
        ..drawLine(
          from + const Offset(0, 1),
          from + way + const Offset(0, 1),
          Paint()
            ..strokeWidth = 0.7
            ..color = Colors.white.withValues(alpha: 0.35),
        );
    }

    // The bevel.
    canvas
      ..drawRect(
        Rect.fromLTWH(plate.left, plate.top, plate.width, 1.2),
        Paint()..color = Colors.white.withValues(alpha: 0.6),
      )
      ..drawRect(
        Rect.fromLTWH(plate.left, plate.top, 1.2, plate.height),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      )
      ..drawRect(
        Rect.fromLTWH(plate.right - 1.5, plate.top, 1.5, plate.height),
        Paint()..color = Colors.black.withValues(alpha: 0.5),
      )
      ..drawRect(
        Rect.fromLTWH(plate.left, plate.bottom - 1.5, plate.width, 1.5),
        Paint()..color = Colors.black.withValues(alpha: 0.5),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PlatesPainter oldDelegate) => true;
}
