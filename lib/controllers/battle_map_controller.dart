//lib/controllers/battle_map_controller.dart

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_timeline.dart';
import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/repositories/battle_map_exchange.dart';

// Hears whether an action stood when it had come to the table, and the map
// just before it. Null when the action went to the table without this device
// hearing of it.
typedef BattleMapSettled = void Function(bool stands, BattleMap? before);

// The battle map every screen of the app shares, kept while the app runs.
//
// The devices at the table have the same map because each one applies the
// same events in the order the exchange brings them, its own ones included.
// The actions of this device show at once: until they come back they are
// applied on top of that map, and one that another device got ahead of, as on
// the way to the same hexagon, is taken back when it does.
//
// A device that comes to the table, or may have missed something, asks for
// the whole map. The first of the other devices by id answers, or the next one
// when it is silent. The ones that ask themselves answer too, but are not sure:
// when nobody is, all of them take the same one of their maps, see
// [_chooseBest].
//
// Every device tells with its actions what map it had, so the others notice
// when two have come apart. The one with the worse map asks for the other, see
// [_compareMaps]. A map chosen while some device was silent is only a guess, and
// gives way to the map of the table when that device is heard again, unless the
// game has gone on with it for long, see [maxGuessRevision].
class BattleMapController extends ChangeNotifier {
  static const int maxUndoSteps = BattleMapTimeline.maxSteps;

  // How long the next device waits for the one before it to answer a request.
  static const Duration answerDelay = Duration(seconds: 1);

  // How long to wait for an answer after the last device had its time, and
  // how many times to ask before going on with the map this device has.
  static const Duration answerTimeout = Duration(seconds: 4);
  static const int maxRequests = 3;

  // How many times longer to wait at most, see [_patience].
  static const int _maxPatience = 16;

  // How many changes a guess has to see to be as good as a battle the table had
  // before: by then it is the one the table plays.
  static const int maxGuessRevision = 20;

  static const int _maxReceived = 500;
  static const int _maxFailed = 20;
  static const int _maxRecent = 200;

  // How many of the last events an answer tells about.
  static const int _maxOutcomes = 30;
  static const _uuid = Uuid();

  BattleMapExchange _exchange;
  StreamSubscription<BattleMapEvent>? _events;
  StreamSubscription<void>? _gaps;

  // The map after every event that has come, the same on every device.
  BattleMapTimeline _confirmed = BattleMapTimeline();

  // How many changes it has seen, the refused ones too.
  int _revision = 0;

  // The same with [_pending] on top, for the screens.
  BattleMapTimeline _shown = BattleMapTimeline();

  // What the listeners were told of the turn last.
  ({EncounterAction? awaited, String? confirmedId, bool canRewind}) _shownTurn =
      (awaited: null, confirmedId: null, canRewind: false);

  int _joins = 0;

  // What this device did that has not come back yet, oldest first.
  final List<_Sent> _pending = [];

  // What did not come to the others, as far as this device knows. It may have
  // come all the same: only the answer of the network was lost, or the device
  // that was asked had missed it.
  final List<_Sent> _failed = [];

  // Sent one after another, so they come in the order they were made.
  final List<BattleMapEvent> _outbox = [];
  bool _isSending = false;

  // The last events that have come, oldest first, and whether they stood. Null
  // for one that stood on another map than the one this device went on with.
  final Map<String, bool?> _received = {};

  // The last events since this device has its map, with the map after each.
  final List<_Recent> _recent = [];

  // The map before the first event came, under an id of its own.
  BattleMapSeen? _start;

  // While this device waits for the whole map.
  _OpenRequest? _request;

  // The question of a device that sees nobody else at the table, and goes on with
  // its own map: the list of the players may lack somebody.
  ({String id, _AskReason reason})? _probe;

  // The requests that were given up, and how many times longer to wait for the
  // next ones. It grows when an answer comes after all: on a slow network every
  // answer would be too late, and the maps would never come together.
  final Set<String> _givenUpIds = {};
  int _patience = 1;

  // The devices that were silent when the map here was chosen. This one is
  // never among them.
  final Set<String> _silentIds = {};

  // This device was, and has the same map now, but the others do not know yet.
  bool _isFound = false;

  // The last map this device has offered.
  String? _offerId;

  // Answers of this device that wait for the devices before it, by request.
  final Map<String, ({Timer timer, BattleMapAnswered answer})> _answers = {};

  int _lastStep = 0;
  bool _isDisposed = false;

  BattleMapController({BattleMapExchange? exchange})
    : _exchange = exchange ?? LocalBattleMapExchange() {
    _listen();
  }

  BattleMap get map => _shown.map;

  bool get canUndo => _shown.canUndo;

  // The step the last action was, to ask [isUndone] about it later.
  int get lastStep => _lastStep;

