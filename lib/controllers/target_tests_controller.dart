//lib/controllers/target_tests_controller.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';
import 'package:da_roller/services/target_test_service.dart';

// Health for the dying that changed nothing, and the hero who gave it, null for
// an NPC.
typedef HealthRefusal = ({
  HealthGiven given,
  String? casterId,
  HealthRefusalReason reason,
});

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
  StreamSubscription<void>? _tableGaps;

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
  final _health = StreamController<HealthGiven>.broadcast(sync: true);
  final _knocks = StreamController<KnockedDown>.broadcast(sync: true);
  final _mana = StreamController<ManaChanged>.broadcast(sync: true);
  final _castsAsked = StreamController<CastAsked>.broadcast(sync: true);
  final _castsAnswered = StreamController<CastAnswered>.broadcast(sync: true);
  final _healthRefused = StreamController<HealthRefusal>.broadcast(sync: true);

  final _attacksRolled = StreamController<AttackRolled>.broadcast(sync: true);
  final _attacksAnswered = StreamController<AttackAnswered>.broadcast(
    sync: true,
  );

  // The attacks of this device that wait for an answer, by id, oldest first.
  // They stay when the table is left, and ask again at the next one.
  final Map<String, AttackRolled> _awaitedAttacks = {};

  // Every answer so far, by the id of the attack.
  final Map<String, ({bool? isHit})> _answers = {};

  // The attacks that came to nothing: an answer to one comes too late.
  final Set<String> _cancelledAttacks = {};
  final _rollsCancelled = StreamController<RollCancelled>.broadcast(sync: true);

  // The same for the casts of this device that somebody may stop, by CastAsked.id.
  final Map<String, CastAsked> _awaitedCasts = {};

  // Every answer to a cast so far, by CastAsked.id, and those given here.
  final Map<String, bool> _castAnswers = {};
  final Set<String> _ownCastAnswers = {};

  // The damage this device dealt, the Health it gave and the falls it caused to
  // those of the others, until their device tells that it took it, by its id,
  // oldest first. It stays as the attacks do.
  final Map<String, SheetEvent> _untaken = {};

  // Those that came from this device, and what was taken here, with the word of
  // it.
  final Set<String> _ownSheetEvents = {};
  final Map<String, TargetTestEvent> _taken = {};

  // What this device gave to the dying only, by its id: it may be refused.
  final Map<String, ({HealthGiven given, String? casterId})> _givenHealth = {};

  // What came of a turn this device is not in yet, by the ids of the events: its
  // map may be late, or its dice still roll. It waits for that turn.
  final Map<String, ({TargetTestEvent event, bool isOwn})> _early = {};

  // The tests asked for on this device, the rolls made on it and the tests given
  // up here. Those who may have missed the last two are told again.
  final Set<String> _ownTests = {};
  final Set<String> _ownRolls = {};
  final Set<String> _cancelledTests = {};

  // What became of the rolls of this device that could be made again, by
  // DiceRollResult.id: the new roll, or null for one that stands. The test may come
  // back after that, when this device was away from the table.
  final Map<String, RollRecord?> _settledRolls = {};

  // The attacks and casts that came to nothing here, for those who may have
  // missed it.
  final List<RollCancelled> _ownCancelledRolls = [];

  // The tests given up here while this device was away, for the next table.
  final List<TestCancelled> _cancelledAway = [];

  bool _isDisposed = false;

  // The turn that goes on in the fight on the battle map, see Encounter.turnId.
  String? _turnId;

  String? get turnId => _turnId;

  set turnId(String? value) {
    if (value == _turnId) return;

    _turnId = value;
    if (_early.isNotEmpty) unawaited(Future.microtask(_applyEarly));
  }

  // The turns of the fight that were taken back: what still comes from them counts
  // for nothing.
  Set<String> rewoundTurnIds = const {};

  // Whether a hero or an NPC is played on this device. Nobody else at the table
  // rolls for them.
  final bool Function(TestParty party)? isHere;

  TargetTestsController({this.isHere}) {
    _localEvents = _local.events.listen((event) => _apply(event, isOwn: true));
  }

  void connect(TargetTestExchange table) {
    unawaited(_tableEvents?.cancel());
    unawaited(_tableGaps?.cancel());
    _resendTimer?.cancel();
    _unsent.clear();
    _table = table;
    _isSending = false;
    _tableEvents = table.events.listen(_apply);
    _tableGaps = table.gaps.listen((_) => _catchUp());
    _catchUp();
  }

  // Asks for what this device may have missed, and tells again what still waits
  // for the others: their answers may have been lost too.
  void _catchUp() {
    final wanted = OpenTestsWanted(
      const Uuid().v4(),
      openIds: _tests.keys.toList(),
    );
    _seenIds.add(wanted.id);
    _sendToTable([
      wanted,
      ..._cancelledAway,
      // One may have asked while this device was away.
      ..._ownCancelledRolls,
      ..._ownOpenEvents(),
    ]);
    _cancelledAway.clear();
  }

  List<TargetTestEvent> _ownOpenEvents() => [
    ..._ownTestsForOthers(),
    ..._awaitedAttacks.values,
    ..._awaitedCasts.values,
    ..._untaken.values,
  ];

  // The open tests of this device that somebody else has to roll, for those at
  // the table who may not know of them yet. They count once in any case.
  List<TargetTestEvent> _ownTestsForOthers() => [
    for (final test in _tests.values)
      if (test.isOwn && _waitsForOthers(test.request)) ...[
        TestRequested(test.request, turnId: test.turnId),
        ...test.rolls.values,
      ],
  ];

  // Leaves the table. What this device asked for stays, as its attacks do, and
  // is asked for again at the next one, unless it is taken back. The tests of
  // the others are forgotten here: they wait for this device, and ask it again
  // when it is back. Done once the table knows the last of what was sent, or
  // takes too long to hear it.
  Future<void> disconnect() async {
    final table = _table;
    if (table == null) return;

    final last = [..._unsent];
    unawaited(_tableEvents?.cancel());
    unawaited(_tableGaps?.cancel());
    _tableEvents = null;
    _tableGaps = null;
    _resendTimer?.cancel();
    _cancelledAway.addAll(last.whereType<TestCancelled>());
    _unsent.clear();
    // The others have not heard that it was taken, and send it again.
    _early.clear();
    _table = null;
    for (final test in _tests.values.toList()) {
      if (test.isOwn) continue;

      _tests.remove(test.request.id);
      _seenIds
        ..remove(test.request.id)
        ..removeAll([
          for (final roll in test.rolls.values) ...[roll.id, ?roll.replacesId],
        ]);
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

  bool _waitsForOthers(TestRequest request) =>
      _awaitedSidesOf(request).any((side) => !_isSideHere(request, side));

  Iterable<TestSide> _awaitedSidesOf(TestRequest request) =>
      request.rollingSides.where(
        (side) => isAwaiting(request.id, side) || mayReroll(request.id, side),
      );

  bool _isSideHere(TestRequest request, TestSide side) =>
      isHere?.call(request.partyOf(side)) ?? false;

  void _send(TargetTestEvent event, {bool toTable = true}) {
    unawaited(_local.send(event));
    if (toTable) _sendToTable([event]);
  }

  void _sendToTable(List<TargetTestEvent> events) {
    if (_table == null) {
      _cancelledAway.addAll(events.whereType<TestCancelled>());
      return;
    }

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

  // Health given, for the device that holds the sheet of the target.
  Stream<HealthGiven> get healthGiven => _health.stream;

  // Those a spell knocks down, for the device that holds their sheet.
  Stream<KnockedDown> get knockedDown => _knocks.stream;

  // Mana changed, for the device that holds the sheet of the target.
  Stream<ManaChanged> get manaChanged => _mana.stream;

  // The casts that somebody may stop, for the device that holds their sheet. One
  // comes again when it is asked again.
  Stream<CastAsked> get castsAsked => _castsAsked.stream;

  // The answers to those of this device.
  Stream<CastAnswered> get castsAnswered => _castsAnswered.stream;

  // The Health this device gave that changed nothing, see HealthTaken.isRefused.
  Stream<HealthRefusal> get healthRefused => _healthRefused.stream;

  // The attacks that need an answer. One comes again when it is asked again.
  Stream<AttackRolled> get attacksRolled => _attacksRolled.stream;

  Stream<AttackAnswered> get attacksAnswered => _attacksAnswered.stream;

  // The attacks and casts that came to nothing, those of this device too.
  Stream<RollCancelled> get rollsCancelled => _rollsCancelled.stream;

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

  // Whether [side] has lost the test but may still make its roll again.
  bool mayReroll(String requestId, TestSide side) =>
      outcomeOf(requestId) == TestRerollable(side);

  // Whom the test still waits for, to roll or to roll again.
  List<TestParty> awaitedPartiesOf(TestRequest request) => [
    for (final side in _awaitedSidesOf(request)) request.partyOf(side),
  ];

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

    _ownTests.add(request.id);
    _send(TestRequested(request, turnId: turnId));
    return request.id;
  }

  void submitRoll(String requestId, TestSide side, TestRoll roll) {
    final id = const Uuid().v4();
    _ownRolls.add(id);
    _send(TestRolled(id: id, requestId: requestId, side: side, roll: roll));
  }

  // The roll [resultId] of this device, see TestRoll.canReroll, was made again as
  // [reroll], or stands as it is. Does nothing for any other roll.
  void settleRoll(String resultId, {RollRecord? reroll}) {
    _settledRolls[resultId] = reroll;
    for (final test in _tests.values.toList()) {
      for (final rolled in test.rolls.values.toList()) {
        _settle(rolled);
      }
    }
  }

  void _settle(TestRolled rolled) {
    final resultId = rolled.roll.record.id;
    if (!rolled.roll.canReroll || !_settledRolls.containsKey(resultId)) return;

    final id = 'settled ${rolled.id}';
    _ownRolls.add(id);
    _send(
      TestRolled(
        id: id,
        requestId: rolled.requestId,
        side: rolled.side,
        roll: rolled.roll.settled(reroll: _settledRolls[resultId]),
        replacesId: rolled.id,
      ),
    );
  }

  void cancel(String requestId) {
    if (_tests.containsKey(requestId)) {
      _cancelledTests.add(requestId);
      _send(TestCancelled(requestId));
    }
  }

  // Gives up the tests [actorId] started, as when a new turn of theirs
  // starts.
  void cancelAllBy(String actorId) {
    for (final test in _tests.values.toList()) {
      if (test.request.initiator.actorId == actorId) {
        cancel(test.request.id);
      }
    }
  }

  // The turn [turnId] was taken back: the tests asked for in it are over, and
  // nobody has to take its damage any more. Every device closes them by itself,
  // and the one that asked for a test tells the others: that of dice that still
  // rolled came to them after they had gone back. The attacks, and with [leavesOwn]
  // the tests of this device, are left to [askedOutside]: the sheets still have
  // them.
  void rewindTurn(String turnId, {bool leavesOwn = false}) {
    _untaken.removeWhere((_, event) => event.turnId == turnId);
    _givenHealth.removeWhere((_, one) => one.given.turnId == turnId);

    if (!leavesOwn) {
      _awaitedCasts.removeWhere((_, ask) => ask.turnId == turnId);
    }

    final ids = [
      for (final MapEntry(key: id, value: test) in _tests.entries)
        if (test.turnId == turnId && !(leavesOwn && test.isOwn)) id,
    ];
    if (ids.isEmpty) return;

    for (final id in ids) {
      if (_tests[id]!.isOwn) cancel(id);
      _tests.remove(id);
    }
    notifyListeners();
  }

  // What this device asked for in a turn that is none of [turnIds], or before the
  // fight. What still has no answer comes to nothing; [settledIds] are the tests
  // of spells that have been rolled.
  ({List<String> testIds, List<String> settledIds, List<String> attackIds})
  askedOutside(Set<String> turnIds) {
    bool isOver(String? turnId) => !turnIds.contains(turnId);

    final tests = _tests.values.where(
      (test) => test.isOwn && isOver(test.turnId),
    );
    return (
      testIds: [
        for (final test in tests)
          if (test.outcome is! TestWon) test.request.id,
      ],
      settledIds: [
        for (final test in tests)
          if (test.outcome is TestWon && test.request.source is SpellTestSource)
            test.request.id,
      ],
      attackIds: [
        for (final attack in _awaitedAttacks.values)
          if (isOver(attack.turnId)) attack.attackId,
      ],
    );
  }

  // Asks the device with the sheet of the target whether the attack hit.
  void askAttack(AttackRolled attack) {
    final asked = attack.inTurn(turnId);
    _awaitedAttacks[attack.attackId] = asked;
    _send(asked);
  }

  void answerAttack(String attackId, bool? isHit) =>
      _send(AttackAnswered(attackId, isHit: isHit));

  // Asks whether somebody stops a cast of this device.
  void askCast(CastAsked ask) {
    _awaitedCasts[ask.id] = ask;
    _send(ask);
  }

  // The one asked by [askId] has told. Nobody but the caster needs it, and the first
  // answer stands.
  void answerCast(String askId, {required bool isStopped}) {
    _ownCastAnswers.add(askId);
    _send(CastAnswered(askId, isStopped: isStopped));
  }

  // Null while nobody has told.
  bool? castAnswerTo(String askId) => _castAnswers[askId];

  // Nobody waits any more for what was asked about the cast [castId].
  void forgetCastAsks(String castId) =>
      _awaitedCasts.removeWhere((_, ask) => ask.castId == castId);

  // The attack or the cast [rollId] came to nothing while it waited.
  void cancelRoll(String rollId, {String? attackId}) {
    if (attackId != null) _forgetAttack(attackId);
    forgetCastAsks(rollId);
    final cancelled = RollCancelled(rollId, attackId: attackId);
    _ownCancelledRolls.add(cancelled);
    _send(cancelled);
  }

  void _forgetAttack(String attackId) {
    _awaitedAttacks.remove(attackId);
    _cancelledAttacks.add(attackId);
  }

  // The damage [damageId] was taken off a sheet of this device.
  void confirmDamage(String damageId) =>
      _confirm(DamageTaken(damageId), damageId);

  // The Health [givenId] was given to a sheet of this device, or refused.
  void confirmHealth(String givenId, {HealthRefusalReason? refusal}) =>
      _confirm(
        HealthTaken(givenId, refusal: refusal),
        givenId,
        refusal: refusal,
      );

  // The one hit by the fall [knockId] lies on a sheet of this device.
  void confirmKnock(String knockId) => _confirm(KnockTaken(knockId), knockId);

  // The Mana of a sheet of this device was changed by [changeId].
  void confirmMana(String changeId) => _confirm(ManaTaken(changeId), changeId);

  void _confirm(
    TargetTestEvent taken,
    String id, {
    HealthRefusalReason? refusal,
  }) {
    if (_taken.containsKey(id)) return;

    _taken[id] = taken;
    if (_ownSheetEvents.contains(id)) {
      _onTaken(id, refusal: refusal);
    } else {
      _send(taken);
    }
  }

  void _onTaken(String id, {HealthRefusalReason? refusal}) {
    _untaken.remove(id);
    final given = _givenHealth.remove(id);
    if (refusal == null || given == null) return;

    _healthRefused.add((
      given: given.given,
      casterId: given.casterId,
      reason: refusal,
    ));
  }

  bool _isRewound(TargetTestEvent event) =>
      rewoundTurnIds.contains(event.turnId);

  // Sends [damage] to the device of [target], which may be this one, and
  // returns its id, so a reroll can replace it. Damage with the same [damageId]
  // is dealt once. While that device is away the damage waits for it. [turnId] is the
  // turn it belongs to, the one that goes on when null.
  String dealDamage({
    required RollTarget target,
    required int damage,
    bool isPenetrating = false,
    int penetrating = 0,
    RollTarget? drainedBy,
    String? spellId,
    bool isOrdinaryWeapon = false,
    String? replacesId,
    String? damageId,
    String? turnId,
  }) {
    final id = damageId ?? const Uuid().v4();

    _sendSheetEvent(
      DamageDealt(
        id: id,
        target: target,
        damage: damage,
        isPenetrating: isPenetrating,
        penetrating: penetrating,
        drainedBy: drainedBy,
        spellId: spellId,
        isOrdinaryWeapon: isOrdinaryWeapon,
        replacesId: replacesId,
        turnId: turnId ?? this.turnId,
      ),
    );
    return id;
  }

  // The same for Health. [casterId] is the hero of this device who gives it, null
  // for an NPC.
  void giveHealth(HealthGiven given, {String? casterId}) {
    _givenHealth[given.id] = (given: given, casterId: casterId);
    _sendSheetEvent(given);
  }

  // The same for Mana.
  void changeMana(ManaChanged change) => _sendSheetEvent(change);

  // The same for a fall.
  void knockDown(KnockedDown knock) => _sendSheetEvent(knock);

  // Gives the one who drained [damage] all that got through the armour of its
  // target, which this device has just worked out. It belongs to the turn of the
  // damage. Nothing goes out when there is nothing to give or to take back.
  void giveDrained(DamageDealt damage, int dealt) {
    final mage = damage.drainedBy;
    final replacesId = damage.replacesId;
    if (mage == null || (dealt == 0 && replacesId == null)) return;

    // The mage sees on their own sheet why it changed nothing.
    _sendSheetEvent(
      HealthGiven(
        id: drainedIdOf(damage.id),
        target: mage,
        amount: dealt,
        replacesId: replacesId == null ? null : drainedIdOf(replacesId),
        turnId: damage.turnId,
      ),
    );
  }

  // The id of the Health drained with the damage [damageId], the same wherever it
  // is worked out.
  static String drainedIdOf(String damageId) => 'drained $damageId';

  void _sendSheetEvent(SheetEvent event) {
    // Nobody else has the sheet of a hero of this device.
    final isForOthers =
        event.target.characterId == null || !_isTargetHere(event.target);

    _ownSheetEvents.add(event.id);
    // It is enough by itself, for one who has missed the first one too.
    _untaken.remove(event.replacesId);
    if (isForOthers) _untaken[event.id] = event;
    _send(event, toTable: isForOthers);
  }

  bool _isTargetHere(RollTarget target) =>
      isHere?.call(
        TestParty(
          characterId: target.characterId,
          name: target.name,
          tokenId: target.tokenId,
        ),
      ) ??
      false;

  void _applyEarly() {
    final early = _early.values.toList();
    _early.clear();
    for (final (:event, :isOwn) in early) {
      _apply(event, isOwn: isOwn);
    }
  }

  void _apply(TargetTestEvent event, {bool isOwn = false}) {
    if (_isDisposed) return;
    if (_isRewound(event)) {
      // Or the one who dealt it would send it again.
      if (event case SheetEvent(:final id, :final target)
          when !_ownSheetEvents.contains(id) && _isTargetHere(target)) {
        _sendToTable([
          switch (event) {
            DamageDealt() => DamageTaken(id),
            HealthGiven() => HealthTaken(id),
            KnockedDown() => KnockTaken(id),
            ManaChanged() => ManaTaken(id),
          },
        ]);
      }
      return;
    }
    if (event.turnId case final eventTurnId?
        when event is! TestRequested &&
            Encounter.isLaterTurn(eventTurnId, than: turnId)) {
      _early[event.id] = (event: event, isOwn: isOwn);
      return;
    }
    // The roll came before its test, which brings it again.
    if (event is TestRolled && !_tests.containsKey(event.requestId)) return;
    if (!_seenIds.add(event.id)) {
      _answerAgain(event);
      return;
    }

    switch (event) {
      case TestRequested(:final request):
        _tests[request.id] = _OpenTest(
          request,
          isOwn: isOwn,
          turnId: event.turnId,
        );
      case TestRolled(:final requestId, :final side, :final replacesId):
        final test = _tests[requestId];
        if (test == null) return;
        // A side rolls once, whoever rolls for it, and again only as long as nothing
        // has come of the test.
        final before = test.rolls[side];
        if (before != null &&
            (before.id != replacesId || test.outcome is TestWon)) {
          return;
        }
        // That roll was given up in between, for a tie.
        if (before == null && _seenIds.contains(replacesId)) return;

        test.rolls[side] = event;
        test.wasTied = false;

        // Nothing settles a tie: both roll again.
        if (test.outcome is TestTie) {
          test.rolls.clear();
          test.wasTied = true;
        }
        _settle(event);
      case TestCancelled(:final requestId):
        if (_tests.remove(requestId) == null) return;
      case OpenTestsWanted(:final openIds):
        final othersIds = [
          for (final test in _tests.values)
            if (!test.isOwn) test.request.id,
        ];
        _sendToTable([
          ..._cancelledOf(openIds),
          ..._ownCancelledRolls,
          ..._ownOpenEvents(),
          // The one who has come may have given them up meanwhile.
          if (othersIds.isNotEmpty)
            OpenTestsKnown(const Uuid().v4(), openIds: othersIds),
        ]);
        return;
      case OpenTestsKnown(:final openIds):
        _sendToTable(_cancelledOf(openIds));
        return;
      case AttackRolled():
        _hearAttack(event);
        return;
      case RollCancelled(:final attackId):
        if (attackId != null) _forgetAttack(attackId);
        _rollsCancelled.add(event);
      case DamageTaken(:final damageId):
        _onTaken(damageId);
        return;
      case HealthTaken(:final givenId, :final refusal):
        _onTaken(givenId, refusal: refusal);
        return;
      case ManaTaken(:final changeId):
        _onTaken(changeId);
        return;
      case CastAsked():
        _castsAsked.add(event);
        return;
      case CastAnswered(:final askId, :final isStopped):
        _castAnswers[askId] = isStopped;
        if (_awaitedCasts.remove(askId) == null) return;
        _castsAnswered.add(event);
      case ManaChanged():
        _mana.add(event);
      case AttackAnswered(:final attackId, :final isHit):
        if (_cancelledAttacks.contains(attackId)) return;
        _awaitedAttacks.remove(attackId);
        _answers[attackId] = (isHit: isHit);
        _attacksAnswered.add(event);
      case DamageDealt():
        // The open sheet of the hero shows it too.
        _damage.add(event);
      case HealthGiven():
        _health.add(event);
      case KnockedDown():
        _knocks.add(event);
      case KnockTaken(:final knockId):
        _onTaken(knockId);
        return;
    }

    notifyListeners();
  }

  List<TestCancelled> _cancelledOf(List<String> testIds) => [
    for (final id in testIds)
      if (_cancelledTests.contains(id)) TestCancelled(id),
  ];

  void _hearAttack(AttackRolled attack) {
    if (_cancelledAttacks.contains(attack.attackId)) return;

    _attacksRolled.add(attack);
  }

  // What comes again was sent by one who has no answer: the first one may have
  // been lost.
  void _answerAgain(TargetTestEvent event) {
    switch (event) {
      case AttackRolled():
        _hearAttack(event);
      case CastAsked(:final id):
        if (_castAnswers[id] case final isStopped?) {
          if (_ownCastAnswers.contains(id)) {
            _sendToTable([CastAnswered(id, isStopped: isStopped)]);
          }
        } else {
          _castsAsked.add(event);
        }
      // The table brings back what this device asked for.
      case TestRequested(:final request) when _ownTests.contains(request.id):
        return;
      case TestRequested(:final request)
          when _cancelledTests.contains(request.id):
        _sendToTable([TestCancelled(request.id)]);
      case TestRequested(:final request):
        final rolls = _tests[request.id]?.rolls.values ?? const <TestRolled>[];
        _sendToTable([
          for (final roll in rolls)
            if (_ownRolls.contains(roll.id)) roll,
        ]);
      case SheetEvent(:final id) when !_ownSheetEvents.contains(id):
        if (_taken[id] case final taken?) {
          _sendToTable([taken]);
        } else {
          switch (event) {
            case DamageDealt():
              _damage.add(event);
            case HealthGiven():
              _health.add(event);
            case KnockedDown():
              _knocks.add(event);
            case ManaChanged():
              _mana.add(event);
          }
        }
      default:
        return;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _table = null;
    _resendTimer?.cancel();
    unawaited(_localEvents.cancel());
    unawaited(_tableEvents?.cancel());
    unawaited(_tableGaps?.cancel());
    unawaited(_rollsCancelled.close());
    unawaited(_damage.close());
    unawaited(_health.close());
    unawaited(_knocks.close());
    unawaited(_mana.close());
    unawaited(_castsAsked.close());
    unawaited(_castsAnswered.close());
    unawaited(_healthRefused.close());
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

  // The turn it was asked for in.
  final String? turnId;
  final Map<TestSide, TestRolled> rolls = {};
  bool wasTied = false;

  _OpenTest(this.request, {required this.isOwn, required this.turnId});

  TestOutcome get outcome => TargetTestService.outcomeOf(request, {
    for (final MapEntry(key: side, value: event) in rolls.entries)
      side: event.roll,
  });
}
