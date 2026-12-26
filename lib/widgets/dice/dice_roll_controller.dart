// lib/widgets/dice/dice_roll_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dice/dice_set_skin.dart';
import 'package:da_roller/services/dice_roll_service.dart';
import 'package:da_roller/widgets/dice/panel/dice_group.dart';

// Rolls the dice for a DiceRoll and returns the raw dice results.
typedef DiceRoller = Future<List<int>> Function(DiceRoll roll);

// State of a dice panel and the steps of one roll: prepares the panel,
// runs the dice animation and turns the dice into a DiceRollResult.
//
// Screens decide what to roll and what to do with the result.
class DiceRollController extends ChangeNotifier {
  static const int _minimumDisplayedDice = 3;

  final DiceRollService _rollService;
  final Future<void> Function() _waitForPanel;
  final ValueChanged<DiceRollResult>? _onRolled;
  late final DiceRoller _roller;

  final diceGroupKey = GlobalKey<DiceGroupState>();

  List<int?> _results = List.filled(_minimumDisplayedDice, null);
  bool _isRolling = false;

  DiceRoll? _currentRoll;
  DiceRollResult? _currentResult;

  // The result of the last roll that could generate stunt points.
  DiceRollResult? _stuntResult;

  int _diceCount = _minimumDisplayedDice;
  int? _modifier;
  String _modifierLabel = '';
  int? _extraModifier;
  String _extraModifierLabel = '';
  int? _bonusModifier;
  String _bonusModifierLabel = '';
  int? _selectedSingleDieIndex;

  // Whether the player put away the outcome of the current roll.
  bool _isOutcomeDismissed = false;

  DiceSetSkin _skin = DiceSetSkin.classic;

  bool _isDisposed = false;

  // Whether [roll] may be made now, asked before every roll, those of the
  // panel itself included. A hero with a test to make against them may make
  // only that one. Null allows every roll.
  bool Function(DiceRoll roll)? allows;

  // roller and waitForPanel default to the mounted DiceGroup; tests replace
  // them to roll without widgets. onRolled gets every finished roll, the
  // rolls of the panel itself included.
  DiceRollController({
    DiceRollService? rollService,
    DiceRoller? roller,
    Future<void> Function()? waitForPanel,
    this._onRolled,
  }) : _rollService = rollService ?? DiceRollService(),
       _waitForPanel =
           waitForPanel ?? (() => WidgetsBinding.instance.endOfFrame) {
    _roller = roller ?? _rollWithDiceGroup;
  }

  List<int?> get results => List.unmodifiable(_results);
  bool get isRolling => _isRolling;
  DiceRoll? get currentRoll => _currentRoll;
  DiceRollResult? get currentResult => _currentResult;
  int get diceCount => _diceCount;
  int? get modifier => _modifier;
  String get modifierLabel => _modifierLabel;
  int? get extraModifier => _extraModifier;
  String get extraModifierLabel => _extraModifierLabel;
  int? get bonusModifier => _bonusModifier;
  String get bonusModifierLabel => _bonusModifierLabel;
  int? get selectedSingleDieIndex => _selectedSingleDieIndex;
  DiceSetSkin get skin => _skin;

  // Stunt points of the last roll that could generate them, kept through
  // later rolls that cannot, such as damage. Null when that roll had none,
  // or while a new one is rolling.
  int? get stuntPoints => _stuntResult?.stuntCount;

  // The roll the stunt points came from, null without them.
  DiceRoll? get stuntRoll => stuntPoints == null ? null : _stuntResult?.roll;

  // The id of the result the stunt points came from.
  String? get stuntRollId => _stuntResult?.id;

  // The target number of the current roll, or null without one.
  int? get targetNumber => _currentRoll?.targetNumber;

  // See DiceRoll.hidesTargetNumber.
  bool get hidesTargetNumber => _currentRoll?.hidesTargetNumber ?? false;

  // Whether the roll has an outcome to show: a target number, or a Defence that
  // another device knows, unless nobody does.
  bool get hasOutcome =>
      targetNumber != null ||
      (_currentRoll?.askedAttackId != null &&
          (_currentResult?.answer == null ||
              _currentResult?.isSuccess != null));

  bool get isOutcomeDismissed => _isOutcomeDismissed;

  // Rolls the dice and returns the result.
  // Returns null when a roll is already in progress, [allows] refuses it or
  // the controller was disposed during the roll. Rethrows errors after
  // resetting the panel.
  Future<DiceRollResult?> roll(DiceRoll roll) async {
    if (_isRolling) return null;
    if (allows?.call(roll) == false) return null;

    _currentRoll = roll;
    _currentResult = null;
    _isOutcomeDismissed = false;
    if (roll.canGenerateStunts) _stuntResult = null;
    _diceCount = roll.diceCount;
    _modifier = roll.modifierLabel == null ? null : roll.modifier;
    _modifierLabel = roll.modifierLabel ?? '';
    _extraModifier = roll.extraModifier;
    _extraModifierLabel = roll.extraModifierLabel ?? '';
    _bonusModifier = roll.bonusModifier;
    _bonusModifierLabel = roll.bonusModifierLabel ?? '';
    _selectedSingleDieIndex = roll.type == DiceRollType.simple1d6roll
        ? roll.targetDieIndex
        : null;
    _results = _emptyResults();
    _isRolling = true;
    _notify();

    try {
      // Wait until the panel is rebuilt with the new dice count.
      await _waitForPanel();
      if (_isDisposed) return null;

      final diceResults = await _roller(roll);
      if (_isDisposed) return null;

      final result = _rollService.createResult(
        roll: roll,
        diceResults: diceResults,
      );

      _currentResult = result;
      if (roll.canGenerateStunts) _stuntResult = result;
      _isRolling = false;
      _notify();
      _onRolled?.call(result);

      return result;
    } catch (_) {
      _isRolling = false;
      _notify();
      rethrow;
    }
  }

