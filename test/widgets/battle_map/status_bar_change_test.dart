//test/widgets/battle_map/status_bar_change_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/status_bar_change.dart';

void main() {
  Matcher near(List<double> shares) => pairwiseCompare<double, double>(
    shares,
    (expected, actual) => (expected - actual).abs() < 0.001,
    'near',
  );

  // Health 10 of 20 and a bonus of 5 that comes or goes.
  const withBonus = [0.4, 0.2];
  const without = [0.5, 0.0];

  StatusBarChange change(double at, {required bool isGain}) => StatusBarChange(
    from: isGain ? without : withBonus,
    to: isGain ? withBonus : without,
    fromScale: isGain ? 20 : 25,
    toScale: isGain ? 25 : 20,
    progress: AlwaysStoppedAnimation(at),
  );

  test('a lost bonus burns out before the bar takes the new scale', () {
    final burning = change(0.3, isGain: false);
    expect(burning.shares, near([0.4, 0]));
    expect(burning.trail!.start, closeTo(0.4, 0.001));
    expect(burning.trail!.end, closeTo(0.6, 0.001));

    final rescaling = change(0.85, isGain: false);
    expect(rescaling.trail, isNull);
    expect(rescaling.shares.first, inExclusiveRange(0.4, 0.5));
    expect(change(1, isGain: false).shares, without);
  });

  test('a new bonus rises after the bar took the new scale', () {
    final rescaling = change(0.2, isGain: true);
    expect(rescaling.trail, isNull);
    expect(rescaling.shares.first, inExclusiveRange(0.4, 0.5));

    final rising = change(0.5, isGain: true);
    expect(rising.shares.first, closeTo(0.4, 0.001));
    expect(rising.trail!.end, closeTo(0.6, 0.001));
    expect(change(1, isGain: true).shares, withBonus);
  });

  test('damage to a bonus over full Health leaves a trail', () {
    const hit = StatusBarChange(
      from: [0.5, 0.5],
      to: [0.8, 0.2],
      fromScale: 40,
      toScale: 25,
      progress: AlwaysStoppedAnimation(0.3),
    );
    expect(hit.shares, near([0.5, 0.125]));
    expect(hit.trail!.end, 1);
  });
}