  // Also true for a step that another device got ahead of.
  bool isUndone(int step) => _shown.isUndone(step);

  // Shares the map through another exchange, as when this device comes to a
  // table or leaves it, and closes the one before. The map of the table takes
  // the place of the one here, unless it is empty: then the table gets this
  // one, as the game master may set the map up before.
  void connect(BattleMapExchange exchange) {
    final previous = _exchange;
    _stopListening();

    // Nobody can object to what has not come back.
    _closeRequest();
    _settlePending();
    _received.clear();
    _recent.clear();
    _start = null;
    _failed.clear();
    _givenUpIds.clear();
    _probe = null;
    _patience = 1;
    _outbox.clear();
    _isSending = false;
    _silentIds.clear();
    _isFound = false;
    // What was done to it alone gives an empty map no weight at the table.
    if (_confirmed.map.tokens.isEmpty) _revision = 0;
    // A turn of the table may have the number of one this device went through
    // alone, and has started in another way.
    if (exchange.isShared) {
      _joins++;
      _confirmed.forgetTurnStart();
      _shown.forgetTurnStart();
    }

    _exchange = exchange;
    _listen();
    unawaited(previous.close());
  }

  // Returns false and leaves the map as it is when the action is refused.
  // [onSettled] hears once, at once on a device with no table. It hears again
  // only when an action that seemed not to come to the others stands after all.
  // It belongs to the turn that goes on, unless [turnId] gives another one.
  bool perform(
    BattleMapAction action, {
    required BattleMapActor by,
    String? Function()? turnId,
    BattleMapSettled? onSettled,
  }) {
    final placed = action is AddBattleMapToken ? map.placed(action) : action;
    if (placed == null) return false;
    // It would come to the table after the end or the rewind of the turn, and
    // count in the new one.
    if (awaited != null &&
        (action is MoveBattleMapToken ||
            action is StepTurnBack ||
            action is ResistSpellEffect && action.turn != null ||
            action is UseSpellEffectRoll ||
            _changesSheets(action))) {
      return false;
    }

    return _do(
      BattleMapActionSent(
        id: _uuid.v4(),
        action: placed,
        by: by,
        turnId: turnId == null ? this.turnId : turnId(),
        seen: _seen,
      ),
      onSettled,
    );
  }

  // Takes back the last action, whoever made it. Only the game master may.
  bool undo({required BattleMapActor by}) {
    final last = _shown.lastStep;
    if (!by.isGameMaster || last == null || awaited != null) return false;

    return _do(
      BattleMapStateSent(
        id: _uuid.v4(),
        map: last.map,
        revision: _revision,
        undoneId: last.eventId,
      ),
    );
  }

  bool get canRewindTurn => _shown.turnStart != null;

  // Takes back all that was done in the turn that goes on. The one whose turn it
  // is and the game master may. [onSettled] hears whether it stands.
  bool rewindTurn({required BattleMapActor by, BattleMapSettled? onSettled}) {
    final start = _shown.turnStart;

    return start != null &&
        perform(
          RewindTurn(start.encounter!.turn, start: start),
          by: by,
          onSettled: onSettled,
        );
  }

  // The end or the rewind of the turn, or the end of the fight, that this device
  // waits for the table to take. Such an action shows only then, as the sheets
  // change with the map and could not be brought back if it did not stand.
  EncounterAction? get awaited =>
      _pending.map((sent) => _heldBack(sent.event)).nonNulls.firstOrNull;

  static bool _changesSheets(BattleMapAction action) =>
      action is EndTurn || action is RewindTurn || action is EndEncounter;

  static EncounterAction? _heldBack(BattleMapEvent event) => switch (event) {
    BattleMapActionSent(:final EncounterAction action)
        when _changesSheets(action) =>
      action,
    _ => null,
  };

  // The turn that goes on on [map].
  String? get turnId => _turnOf(_shown);

  // Grows each time this device comes to a table.
  int get joins => _joins;

  // The turn that goes on for the whole table, see Encounter.turnId. A turn that
  // passes with a token taken off the map shows here before the others have it.
  // Null while no fight goes on.
  String? get confirmedTurnId => _turnOf(_confirmed);

  static String? _turnOf(BattleMapTimeline timeline) =>
      BattleMapTimeline.turnOf(timeline.map);

  bool _do(BattleMapEvent event, [BattleMapSettled? onSettled]) {
    final next = _shown.copy();
    if (!next.apply(event, _lastStep + 1)) return false;

    _pending.add(_Sent(event, ++_lastStep, onSettled));
    if (_heldBack(event) != null) {
      _refresh();
    } else {
      _show(next);
    }
    _send(event);
    return true;
  }

  void _send(BattleMapEvent event) {
    _outbox.add(event);
    if (!_isSending) unawaited(_sendAll(_exchange));
  }

