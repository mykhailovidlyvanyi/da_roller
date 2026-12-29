//lib/controllers/roll_follow_up_controller.dart

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/reroll_offer.dart';
import 'package:da_roller/models/dice/talent_reminder.dart';
import 'package:da_roller/models/spells/magic_mishap.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/magic_mishap_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/recovery_service.dart';
import 'package:da_roller/services/reroll_service.dart';
import 'package:da_roller/services/talents/talent_reminder_service.dart';

// Whose roll it was: the hero of a player, or one copy of an NPC. What follows
// the roll is theirs, whoever is open by then.
class RollOwner {
  // As they are now. Null once they are gone, such as a copy whose token left
  // the battle map.
  final Character? Function() read;
  final ValueChanged<Character> write;

  // Makes one more roll for them.
  final Future<DiceRollResult?> Function(DiceRoll roll) roll;

  const RollOwner({
    required this.read,
    required this.write,
    required this.roll,
  });
}

typedef OwnedMishap = ({
  RollOwner owner,
  MagicMishap mishap,
  DiceRollResult castingRoll,
});

// What the last roll leaves to handle: a magic mishap, the right to reroll and
// the reminder of a talent. The same for a hero and for the NPCs of the game
// master.
class RollFollowUpController extends ChangeNotifier {
  // A reroll took the place of the first result, such as that of damage.
  final void Function(DiceRollResult first, DiceRollResult reroll)? onRerolled;

  // The right to make the roll [first] again is gone: it was given up, or another
  // roll has come. Not called for a roll that has come to nothing.
  final void Function(DiceRollResult first)? onRerollGone;

  RollFollowUpController({this.onRerolled, this.onRerollGone});

  // The Mana is that before the roll: a new result of rest replaces what the
  // first one restored.
  ({RollOwner owner, RerollOffer offer, int? manaBefore})? _reroll;
  ({RollOwner owner, TalentReminder reminder})? _talentReminder;
  OwnedMishap? _mishap;
  bool _isMishapBadgeDismissed = false;
  bool _isDisposed = false;

  RerollOffer? get rerollOffer => _reroll?.offer;

  // Whether [result] may still be made again.
  bool canReroll(DiceRollResult result) =>
      identical(_reroll?.offer.result, result);

  TalentReminder? get talentReminder => _talentReminder?.reminder;

  // The mishap being handled. It stays through later rolls until it is closed.
  OwnedMishap? get mishap => _mishap;

  // Whether the mishap block of the dice panel was put away.
  bool get isMishapBadgeDismissed => _isMishapBadgeDismissed;

  // Takes the [result] of a roll of [owner], before their sheet counts it.
  // Returns whether it caused a magic mishap.
  bool handle(RollOwner owner, DiceRollResult result) {
    final character = owner.read();
    final offer = character == null
        ? null
        : RerollService.offerFor(character, result);
    final reminder = character == null
        ? null
        : TalentReminderService.reminderFor(character, result);
    final mishap = character == null
        ? null
        : MagicMishapService.fromCastingRoll(
            result,
            cheaperSchools: OwnBonusService.cheaperSchools(character),
          );

    final last = _reroll?.offer.result;
    _reroll = offer == null
        ? null
        : (
            owner: owner,
            offer: offer,
            manaBefore: character?.combat.currentMana,
          );
    _talentReminder = reminder == null
        ? null
        : (owner: owner, reminder: reminder);
    if (mishap != null) {
      _mishap = (owner: owner, mishap: mishap, castingRoll: result);
      _isMishapBadgeDismissed = false;
    }
    // Its own reroll tells of itself, see [rollAgain].
    if (last != null && result.roll.reroll == null) onRerollGone?.call(last);
    notifyListeners();

    return mishap != null;
  }

  // Drops what is left of the rolls of those who are gone.
  void forgetGone() {
    bool isGone(RollOwner? owner) => owner != null && owner.read() == null;

    final reroll = isGone(_reroll?.owner);
    final reminder = isGone(_talentReminder?.owner);
    final mishap = isGone(_mishap?.owner);
    if (!reroll && !reminder && !mishap) return;

    if (reroll) _reroll = null;
    if (reminder) _talentReminder = null;
    if (mishap) _mishap = null;
    notifyListeners();
  }

