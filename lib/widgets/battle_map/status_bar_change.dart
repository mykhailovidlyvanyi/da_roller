//lib/widgets/battle_map/status_bar_change.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

// The way of a bar from its old shares to the new ones.
//
// When the whole bar stands for more or less than before, as with a bonus that
// came or went, it goes in two steps, so that a loss never looks like a gain:
// what is lost burns out on the old scale before the bar takes the new one,
// and what is gained rises after it.
class StatusBarChange {
  final List<double> from;
  final List<double> to;

  // How much the whole bar stood for and stands for now.
  final double fromScale;
  final double toScale;
  final Animation<double> progress;

  const StatusBarChange({
    required this.from,
    required this.to,
    this.fromScale = 1,
    this.toScale = 1,
    required this.progress,
  });

  // The part of the time the new scale takes.
  static const double _rescaleTime = 0.35;

  static double _sum(List<double> shares) =>
      shares.fold(0, (sum, share) => sum + share);

  static List<double> _between(List<double> a, List<double> b, double at) => [
    for (var i = 0; i < a.length; i++) a[i] + (b[i] - a[i]) * at,
  ];

  // [shares] of a bar that stands for [scale] on one that stands for [other].
  static List<double> _onScale(
    List<double> shares,
    double scale,
    double other,
  ) => [for (final share in shares) other > 0 ? share * scale / other : 0];

  bool get _rescales => fromScale != toScale;

  bool get isGain => _sum(to) * toScale > _sum(from) * fromScale;

  // From 0 to 1 while the loss burns out or the gain rises.
  double get _changeProgress {
    if (!_rescales) return progress.value;

    final time = isGain ? progress.value - _rescaleTime : progress.value;
    return (time / (1 - _rescaleTime)).clamp(0, 1);
  }

  // From 0 to 1 while the bar takes the new scale.
  double get _rescaleProgress {
    if (!_rescales) return isGain ? 1 : 0;

    final time = isGain ? progress.value : progress.value - (1 - _rescaleTime);
    return Curves.easeInOut.transform((time / _rescaleTime).clamp(0, 1));
  }

  List<double> get shares {
    if (progress.value >= 1) return to;

    if (isGain) {
      final start = _onScale(from, fromScale, toScale);
      return _changeProgress > 0
          ? _between(
              start,
              to,
              Curves.easeInOutCubic.transform(_changeProgress),
            )
          : _between(from, start, _rescaleProgress);
    }

    // It falls at once and leaves a trail.
    final end = _onScale(to, toScale, fromScale);
    return _rescaleProgress > 0
        ? _between(end, to, _rescaleProgress)
        : _between(
            from,
            end,
            Curves.easeOut.transform(min(1, _changeProgress * 6)),
          );
  }

  // The part that burns out or is still to rise, and how bright it is.
  ({double start, double end, double strength})? get trail {
    final at = _changeProgress;
    if (at >= 1 || (isGain && at <= 0 && _rescales)) return null;

    final now = _sum(shares);
    final edge = _sum(isGain ? to : from);
    if ((edge - now).abs() < 0.001) return null;

    return (
      start: now,
      end: edge,
      strength: isGain
          ? 0.35
          : 1 - Curves.easeIn.transform(max(0, at * 1.5 - 0.5)),
    );
  }

  // A glint that runs along the bar when it gains something.
  double? get glint {
    final at = _changeProgress;
    return isGain && at > 0 && at < 1 ? at : null;
  }
}