  // Ends when another exchange takes the place of [exchange].
  Future<void> _sendAll(BattleMapExchange exchange) async {
    _isSending = true;
    while (exchange == _exchange && _outbox.isNotEmpty) {
      final event = _outbox.removeAt(0);
      try {
        final sending = exchange.send(event);
        if (sending is Future<void>) await sending;
      } catch (error) {
        debugPrint('Battle map event was not sent: $error');
        if (exchange == _exchange) _onSendFailed(event);
      }
    }
    if (exchange == _exchange) _isSending = false;
  }

  // It seems that nobody else has seen the action, so it is taken back here too.
  void _onSendFailed(BattleMapEvent event) {
    if (_isDisposed) return;

    if (_received[event.id] != true) _dropUndoOf(event.id);
    final sent = _takeSent(_pending, event.id);
    if (sent != null) {
      _addFailed(sent);
      _confirmed.setUndone(sent.step, true);
    }
    _refresh();
    sent?.settle(false, null);
  }

  // The others know no such action, and would take the map of its undo, without
  // what they did meanwhile.
  void _dropUndoOf(String eventId) {
    bool isUndo(BattleMapEvent event) =>
        event is BattleMapStateSent && event.undoneId == eventId;

    _outbox.removeWhere(isUndo);
    _pending.removeWhere((sent) => isUndo(sent.event));
  }

  void _addFailed(_Sent sent) {
    _failed.add(sent);
    if (_failed.length > _maxFailed) _failed.removeAt(0);
  }

  static _Sent? _takeSent(List<_Sent> from, String eventId) {
    final index = from.indexWhere((sent) => sent.event.id == eventId);

    return index < 0 ? null : from.removeAt(index);
  }

  // -- Events ---------------------------------------------------------------

  void _listen() {
    _events = _exchange.events.listen(_receive);
    _gaps = _exchange.gaps.listen((_) => _onGap());
    _ask(_AskReason.join);
  }

  void _stopListening() {
    unawaited(_events?.cancel());
    unawaited(_gaps?.cancel());
    _request?.timer?.cancel();
    _dropAnswers();
  }

  void _receive(BattleMapEvent event) {
    if (_isDisposed) return;
    if (event is BattleMapAnswered) return _onAnswer(event);
    // Brought twice.
    if (_received.containsKey(event.id)) return;

    final sent = _takeSent(_pending, event.id) ?? _takeSent(_failed, event.id);
    final isOwn =
        sent != null ||
        (event is BattleMapRequested && event.deviceId == _exchange.deviceId);
    final seen = isOwn ? null : _seenBy(event);

    final step = sent?.step ?? ++_lastStep;
    final before = _confirmed.map;
    final stands = _apply(event, step);
    final settled = sent == null
        ? null
        : (sent: sent, stands: stands, before: before);

    // While the map is asked for, it is not known yet.
    final request = _request;
    if (request != null && event.id == request.id) {
      request
        ..own = (map: _confirmed.map, revision: _revision)
        ..step = step;
      request.log = [];
    } else if (request?.log case final log?) {
      log.add((event: event, step: step, settled: settled));
    } else if (settled != null) {
      request?.early.add(settled);
    }

    if (seen != null) _compare(seen);
    if (event is BattleMapStateSent &&
        event.undoneId == null &&
        !stands &&
        request == null) {
      // The others may have taken it.
      _tellSeen();
    }
    _tellIfFound();
    if (event is BattleMapRequested && !isOwn) {
      // Of two who see nobody the first one has the map of the table.
      final probe = _probe;
      if (probe?.reason == _AskReason.join && _received[probe!.id] != null) {
        _probe = null;
      }
      _answer(event);
    }

    _refresh();
    if (request == null && settled != null) _settle(settled);
  }

  void _settle(_Settled settled) =>
      settled.sent.settle(settled.stands, settled.before);

  // Applies [event] to the map every device has.
  bool _apply(BattleMapEvent event, int step) {
    final bool stands;
    if (event is BattleMapStateSent && event.undoneId == null) {
      stands = _takeOffered(event);
    } else if (event is BattleMapStateSent && _isNothingToUndo(event)) {
      stands = false;
      _revision++;
    } else {
      stands = _confirmed.apply(event, step);
      if (!stands) _confirmed.setUndone(step, true);
      if (event is BattleMapActionSent || event is BattleMapStateSent) {
        _revision++;
      }
    }
    _note(event, step, stands);
    return stands;
  }

  // The undone action was refused, or was made at a table this device has just
  // come to, and is not on the map it brings.
  bool _isNothingToUndo(BattleMapStateSent event) {
    final undoneId = event.undoneId!;
    if (_confirmed.canUndoEvent(undoneId)) return false;

    return _received[undoneId] == false || _request?.reason == _AskReason.join;
  }