  // The roll [rollId] came to nothing, so it cannot be made again.
  void forgetRoll(String rollId) {
    if (_reroll?.offer.result.id != rollId) return;

    _reroll = null;
    notifyListeners();
  }

  // The same for every roll [isForgotten] tells of, with the mishap it caused.
  void forgetRolls(bool Function(String rollId) isForgotten) {
    bool isOver(DiceRollResult? result) =>
        result != null && isForgotten(result.id);

    if (isOver(_reroll?.offer.result)) _reroll = null;
    if (isOver(_talentReminder?.reminder.result)) _talentReminder = null;
    if (isOver(_mishap?.castingRoll)) _mishap = null;
    notifyListeners();
  }

  void dismissReroll() {
    final last = _reroll?.offer.result;
    _reroll = null;
    if (last != null) onRerollGone?.call(last);
    notifyListeners();
  }

  void dismissTalentReminder() {
    _talentReminder = null;
    notifyListeners();
  }

  void dismissMishapBadge() {
    _isMishapBadgeDismissed = true;
    notifyListeners();
  }

  // Makes the last roll again. Its bonuses are those of the first one, and the
  // sheet does not see it: what an effect gave once is not used up again.
  Future<void> rollAgain() async {
    final reroll = _reroll;
    if (reroll == null) return;

    final (:owner, :offer, :manaBefore) = reroll;
    final result = await owner.roll(
      offer.result.roll.asReroll(talentId: offer.talentId),
    );
    if (result == null || _isDisposed) return;

    onRerolled?.call(offer.result, result);
    if (result.roll.subject is RestManaRollSubject) {
      _replaceRestMana(
        owner,
        before: manaBefore,
        from: offer.result.total,
        to: result.total,
      );
    }
  }

  // Counts from the Mana before the rest, as max Mana may have cut the first
  // result. Mana spent since then stays spent.
  void _replaceRestMana(
    RollOwner owner, {
    required int? before,
    required int from,
    required int to,
  }) {
    final character = owner.read();
    if (character == null) return;

    final combat = character.combat;
    final current = combat.currentMana;
    final maxMana = combat.maxMana;
    if (before == null || current == null || maxMana == null) return;

    int restored(int total) =>
        min(RecoveryService.restManaPerHour(total), maxMana - before);

    combat.currentMana = current + restored(to) - restored(from);
    owner.write(character.copyWith(combat: combat));
  }

  // The tests of a mishap take the effects of actions too, such as the
  // penalty of Guard Up.
  Future<DiceRollResult?> rollMishap(
    DiceRoll roll, {
    required String Function(CombatEffect effect) nameOf,
  }) async {
    final owner = _mishap?.owner;
    final character = owner?.read();
    if (owner == null || character == null) return null;

    final result = await owner.roll(
      CombatEffectService.applyTo(roll, character: character, nameOf: nameOf),
    );

    if (result != null && !_isDisposed && CombatEffectService.isTest(roll)) {
      _changeMage((character) => character.combat.endNextTestEffects());
    }

    return result;
  }

  void spendMishapMana(int amount) =>
      _changeMage((mage) => mage.combat.spendMana(amount));

  void loseMishapHealth(int amount) =>
      _changeMage((mage) => mage.combat.takeDamage(amount));

  void fallFromMishap() => _changeMage((mage) => mage.combat.isProne = true);

  void _changeMage(void Function(Character mage) change) {
    final owner = _mishap?.owner;
    final mage = owner?.read();
    if (owner == null || mage == null) return;

    change(mage);
    owner.write(mage.copyWith(combat: mage.combat));
  }

  void closeMishap() {
    _mishap = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    // The screen is gone, and the offer with it. Not at once: the others cannot be
    // rebuilt while it closes.
    if (_reroll?.offer.result case final last?) {
      scheduleMicrotask(() => onRerollGone?.call(last));
    }
    super.dispose();
  }
}
