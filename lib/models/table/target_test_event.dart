//lib/models/table/target_test_event.dart

import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test.dart';

// What one character does to another one at the table, sent to every device
// there: the request of a test, its rolls, its end, an attack and whether it
// hit, the damage they lead to and the Health given. Each device works out the
// rest from them by itself.
sealed class TargetTestEvent {
  const TargetTestEvent();

  // One event that comes twice, as when it was sent again, has the same id and
  // counts once.
  String get id;

  // The turn it was made in, see Encounter.turnId, for what is worth nothing once
  // that turn is taken back. Null out of a fight, and for the rest.
  String? get turnId => null;
}

class TestRequested extends TargetTestEvent {
  final TestRequest request;

  @override
  final String? turnId;

  const TestRequested(this.request, {this.turnId});

  @override
  String get id => request.id;
}

// One side of a test rolled.
class TestRolled extends TargetTestEvent {
  @override
  final String id;
  final String requestId;
  final TestSide side;
  final TestRoll roll;

  // The id of the TestRolled this one takes the place of: that roll could be made
  // again, see TestRoll.canReroll, and now stands for good or was made again.
  final String? replacesId;

  const TestRolled({
    required this.id,
    required this.requestId,
    required this.side,
    required this.roll,
    this.replacesId,
  });
}

// The initiator gave the test up, as when their turn ended without it.
class TestCancelled extends TargetTestEvent {
  final String requestId;

  const TestCancelled(this.requestId);

  @override
  String get id => 'cancelled $requestId';
}

// A device has come to the table and does not know the tests that are open
// there: those who asked for them ask again.
class OpenTestsWanted extends TargetTestEvent {
  @override
  final String id;

  // The tests this device still has open: it may have missed that one was given
  // up, and those who gave it up tell again.
  final List<String> openIds;

  const OpenTestsWanted(this.id, {this.openIds = const []});
}

// An attack on a token whose sheet is on another device. That one knows the
// Defence and answers with AttackAnswered.
class AttackRolled extends TargetTestEvent {
  // TurnAttack.id. One sent again asks for the same answer again.
  final String attackId;

  final RollTarget target;
  final int total;
  final bool isMelee;

  @override
  final String? turnId;

  const AttackRolled({
    required this.attackId,
    required this.target,
    required this.total,
    required this.isMelee,
    this.turnId,
  });

  AttackRolled inTurn(String? turnId) => AttackRolled(
    attackId: attackId,
    target: target,
    total: total,
    isMelee: isMelee,
    turnId: turnId,
  );

  // Not that of the attack alone, which is the id of its damage.
  @override
  String get id => 'attack $attackId';
}

// Whether the attack hit, without the Defence it was made against. [isHit] is
// null when nobody has the sheet of the target any more: the GM decides.
class AttackAnswered extends TargetTestEvent {
  final String attackId;
  final bool? isHit;

  const AttackAnswered(this.attackId, {required this.isHit});

  @override
  String get id => 'answered $attackId';
}

// The tests of the others that a device still has open, told to one who has come
// to the table: those given up are cancelled again.
class OpenTestsKnown extends TargetTestEvent {
  @override
  final String id;

  final List<String> openIds;

  const OpenTestsKnown(this.id, {required this.openIds});
}

// The one who made an attack or a cast took it back while it waited. The tests
// of a cast are given up with TestCancelled.
class RollCancelled extends TargetTestEvent {
  // RollRecord.id.
  final String rollId;

  // Null for a cast.
  final String? attackId;

  const RollCancelled(this.rollId, {this.attackId});

  @override
  String get id => 'cancelled roll $rollId';
}

// The device with the sheet of the target took the damage, so the one that dealt
// it does not send it again.
class DamageTaken extends TargetTestEvent {
  final String damageId;

  const DamageTaken(this.damageId);

  @override
  String get id => 'taken $damageId';
}

// Why the Health given to somebody changed nothing: it was for the dying only and
// they are not dying, or a spell keeps Health from coming back to them.
enum HealthRefusalReason { notDying, forbidden }

// The same for the Health given. With [refusal] nothing has changed.
class HealthTaken extends TargetTestEvent {
  final String givenId;
  final HealthRefusalReason? refusal;

  const HealthTaken(this.givenId, {this.refusal});

  @override
  String get id => 'taken $givenId';
}

// What changes the sheet of [target] on the device that holds it. It is sent
// again until that device tells that it took it.
sealed class SheetEvent extends TargetTestEvent {
  const SheetEvent();

  RollTarget get target;

  // The one this replaces, as a reroll does: what that one did is taken back
  // first. Null for none.
  String? get replacesId => null;
}