  void _note(BattleMapEvent event, int step, bool stands) {
    _markReceived(event.id, stands);
    _recent.add((
      event: event,
      step: step,
      seen: (
        eventId: event.id,
        revision: _revision,
        checksum: _confirmed.map.checksum,
        isGuess: _isGuess,
      ),
    ));
    if (_recent.length > _maxRecent) _recent.removeAt(0);
  }

  void _markReceived(String eventId, bool? stands) {
    _received[eventId] = stands;
    if (_received.length > _maxReceived) _received.remove(_received.keys.first);
  }

  // The map another device brought to an empty table, with what the others did
  // before it came. Returns false when the table was not empty, and this device
  // has its map: the other one had got no answer from here.
  bool _takeOffered(BattleMapStateSent event) {
    final last = _recent.lastIndexWhere(
      (recent) => recent.event.id == event.afterId,
    );
    final checksum =
        (event.emptyId == null ? null : _seenAfter(event.emptyId!)?.checksum) ??
        (last < 0 ? null : _recent[last].seen?.checksum);
    final wasEmpty = checksum == null
        ? _confirmed.map.tokens.isEmpty
        : checksum == _emptyChecksum;
    if (!_isGuess &&
        !wasEmpty &&
        event.id != _offerId &&
        event.map != _confirmed.map) {
      return false;
    }

    if (event.id != _offerId) _setSilent(event.silentIds);
    final next = _confirmed.startingFrom(event.map);
    var revision = event.revision;
    for (final (event: missed, :step, seen: _)
        in last < 0 ? const <_Recent>[] : _recent.skip(last + 1)) {
      if (!next.apply(missed, step)) next.setUndone(step, true);
      if (missed is BattleMapActionSent || missed is BattleMapStateSent) {
        revision++;
      }
    }

    // The steps to undo are still good on the device that brought it.
    if (next.map != _confirmed.map) _confirmed = next;
    _revision = max(_revision, revision);
    return true;
  }

  void _refresh() {
    final next = _confirmed.copy();
    for (final sent in _pending) {
      if (_heldBack(sent.event) == null) next.apply(sent.event, sent.step);
    }
    _show(next);
  }

  void _show(BattleMapTimeline next) {
    final turn = (
      awaited: awaited,
      confirmedId: confirmedTurnId,
      canRewind: next.turnStart != null,
    );
    final hasChanged =
        next.map != _shown.map ||
        next.canUndo != _shown.canUndo ||
        turn != _shownTurn;
    _shown = next;
    _shownTurn = turn;
    if (hasChanged) notifyListeners();
  }

  // -- Coming apart ---------------------------------------------------------

  // Null while the map here is not that of the table.
  BattleMapSeen? get _seen {
    if (_request != null) return null;
    if (_recent.lastOrNull case final last?) return _seenAfter(last.event.id);

    // The others know no such event, but one that came while this device was
    // silent hears whether the table was empty.
    final start = _start ??= (
      eventId: _uuid.v4(),
      revision: _revision,
      checksum: _confirmed.map.checksum,
      isGuess: _isGuess,
    );
    return _seenAfter(start.eventId);
  }

  static final int _emptyChecksum = const BattleMap().checksum;

  bool get _isGuess => _isGuessWithout(_silentIds);

  // One that has left the table has no better map to bring, until it is back.
  bool _isGuessWithout(Set<String> silentIds) =>
      silentIds.any(_exchange.deviceIds.contains);

  void _setSilent(Set<String> ids) {
    _silentIds
      ..clear()
      ..addAll(ids);
    _isFound = _silentIds.remove(_exchange.deviceId);
  }

  // The map after an event that has come, null when it is not known any more.
  BattleMapSeen? _seenAfter(String eventId) {
    final seen =
        _recent
            .where((recent) => recent.event.id == eventId)
            .firstOrNull
            ?.seen ??
        (_start?.eventId == eventId ? _start : null);

    return seen == null
        ? null
        : (
            eventId: eventId,
            revision: seen.revision,
            checksum: seen.checksum,
            isGuess: _isGuess,
          );
  }

  void _tellSeen() {
    if (_seen case final seen?) {
      _send(BattleMapCompared(id: _uuid.v4(), seen: seen));
    }
  }

  void _tellIfFound() {
    if (!_isFound || _seen == null) return;

    _isFound = false;
    _tellSeen();
  }