  // Takes back the stunt points of a roll made before this panel was opened, or
  // the wait for them. The dice themselves are not shown again.
  void restoreStunts(DiceRollResult result) {
    _stuntResult = result;
    _notify();
  }

  // Another device told whether the attack [attackId] hit. Returns its result
  // with the stunt points of a hit, or null when a later attack or cast took its
  // place.
  DiceRollResult? answerAttack(String attackId, {required bool? isHit}) {
    DiceRollResult? answered(DiceRollResult? result) =>
        result != null &&
            result.roll.askedAttackId == attackId &&
            result.answer == null
        ? _rollService.createResult(
            roll: result.roll,
            id: result.id,
            diceResults: result.diceResults,
            answer: (isHit: isHit),
          )
        : null;

    final current = answered(_currentResult);
    final stunts = answered(_stuntResult);
    if (current == null && stunts == null) return null;

    _currentResult = current ?? _currentResult;
    _stuntResult = stunts ?? _stuntResult;
    _notify();
    return stunts;
  }

  // The attack or the cast [rollId] was taken back, and its stunt points with it.
  void cancelRoll(String rollId) {
    if (_stuntResult?.id == rollId) _stuntResult = null;
    if (_currentResult case final current?
        when current.id == rollId && current.isAwaitingAnswer) {
      // Nobody tells whether it hits any more.
      _currentResult = _rollService.createResult(
        id: current.id,
        roll: current.roll,
        diceResults: current.diceResults,
        answer: (isHit: null),
      );
    }
    _notify();
  }

  // Drops the last roll, and the one the stunt points came from, when [isForgotten]
  // tells so of its id.
  void forgetRolls(bool Function(String rollId) isForgotten) {
    if (_isRolling) return;

    final stunts = _stuntResult;
    final current = _currentResult;
    if (stunts != null && isForgotten(stunts.id)) _stuntResult = null;
    if (current != null && isForgotten(current.id)) {
      _currentRoll = null;
      _currentResult = null;
      _diceCount = _minimumDisplayedDice;
      _modifier = null;
      _modifierLabel = '';
      _extraModifier = null;
      _extraModifierLabel = '';
      _bonusModifier = null;
      _bonusModifierLabel = '';
      _selectedSingleDieIndex = null;
      _results = _emptyResults();
    }
    _notify();
  }

  // The attack [rollId] was moved to [target] under the id [attackId] and waits
  // for a new answer. Returns its result while the stunt points are its own.
  DiceRollResult? moveAttack(
    String rollId, {
    required String attackId,
    required RollTarget target,
  }) {
    DiceRollResult? moved(DiceRollResult? result) => result?.id == rollId
        ? _rollService.createResult(
            id: rollId,
            roll: result!.roll.asAskedAttack(attackId).withTarget(target),
            diceResults: result.diceResults,
          )
        : null;

    final current = moved(_currentResult);
    final stunts = moved(_stuntResult);
    if (current != null) {
      _currentRoll = current.roll;
      _currentResult = current;
    }
    _stuntResult = stunts ?? _stuntResult;
    _notify();
    return stunts;
  }

  // Called by DiceGroup while the dice animate.
  void onResultsChanged(List<int?> results) {
    _results = List.of(results);
    _notify();
  }

  // Called by DiceGroup when the animation starts or stops.
  void onRollingChanged(bool isRolling) {
    _isRolling = isRolling;
    _notify();
  }

  // Drops the stunt points, for when the player has spent them or gives
  // them up. They come back only with a new roll that generates them.
  void clearStunts() {
    if (_stuntResult == null) return;

    _stuntResult = null;
    _notify();
  }

  // Puts away the outcome of the current roll. The next roll shows its own.
  void dismissOutcome() {
    if (_isOutcomeDismissed) return;

    _isOutcomeDismissed = true;
    _notify();
  }

  // Switches the dice skin. The shown roll stays.
  void changeSkin(DiceSetSkin skin) {
    if (skin.id == _skin.id) return;

    _skin = skin;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<List<int>> _rollWithDiceGroup(DiceRoll roll) {
    final diceGroup = diceGroupKey.currentState;

    if (diceGroup == null) {
      throw StateError('DiceGroup is not mounted.');
    }

    return diceGroup.roll(roll);
  }

  List<int?> _emptyResults() {
    return List.filled(
      _diceCount < _minimumDisplayedDice ? _minimumDisplayedDice : _diceCount,
      null,
    );
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }
}
