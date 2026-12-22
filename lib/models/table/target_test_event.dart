//lib/models/table/target_test_event.dart

import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test.dart';

// What one character does to another one at the table, sent to every device
// there: the request of a test, its rolls, its end, and the damage it leads
// to. Each device works out the rest from them by itself.
sealed class TargetTestEvent {
  const TargetTestEvent();
}

class TestRequested extends TargetTestEvent {
  final TestRequest request;

  const TestRequested(this.request);
}

// One side of a test rolled.
class TestRolled extends TargetTestEvent {
  final String requestId;
  final TestSide side;
  final TestRoll roll;

  const TestRolled({
    required this.requestId,
    required this.side,
    required this.roll,
  });
}

// The initiator gave the test up, as when their turn ended without it.
class TestCancelled extends TargetTestEvent {
  final String requestId;

  const TestCancelled(this.requestId);
}

// Damage dealt to a hero, sent to the device that holds their sheet: that one
// takes the armour off and the rest off their Health, so no device changes
// the sheet of another one.
class DamageDealt extends TargetTestEvent {
  final String id;
  final RollTarget target;
  final int damage;
  final bool isPenetrating;

  // The damage this one replaces, as a reroll does: the hero gets back what
  // that one took first.
  final String? replacesId;

  const DamageDealt({
    required this.id,
    required this.target,
    required this.damage,
    this.isPenetrating = false,
    this.replacesId,
  });
}