  // Which of two maps the table goes on with: more than 0 when it is [a]. All
  // the devices have to come to the same answer.
  static int _compareMaps(_MapRank a, _MapRank b) {
    final isEmptyA = a.checksum == _emptyChecksum;
    final isEmptyB = b.checksum == _emptyChecksum;
    if (a.isGuess != b.isGuess) {
      final guess = a.isGuess ? a : b;
      final (isGuessEmpty, isTableEmpty) = a.isGuess
          ? (isEmptyA, isEmptyB)
          : (isEmptyB, isEmptyA);
      // An empty table takes any map, and one with a battle gives it up only
      // for another battle that has gone on for long.
      final bool? isGuessBetter = isTableEmpty
          ? !isGuessEmpty
          : guess.revision < maxGuessRevision
          ? false
          : null;
      if (isGuessBetter != null) return isGuessBetter == a.isGuess ? 1 : -1;
    }

    if (a.revision != b.revision) return a.revision.compareTo(b.revision);
    if (isEmptyA != isEmptyB) return isEmptyA ? -1 : 1;
    // Any rule does for a tie.
    return b.checksum.compareTo(a.checksum);
  }

  static _MapRank _rankOf(BattleMapSeen seen) =>
      (revision: seen.revision, checksum: seen.checksum, isGuess: seen.isGuess);

  _MapRank _rankOfAnswer(BattleMapAnswered answer) => (
    revision: answer.revision,
    checksum: answer.map.checksum,
    isGuess: _isGuessWithout(answer.silentIds),
  );

  static BattleMapSeen? _seenBy(BattleMapEvent event) => switch (event) {
    BattleMapActionSent(:final seen) => seen,
    BattleMapCompared(:final seen) => seen,
    BattleMapRequested(:final seen) => seen,
    BattleMapAnswered() || BattleMapStateSent() => null,
  };

  void _compare(BattleMapSeen theirs) {
    if (_request != null) return;

    final own = _seenAfter(theirs.eventId);
    final isTableEmpty = !theirs.isGuess && theirs.checksum == _emptyChecksum;
    if (_isGuess && isTableEmpty && own?.checksum != _emptyChecksum) {
      // The table was only silent, and takes the map as from any device that
      // comes, whatever was done since. Another silent one may still have a
      // better map.
      if (_confirmed.map.tokens.isNotEmpty) {
        _offer(theirs.revision, emptyId: theirs.eventId);
      }
      return;
    }
    if (own == null) {
      // From before this device came.
      if (_isGuess && !theirs.isGuess) {
        _ask(_AskReason.apart, seen: theirs, isHeard: true);
      }
      return;
    }

    final isOwnTableEmpty = !own.isGuess && own.checksum == _emptyChecksum;
    if (own.checksum == theirs.checksum) {
      if (own.isGuess && !theirs.isGuess) {
        // It is the map of the table after all.
        _silentIds.clear();
        _revision += theirs.revision - own.revision;
      } else if (theirs.isGuess && !own.isGuess) {
        _send(BattleMapCompared(id: _uuid.v4(), seen: own));
      }
    } else if ((theirs.isGuess && isOwnTableEmpty) ||
        _compareMaps(_rankOf(own), _rankOf(theirs)) > 0) {
      _send(BattleMapCompared(id: _uuid.v4(), seen: own));
    } else {
      _ask(_AskReason.apart, seen: theirs, isHeard: true);
    }
  }

  // -- The whole map --------------------------------------------------------

  Iterable<String> get _others =>
      _exchange.deviceIds.where((id) => id != _exchange.deviceId);

  // Some events may never come. The answers of this device could miss them.
  void _onGap() {
    if (_isDisposed) return;

    final reason = _request?.reason;
    _dropAnswers();
    _ask(reason == _AskReason.join ? _AskReason.join : _AskReason.gap);
  }

  void _dropAnswers() {
    for (final (:timer, answer: _) in _answers.values) {
      timer.cancel();
    }
    _answers.clear();
  }

  // [isHeard] when somebody is at the table for sure, though not on the list.
  void _ask(
    _AskReason reason, {
    BattleMapSeen? seen,
    int attempt = 1,
    bool isHeard = false,
  }) {
    _probe = null;
    final others = _others.length;
    if (others == 0 && !isHeard) {
      if (reason == _AskReason.join) _forgetRevision();
      _closeRequest();
      _settlePending();
      if (_exchange.isShared) _askUnseen(reason);
      return;
    }

    // The new answer tells the outcome of what the one before would have.
    final unsettled = _request?.unsettled.toList() ?? [];
    _request?.timer?.cancel();
    final pendingIds = [
      for (final settled in unsettled) settled.sent.event.id,
      for (final sent in [..._pending, ..._failed]) sent.event.id,
    ];
    final event = BattleMapRequested(
      id: _uuid.v4(),
      deviceId: _exchange.deviceId,
      seen: seen,
      pendingIds: pendingIds,
    );
    final request = _OpenRequest(
      event: event,
      reason: reason,
      early: unsettled,
    );
    _request = request;
    request.giveUp = () {
      _givenUpIds.add(request.id);
      if (request.unsure.isNotEmpty && request.log != null) {
        return _chooseBest(request);
      }
      if (attempt < maxRequests) {
        return _ask(reason, seen: seen, attempt: attempt + 1, isHeard: isHeard);
      }
      if (reason == _AskReason.join) {
        _forgetRevision();
        _setSilent(_others.toSet());
      }
      _closeRequest();
      _settlePending();
    };
    _waitForAnswers(request);
    _send(event);
  }

