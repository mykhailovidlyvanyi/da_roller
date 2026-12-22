//lib/controllers/target_tests_controller.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';
import 'package:da_roller/services/target_test_service.dart';

// The tests between characters at the table: who has to roll what, and how
// each test came out. It changes only on the events the exchange brings back,
// its own ones included, so every device keeps the same tests.
class TargetTestsController extends ChangeNotifier {
  final TargetTestExchange _exchange;
  late final StreamSubscription<TargetTestEvent> _subscription;

  // Open tests by request id, oldest first.
  final Map<String, _OpenTest> _tests = {};

  // Sync: each one already comes a moment after it was sent.
  final _damage = StreamController<DamageDealt>.broadcast(sync: true);

  bool _isDisposed = false;

  TargetTestsController({TargetTestExchange? exchange})
    : _exchange = exchange ?? LocalTargetTestExchange() {
    _subscription = _exchange.events.listen(_apply);
  }

  // Damage dealt to heroes, for the device that holds their sheets.
  Stream<DamageDealt> get damageDealt => _damage.stream;

  TestRequest? requestById(String id) => _tests[id]?.request;

  // The tests [characterId] still has to roll, oldest first.
  List<TestRequest> awaitingRollOf(String characterId) => [
    for (final test in _tests.values)
      if (test.request.rollingSideOf(characterId) case final side?
          when test.rolls[side] == null && test.outcome is! TestWon)
        test.request,
  ];

  // The tests an NPC takes part in, each with the side of the NPC, oldest
  // first. The settled ones stay until the initiator closes them.
  List<({TestRequest request, TestSide side})> get involvingNpcs => [
    for (final test in _tests.values)
      for (final side in test.request.rollingSides)
        if (test.request.partyOf(side).isNpc)
          (request: test.request, side: side),
  ];

  // The open tests the NPCs started, settled ones too.
  List<TestRequest> get askedByNpcs => [
    for (final test in _tests.values)
      if (test.request.initiator.isNpc) test.request,
  ];

  // Whether [side] still has to roll its part of the test.
  bool isAwaiting(String requestId, TestSide side) {
    final test = _tests[requestId];

    return test != null &&
        test.request.rollingSides.contains(side) &&
        test.rolls[side] == null &&
        test.outcome is! TestWon;
  }

  // The tests [actorId], see TestParty.actorId, started that are not settled yet.
  List<TestRequest> awaitedFrom(String actorId) => [
    for (final test in _tests.values)
      if (test.request.initiator.actorId == actorId && test.outcome is! TestWon)
        test.request,
  ];

  // The open tests [actorId] takes part in, on either side, oldest first.
  List<TestRequest> involving(String actorId) => [
    for (final test in _tests.values)
      if (test.request.initiator.actorId == actorId ||
          test.request.target.actorId == actorId)
        test.request,
  ];

  TestOutcome? outcomeOf(String requestId) => _tests[requestId]?.outcome;

  TestRoll? rollOf(String requestId, TestSide side) =>
      _tests[requestId]?.rolls[side];

  // Whether the last rolls of the test were a tie, so both roll again.
  bool wasTied(String requestId) => _tests[requestId]?.wasTied ?? false;

  // Asks [target] for the test and returns the id of the request.
  String request({
    required TestParty initiator,
    required TestParty target,
    required List<String> focusIds,
    required TestDifficulty difficulty,
    required TestSource source,
  }) {
    final request = TestRequest(
      id: const Uuid().v4(),
      initiator: initiator,
      target: target,
      focusIds: focusIds,
      difficulty: difficulty,
      source: source,
    );

    unawaited(_exchange.send(TestRequested(request)));
    return request.id;
  }

  void submitRoll(String requestId, TestSide side, TestRoll roll) {
    unawaited(
      _exchange.send(TestRolled(requestId: requestId, side: side, roll: roll)),
    );
  }

  void cancel(String requestId) {
    if (_tests.containsKey(requestId)) {
      unawaited(_exchange.send(TestCancelled(requestId)));
    }
  }

  // Gives up the tests [actorId] started, as when a new turn of theirs
  // starts.
  void cancelAllBy(String actorId) {
    for (final test in _tests.values.toList()) {
      if (test.request.initiator.actorId == actorId) {
        unawaited(_exchange.send(TestCancelled(test.request.id)));
      }
    }
  }

  // Sends [damage] to the device of the hero [target] and returns its id, so
  // a reroll can replace it.
  String dealDamage({
    required RollTarget target,
    required int damage,
    bool isPenetrating = false,
    String? replacesId,
  }) {
    final id = const Uuid().v4();

    unawaited(
      _exchange.send(
        DamageDealt(
          id: id,
          target: target,
          damage: damage,
          isPenetrating: isPenetrating,
          replacesId: replacesId,
        ),
      ),
    );
    return id;
  }

  void _apply(TargetTestEvent event) {
    if (_isDisposed) return;

    switch (event) {
      case TestRequested(:final request):
        _tests[request.id] = _OpenTest(request);
      case TestRolled(:final requestId, :final side, :final roll):
        final test = _tests[requestId];
        if (test == null) return;

        test.rolls[side] = roll;
        test.wasTied = false;

        // Nothing settles a tie: both roll again.
        if (test.outcome is TestTie) {
          test.rolls.clear();
          test.wasTied = true;
        }
      case TestCancelled(:final requestId):
        if (_tests.remove(requestId) == null) return;
      case DamageDealt():
        _damage.add(event);
        return;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_subscription.cancel());
    unawaited(_damage.close());
    unawaited(_exchange.close());
    super.dispose();
  }
}

class _OpenTest {
  final TestRequest request;
  final Map<TestSide, TestRoll> rolls = {};
  bool wasTied = false;

  _OpenTest(this.request);

  TestOutcome get outcome => TargetTestService.outcomeOf(request, rolls);
}