// A spell knocked [target] down. The same on every device for one cast and target,
// so it counts once.
class KnockedDown extends SheetEvent {
  // DiceRollResult.id of the cast.
  final String castId;
  @override
  final RollTarget target;

  // Whether they lose the action they prepared too.
  final bool losesPrepared;

  // That of the cast, as for damage.
  @override
  final String? turnId;

  const KnockedDown({
    required this.castId,
    required this.target,
    this.losesPrepared = false,
    this.turnId,
  });

  @override
  String get id => 'knocked $castId ${target.tokenId}';
}

// The device with the sheet of the target has laid them down.
class KnockTaken extends TargetTestEvent {
  final String knockId;

  const KnockTaken(this.knockId);

  @override
  String get id => 'taken $knockId';
}

// Mana [target] gains, or loses when [amount] is below 0. Who sends it never learns how
// much of it they had.
class ManaChanged extends SheetEvent {
  @override
  final String id;
  @override
  final RollTarget target;
  final int amount;

  @override
  final String? replacesId;

  // That of the cast, as for damage.
  @override
  final String? turnId;

  const ManaChanged({
    required this.id,
    required this.target,
    required this.amount,
    this.replacesId,
    this.turnId,
  });
}

// The device with the sheet of the target has changed their Mana.
class ManaTaken extends TargetTestEvent {
  final String changeId;

  const ManaTaken(this.changeId);

  @override
  String get id => 'taken $changeId';
}

// Somebody has cast a spell or paid its upkeep, and [mage] may stop it: the device
// with their sheet answers with CastAnswered. It does not tell what spell it is.
class CastAsked extends TargetTestEvent {
  @override
  final String id;

  // What waits for the answer: DiceRollResult.id of the cast, or an id of its own for
  // an upkeep.
  final String castId;

  final CastStopKind kind;
  final RollTarget mage;

  // Who has cast it.
  final RollTarget caster;

  // The Mana it takes to stop it.
  final int cost;

  @override
  final String? turnId;

  const CastAsked({
    required this.id,
    required this.castId,
    required this.kind,
    required this.mage,
    required this.caster,
    required this.cost,
    this.turnId,
  });
}

// How a spell is stopped.
enum CastStopKind {
  // By Mana Cleanse, for everyone. The mage may choose.
  cleanse,

  // By Spell Shield, for the mage alone. It works by itself.
  shield,
}

class CastAnswered extends TargetTestEvent {
  final String askId;
  final bool isStopped;

  const CastAnswered(this.askId, {required this.isStopped});

  @override
  String get id => 'answered $askId';
}

// What changes the Health of [target].
sealed class HealthEvent extends SheetEvent {
  const HealthEvent();
}

// Damage dealt to a hero or an NPC, sent to the device that holds their sheet:
// that one takes the armour off and the rest off their Health, so no device
// changes the sheet of another one.
class DamageDealt extends HealthEvent {
  @override
  final String id;
  @override
  final RollTarget target;
  final int damage;
  final bool isPenetrating;

  // How much of [damage] pierces armour when the rest does not, see
  // DiceRoll.penetratingBonus.
  final int penetrating;

  // Who regains all that gets through the armour, see DrainedHealing. The device
  // of the target gives it to them with HealthGiven, as only that one knows how
  // much it is. Null for other damage.
  final RollTarget? drainedBy;

  // The spell whose damage it is, see ChangeBattleMapTokenHealth.spellId.
  final String? spellId;

  // Whether it is of a weapon no spell has enchanted, which does not hurt a spirit.
  final bool isOrdinaryWeapon;

  @override
  final String? replacesId;

  // That of its roll: the damage may come when the next turn goes on.
  @override
  final String? turnId;

  const DamageDealt({
    required this.id,
    required this.target,
    required this.damage,
    this.isPenetrating = false,
    this.penetrating = 0,
    this.drainedBy,
    this.spellId,
    this.isOrdinaryWeapon = false,
    this.replacesId,
    this.turnId,
  });
}

// Health given to a hero or an NPC, up to their maximum. Armour and bonus Health
// have no part in it.
class HealthGiven extends HealthEvent {
  @override
  final String id;
  @override
  final RollTarget target;
  final int amount;

  // An attribute of the target added to [amount], as CharacterAttribute.name.
  // Null for none.
  final String? targetAttribute;

  // Whether only a dying target regains it.
  final bool isForDying;

  @override
  final String? replacesId;

  // That of the cast, as for damage.
  @override
  final String? turnId;

  const HealthGiven({
    required this.id,
    required this.target,
    required this.amount,
    this.targetAttribute,
    this.isForDying = false,
    this.replacesId,
    this.turnId,
  });
}