  void _askUnseen(_AskReason reason) {
    final event = BattleMapRequested(
      id: _uuid.v4(),
      deviceId: _exchange.deviceId,
    );
    _probe = (id: event.id, reason: reason);
    _send(event);
  }

  void _waitForAnswers(_OpenRequest request) {
    request.timer?.cancel();
    request.timer = Timer(
      (answerDelay * _others.length + answerTimeout) * _patience,
      request.giveUp,
    );
  }

  // What was done to the map before this device came does not count at the
  // table, where another one may have a map all the same.
  void _forgetRevision() {
    _revision = 0;
    for (final (index, (:event, :step, :seen)) in _recent.indexed) {
      _recent[index] = (
        event: event,
        step: step,
        seen: seen == null
            ? null
            : (
                eventId: seen.eventId,
                revision: 0,
                checksum: seen.checksum,
                isGuess: seen.isGuess,
              ),
      );
    }
  }

  // Nobody can tell what became of the actions that have not come back, so
  // they stand.
  void _settlePending() {
    final pending = [..._pending];
    _pending.clear();

    final settled = <_Settled>[
      for (final sent in pending)
        (
          sent: sent,
          before: _confirmed.map,
          stands: _apply(sent.event, sent.step),
        ),
    ];
    _refresh();
    settled.forEach(_settle);
  }

  // Goes on with the map this device has.
  void _closeRequest() {
    final request = _request;
    if (request == null) return;

    request.timer?.cancel();
    _request = null;
    request.unsettled.toList().forEach(_settle);
  }

  // Sends the map as it is now, when the request has come: the device that
  // asked applies what comes after its request by itself.
  void _answer(BattleMapRequested request) {
    final trust = _trust;
    final known = _received.keys.toList();
    final answer = BattleMapAnswered(
      id: _uuid.v4(),
      requestId: request.id,
      deviceId: _exchange.deviceId,
      map: _confirmed.map,
      revision: _revision,
      trust: trust,
      silentIds: {..._silentIds},
      outcomes: {
        for (final id in [
          ...request.pendingIds,
          ...known.skip(max(0, known.length - _maxOutcomes)),
        ])
          id: ?_received[id],
      },
    );
    final before = _exchange.deviceIds
        .where((id) => id != request.deviceId)
        .where((id) => id.compareTo(_exchange.deviceId) < 0)
        .length;
    // Every device that is not sure answers, so they can choose together.
    if (trust != BattleMapTrust.sure || before == 0) return _send(answer);

    final timer = Timer(answerDelay * before, () {
      _answers.remove(request.id);
      _send(answer);
    });
    _answers[request.id] = (timer: timer, answer: answer);
  }

  BattleMapTrust get _trust => switch (_request?.reason) {
    null => BattleMapTrust.sure,
    _AskReason.join => BattleMapTrust.own,
    _AskReason.gap || _AskReason.apart => BattleMapTrust.mayBeOld,
  };

  void _onAnswer(BattleMapAnswered answer) {
    final isSure = answer.trust == BattleMapTrust.sure;
    final waiting = _answers[answer.requestId];
    if (isSure &&
        waiting != null &&
        _compareMaps(_rankOfAnswer(waiting.answer), _rankOfAnswer(answer)) <=
            0) {
      waiting.timer.cancel();
      _answers.remove(answer.requestId);
    }

    final request = _request;
    if (_probe case (:final id, :final reason)
        when id == answer.requestId && isSure && request == null) {
      return _ask(reason, isHeard: true);
    }
    if (_givenUpIds.remove(answer.requestId)) {
      _patience = min(_patience * 2, _maxPatience);
      // The answer to the last request is on its way as well.
      if (request != null) _waitForAnswers(request);
    }

    final own = request?.own;
    if (request == null || own == null || answer.requestId != request.id) {
      // Also one that comes late, when this device goes on with another map.
      if (isSure && answer.deviceId != _exchange.deviceId) {
        _compare((
          eventId: answer.requestId,
          revision: answer.revision,
          checksum: answer.map.checksum,
          isGuess: _isGuessWithout(answer.silentIds),
        ));
      }
      return;
    }

    if (!isSure) {
      request.unsure[answer.deviceId] = answer;
      // With nobody on the list, one who is sure may still answer.
      if (_others.isNotEmpty && _others.every(request.unsure.containsKey)) {
        _chooseBest(request);
      }
      return;
    }

    final byRank = _compareMaps((
      revision: own.revision,
      checksum: own.map.checksum,
      isGuess: _isGuess,
    ), _rankOfAnswer(answer));
    switch (request.reason) {
      case _AskReason.join
          when answer.map.tokens.isEmpty && own.map.tokens.isNotEmpty:
        _setSilent(answer.silentIds);
        _keep(request, [answer]);
        _offer(answer.revision + _revision - own.revision, emptyId: request.id);
      // The other device missed more than this one, and does not know yet.
      case _AskReason.gap when byRank > 0:
        _keep(request, [answer]);
        if (own.map != answer.map) _tellSeen();
      // The one with the better map has yet to answer. Of two as good as each
      // other this device has already lost to the other one.
      case _AskReason.apart
          when own.map == answer.map ||
              byRank > 0 && own.revision != answer.revision:
        break;
      default:
        _take(request, answer, answer.silentIds);
    }
  }

