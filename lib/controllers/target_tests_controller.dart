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
// each test came out. Every device works it out by itself from the events of
// all, its own included. Those of this device count here at once, whether the
// table can be reached or not, and go on to the table one by one.
class TargetTestsController extends ChangeNotifier {
  // Between two tries to send an event to a table that is out of reach.
  static const _resendDelay = Duration(seconds: 3);

  // How long the last events may take while this device leaves the table.
  static const _goodbyeTimeout = Duration(seconds: 2);

  final _local = LocalTargetTestExchange();
  late final StreamSubscription<TargetTestEvent> _localEvents;

  // The table this device sits at. Null while it is away.
  TargetTestExchange? _table;
  StreamSubscription<TargetTestEvent>? _tableEvents;

  // What the table has not got from this device yet, oldest first.
  final List<TargetTestEvent> _unsent = [];
  Timer? _resendTimer;
  bool _isSending = false;

  // The ids of all the events so far: the table brings those of this device
  // back, and may bring one twice.
  final Set<String> _seenIds = {};

  // Open tests by request id, oldest first.
  final Map<String, _OpenTest> _tests = {};

  // Sync: each one already comes a moment after it was sent.
  final _damage = StreamController<DamageDealt>.broadcast(sync: true);

  final _attacksRolled = StreamController<AttackRolled>.broadcast(sync: true);
  final _attacksAnswered = StreamController<AttackAnswered>.broadcast(
    sync: true,
  );

  // The attacks of this device that wait for an answer, by id, oldest first.
  // They stay when the table is left, and ask again at the next one.
  final Map<String, AttackRolled> _awaitedAttacks = {};

  // Every answer so far, by the id of the attack.
  final Map<String, ({bool? isHit})> _answers = {};

  bool _isDisposed = false;

  // Whether a hero or an NPC is played on this device. Nobody else at the table
  // rolls for them.
  final bool Function(TestParty party)? isHere;

  TargetTestsController({this.isHere}) {
    _localEvents = _local.events.listen((event) => _apply(event, isOwn: true));
  }

  void connect(TargetTestExchange table) {
    unawaited(_tableEvents?.cancel());
    _resendTimer?.cancel();
    _unsent.clear();
    _table = table;
    _isSending = false;
    _tableEvents = table.events.listen(_apply);

    final wanted = OpenTestsWanted(const Uuid().v4());
    _seenIds.add(wanted.id);
    _sendToTable([wanted, ..._ownOpenEvents()]);
  }

  List<TargetTestEvent> _ownOpenEvents() => [
    ..._ownTestsForOthers(),
    ..._awaitedAttacks.values,
  ];

  // The open tests of this device that somebody else has to roll, for those at
  // the table who may not know of them yet. They count once in any case.
  List<TargetTestEvent> _ownTestsForOthers() => [
    for (final test in _tests.values)
      if (test.isOwn && _waitsForOthers(test.request)) ...[
        TestRequested(test.request),
        ...test.rolls.values,
      ],
  ];

  // Leaves the table, and gives the tests up: the other side may be out of
  // reach from now on, and the table does not wait for this device. What this
  // device asked for stays here if it is settled, as it still changes the
  // damage, or if nobody else has to roll. Done once the table knows, or takes
  // too long to hear it.
  Future<void> disconnect() async {
    final table = _table;
    if (table == null) return;

    final last = [
      ..._unsent,
      for (final test in _tests.values)
        if (test.isOwn || _waitsForThisDevice(test.request))
          TestCancelled(test.request.id),
    ];
    unawaited(_tableEvents?.cancel());
    _tableEvents = null;
    _resendTimer?.cancel();
    final unsentCancels = _unsent.whereType<TestCancelled>().toList();
    _unsent.clear();
    _table = null;
    for (final test in _tests.values.toList()) {
      if (test.isOwn && !_waitsForOthers(test.request)) continue;

      _tests.remove(test.request.id);
      // The table may not hear the goodbye. It then asks for the same test when
      // this device is back.
      _seenIds
        ..remove(test.request.id)
        ..removeAll([for (final roll in test.rolls.values) roll.id]);
    }
    // The same goes for what was given up while the table was out of reach.
    for (final event in unsentCancels) {
      _seenIds
        ..remove(event.requestId)
        ..remove(event.id);
    }
    notifyListeners();

    try {
      await Future(() async {
        for (final event in last) {
          await table.send(event);
        }
      }).timeout(_goodbyeTimeout);
    } catch (error) {
      debugPrint('The table did not hear the last of the tests: $error');
    }
  }

  bool _waitsForThisDevice(TestRequest request) =>
      _awaitedSidesOf(request).any((side) => _isSideHere(request, side));

  bool _waitsForOthers(TestRequest request) =>
      _awaitedSidesOf(request).any((side) => !_isSideHere(request, side));

  Iterable<TestSide> _awaitedSidesOf(TestRequest request) =>
      request.rollingSides.where((side) => isAwaiting(request.id, side));

  bool _isSideHere(TestRequest request, TestSide side) =>
      isHere?.call(request.partyOf(side)) ?? false;

  void _send(TargetTestEvent event, {bool toTable = true}) {
    unawaited(_local.send(event));
    if (toTable) _sendToTable([event]);
  }