  // Nobody is sure, so all the devices that ask take the same one of their
  // maps: of those from the table the one that has seen the most changes. When
  // there is none, or it is empty, the one a device has set up before.
  void _chooseBest(_OpenRequest request) {
    final own = request.own!;
    final maps = [
      (
        deviceId: _exchange.deviceId,
        map: own.map,
        revision: own.revision,
        trust: _trust,
        silentIds: {..._silentIds},
      ),
      for (final answer in request.unsure.values)
        (
          deviceId: answer.deviceId,
          map: answer.map,
          revision: answer.revision,
          trust: answer.trust,
          silentIds: answer.silentIds,
        ),
    ];

    maps.sort((a, b) {
      final byRank = _compareMaps(
        (
          revision: b.revision,
          checksum: b.map.checksum,
          isGuess: _isGuessWithout(b.silentIds),
        ),
        (
          revision: a.revision,
          checksum: a.map.checksum,
          isGuess: _isGuessWithout(a.silentIds),
        ),
      );
      return byRank != 0 ? byRank : a.deviceId.compareTo(b.deviceId);
    });

    final ofTable = maps
        .where((map) => map.trust != BattleMapTrust.own)
        .firstOrNull;
    final setUp = maps
        .where((map) => map.trust == BattleMapTrust.own)
        .where((map) => map.map.tokens.isNotEmpty)
        .firstOrNull;
    final best = ofTable == null || ofTable.map.tokens.isEmpty
        ? setUp ?? ofTable ?? maps.first
        : ofTable;

    // When nobody has the map of the table, one that is silent may.
    final silentIds =
        ofTable?.silentIds ??
        {
          for (final id in _others)
            if (!request.unsure.containsKey(id)) id,
        };

    if (request.unsure[best.deviceId] case final answer?) {
      return _take(request, answer, silentIds);
    }

    _setSilent(silentIds);
    _keep(request, request.unsure.values);
    if (best == setUp) {
      // One that asked before this device came does not know of its map.
      _offer(
        (ofTable?.revision ?? 0) + _revision - own.revision,
        emptyId: request.id,
      );
    }
  }

  // Goes on with the map here. What had not come back before the request never
  // will, and is not on it. Neither is what [answers] tell of, but it may be
  // brought once more, and the others will not apply it again.
  void _keep(_OpenRequest request, Iterable<BattleMapAnswered> answers) {
    final lost = _takeLost(request, const {});
    for (final sent in lost) {
      _confirmed.setUndone(sent.step, true);
      _markReceived(sent.event.id, false);
      _addFailed(sent);
    }
    for (final answer in answers) {
      for (final id in answer.outcomes.keys) {
        if (!_received.containsKey(id)) _markReceived(id, null);
      }
    }
    _refresh();
    _closeRequest();
    for (final sent in lost) {
      sent.settle(false, null);
    }
  }

  // What will not come back any more: sent before the request, or known to be on
  // the map that is taken.
  List<_Sent> _takeLost(_OpenRequest request, Map<String, bool> outcomes) {
    bool isLost(_Sent sent) =>
        request.event.pendingIds.contains(sent.event.id) ||
        outcomes.containsKey(sent.event.id);

    final lost = _pending.where(isLost).toList();
    _pending.removeWhere(isLost);
    return lost;
  }

  // Brings the map here to a table with an empty one.
  void _offer(int tableRevision, {required String emptyId}) {
    // One more than the others have, so they ask for it if they miss it. What
    // was done before the table does not count.
    _revision = tableRevision + 1;
    final id = _offerId = _uuid.v4();
    _send(
      BattleMapStateSent(
        id: id,
        map: _confirmed.map,
        revision: _revision,
        afterId: _recent.lastOrNull?.event.id,
        emptyId: emptyId,
        silentIds: {..._silentIds},
      ),
    );
    // What comes before the map does is found by the last one.
    if (_recent.lastOrNull case final last?) {
      _recent
        ..clear()
        ..add((event: last.event, step: last.step, seen: null));
    }
  }

  // Takes the map of [answer], as it was when [request] came to the table, and
  // applies what has come since.
  void _take(
    _OpenRequest request,
    BattleMapAnswered answer,
    Set<String> silentIds,
  ) {
    request.timer?.cancel();
    _request = null;
    _setSilent(silentIds);

    // What the other device has never heard of is not on its map.
    final outcomes = answer.outcomes;
    final lost = _takeLost(request, outcomes);
    final settled = <_Settled>[
      for (final (:sent, stands: _, :before) in request.early)
        (sent: sent, stands: outcomes[sent.event.id] ?? false, before: before),
      for (final sent in lost)
        (sent: sent, stands: outcomes[sent.event.id] ?? false, before: null),
      for (final id in outcomes.keys)
        if (_takeSent(_failed, id) case final sent?)
          (sent: sent, stands: outcomes[id]!, before: null),
    ];

    final previous = _confirmed;
    _confirmed = previous.startingFrom(answer.map);
    _revision = answer.trust == BattleMapTrust.own ? 0 : answer.revision;
    _forgetOutcomesMissingIn(outcomes);
    _recent.clear();
    _note(request.event, request.step, true);
    // So this device can tell others, and does not apply them once more.
    outcomes.forEach(_markReceived);
    for (final (:sent, :stands, before: _) in settled) {
      _markReceived(sent.event.id, stands);
      _confirmed.setUndone(sent.step, !stands);
      if (!outcomes.containsKey(sent.event.id)) _addFailed(sent);
    }

    for (final (:event, :step, settled: first) in request.log!) {
      // It came to the other device before the request, and is on its map.
      if (outcomes[event.id] case final stood?) {
        _confirmed.setUndone(step, !stood);
        if (first != null) {
          settled.add((sent: first.sent, stands: stood, before: null));
        }
        continue;
      }

      final before = _confirmed.map;
      final stands = _apply(event, step);
      if (first != null) {
        settled.add((sent: first.sent, stands: stands, before: before));
      }
    }

    // Nothing was missed, so the steps to undo are still good.
    if (_confirmed.map == previous.map) {
      for (final (:sent, :stands, before: _) in settled) {
        previous.setUndone(sent.step, !stands);
      }
      _confirmed = previous;
    }

    _refresh();
    _tellIfFound();
    settled.forEach(_settle);
  }

  // Events come to all in the same order. So one that came here after the first
  // of [outcomes], and is not among them, never came to the device whose map is
  // taken.
  void _forgetOutcomesMissingIn(Map<String, bool> outcomes) {
    final ids = _recent
        .map((recent) => recent.event.id)
        .skipWhile((id) => !outcomes.containsKey(id));
    for (final id in ids) {
      if (!outcomes.containsKey(id)) _markReceived(id, null);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _outbox.clear();
    _stopListening();
    unawaited(_exchange.close());
    super.dispose();
  }
}

// An event of this device, the step it is and who waits for its outcome.
class _Sent {
  final BattleMapEvent event;
  final int step;
  final BattleMapSettled? _onSettled;

  bool? _told;

  _Sent(this.event, this.step, this._onSettled);

  void settle(bool stands, BattleMap? before) {
    if (stands == _told) return;

    _told = stands;
    _onSettled?.call(stands, before);
  }
}

typedef _Settled = ({_Sent sent, bool stands, BattleMap? before});

// What decides between two maps, see BattleMapController._compareMaps.
typedef _MapRank = ({int revision, int checksum, bool isGuess});

// [seen] is null for a map the table does not have yet.
typedef _Recent = ({BattleMapEvent event, int step, BattleMapSeen? seen});

// An event that came while the whole map was asked for, with the outcome of
// one of this device on the map it had.
typedef _LogEntry = ({BattleMapEvent event, int step, _Settled? settled});

enum _AskReason {
  // This device has just come to the table.
  join,

  // It may have missed something.
  gap,

  // Another device has a better map.
  apart,
}

class _OpenRequest {
  final BattleMapRequested event;
  final _AskReason reason;

  Timer? timer;

  // What to do when nobody answers in time.
  late final void Function() giveUp;

  // What this device had sent before the request and got back, but does not
  // know the outcome of.
  final List<_Settled> early;

  // The map here when the request came, and what has come after. Null until
  // then.
  ({BattleMap map, int revision})? own;
  int step = 0;
  List<_LogEntry>? log;

  // From the devices that ask themselves, by their id.
  final Map<String, BattleMapAnswered> unsure = {};

  _OpenRequest({
    required this.event,
    required this.reason,
    required this.early,
  });

  String get id => event.id;

  Iterable<_Settled> get unsettled => [
    ...early,
    for (final entry in log ?? const <_LogEntry>[]) ?entry.settled,
  ];
}