  void _sendToTable(List<TargetTestEvent> events) {
    if (_table == null) return;

    _unsent.addAll(events);
    unawaited(_sendUnsent());
  }

  // One at a time, so the table gets them in their order.
  Future<void> _sendUnsent() async {
    final table = _table;
    if (table == null || _isSending) return;

    _isSending = true;
    _resendTimer?.cancel();
    while (_unsent.isNotEmpty) {
      try {
        await table.send(_unsent.first);
      } catch (error) {
        if (!identical(table, _table)) return;

        debugPrint('A test was not sent to the table: $error');
        _isSending = false;
        _resendTimer = Timer(_resendDelay, _sendUnsent);
        return;
      }
      if (!identical(table, _table)) return;

      _unsent.removeAt(0);
    }
    _isSending = false;
  }

  // Damage dealt, for the device that holds the sheet of the target.
  Stream<DamageDealt> get damageDealt => _damage.stream;

  // The attacks that need an answer. One comes again when it is asked again.
  Stream<AttackRolled> get attacksRolled => _attacksRolled.stream;

  Stream<AttackAnswered> get attacksAnswered => _attacksAnswered.stream;

  // Null while the attack waits for its answer.
  ({bool? isHit})? answerTo(String attackId) => _answers[attackId];

  // Whether somebody else may answer.
  bool get isAtTable => _table != null;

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
      _tests[requestId]?.rolls[side]?.roll;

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

    _send(TestRequested(request));
    return request.id;
  }

  void submitRoll(String requestId, TestSide side, TestRoll roll) {
    _send(
      TestRolled(
        id: const Uuid().v4(),
        requestId: requestId,
        side: side,
        roll: roll,
      ),
    );
  }

  void cancel(String requestId) {
    if (_tests.containsKey(requestId)) {
      _send(TestCancelled(requestId));
    }
  }

  // Gives up the tests [actorId] started, as when a new turn of theirs
  // starts.
  void cancelAllBy(String actorId) {
    for (final test in _tests.values.toList()) {
      if (test.request.initiator.actorId == actorId) {
        _send(TestCancelled(test.request.id));
      }
    }
  }

  // Asks the device with the sheet of the target whether the attack hit.
  void askAttack(AttackRolled attack) {
    _awaitedAttacks[attack.attackId] = attack;
    _send(attack);
  }

  void answerAttack(String attackId, bool? isHit) =>
      _send(AttackAnswered(attackId, isHit: isHit));

  // Sends [damage] to the device of [target], which may be this one, and
  // returns its id, so a reroll can replace it. Damage with the same [damageId] is dealt once.
  String dealDamage({
    required RollTarget target,
    required int damage,
    bool isPenetrating = false,
    String? replacesId,
    String? damageId,
  }) {
    final id = damageId ?? const Uuid().v4();

    _send(
      DamageDealt(
        id: id,
        target: target,
        damage: damage,
        isPenetrating: isPenetrating,
        replacesId: replacesId,
      ),
      // Nobody else has the sheet of a hero of this device.
      toTable:
          target.characterId == null ||
          !(isHere?.call(
                TestParty(
                  characterId: target.characterId,
                  name: target.name,
                  tokenId: target.tokenId,
                ),
              ) ??
              false),
    );
    return id;
  }

  void _apply(TargetTestEvent event, {bool isOwn = false}) {
    if (_isDisposed) return;
    // The roll came before its test, which brings it again.
    if (event is TestRolled && !_tests.containsKey(event.requestId)) return;
    // One that comes again asks for the answer again.
    if (!_seenIds.add(event.id) && event is! AttackRolled) return;

    switch (event) {
      case TestRequested(:final request):
        _tests[request.id] = _OpenTest(request, isOwn: isOwn);
      case TestRolled(:final requestId, :final side):
        final test = _tests[requestId];
        // A side rolls once, whoever rolls for it.
        if (test == null || test.rolls[side] != null) return;

        test.rolls[side] = event;
        test.wasTied = false;

        // Nothing settles a tie: both roll again.
        if (test.outcome is TestTie) {
          test.rolls.clear();
          test.wasTied = true;
        }
      case TestCancelled(:final requestId):
        if (_tests.remove(requestId) == null) return;
      case OpenTestsWanted():
        _sendToTable(_ownOpenEvents());
        return;
      case AttackRolled():
        _attacksRolled.add(event);
        return;
      case AttackAnswered(:final attackId, :final isHit):
        _awaitedAttacks.remove(attackId);
        _answers[attackId] = (isHit: isHit);
        _attacksAnswered.add(event);
      case DamageDealt():
        // The open sheet of the hero shows it too.
        _damage.add(event);
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _table = null;
    _resendTimer?.cancel();
    unawaited(_localEvents.cancel());
    unawaited(_tableEvents?.cancel());
    unawaited(_damage.close());
    unawaited(_attacksRolled.close());
    unawaited(_attacksAnswered.close());
    unawaited(_local.close());
    super.dispose();
  }
}

class _OpenTest {
  final TestRequest request;

  // Whether this device asked for it.
  final bool isOwn;
  final Map<TestSide, TestRolled> rolls = {};
  bool wasTied = false;

  _OpenTest(this.request, {required this.isOwn});

  TestOutcome get outcome => TargetTestService.outcomeOf(request, {
    for (final MapEntry(key: side, value: event) in rolls.entries)
      side: event.roll,
  });
}
