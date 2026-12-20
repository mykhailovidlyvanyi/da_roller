//lib/models/actions/game_action.dart

import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';

// What an action takes out of the turn.
enum ActionCost { major, minor, free }

// What an action takes out of a Move: all of it, or half the Speed. The rest of
// the Speed is left to move.
enum MovePart { whole, half }

// Why the character cannot take the action now.
enum ActionBlock {
  // Health is 0: the character can only speak.
  dying,

  // No ammunition of the weapon's type is equipped.
  noAmmunition,

  // The weapon was not reloaded after its last attack.
  notLoaded,

  // There is nothing to reload.
  alreadyLoaded,

  notEnoughMana,

  // The weapon cannot be used while mounted, or on foot.
  weaponNotUsable,

  // The weapon is put away while the other set is in the hands.
  weaponNotDrawn,

  // The fighting style needs other weapons in the hands.
  wrongWeapons,

  // A prone character cannot run or mount before standing up.
  prone,

  // A mounted character cannot drop prone before dismounting.
  mounted,
}

// The weapon an action attacks with and what the action changes in its rolls.
class ActionAttack {
  final Weapon weapon;
  final int attackBonus;
  final int damageBonus;
  final int extraDamageDice;

  // An off-hand attack adds only half the Strength to the damage.
  final bool halvesDamageAttribute;

  // False when a hit deals no damage, or the app cannot roll it.
  final bool rollsDamage;
  final bool givesStuntPoints;

  // False for an attack that cannot be combined with Expert Strike.
  final bool allowsExpertStrike;

  // Mana spent before the attack roll.
  final int manaCost;

  // How far a hit may move the target, in meters. Null when it cannot.
  final int? pushDistance;

  const ActionAttack({
    required this.weapon,
    this.attackBonus = 0,
    this.damageBonus = 0,
    this.extraDamageDice = 0,
    this.halvesDamageAttribute = false,
    this.rollsDamage = true,
    this.givesStuntPoints = true,
    this.allowsExpertStrike = true,
    this.manaCost = 0,
    this.pushDistance,
  });

  // Expert Strike is for melee attacks only.
  bool get takesExpertStrike => allowsExpertStrike && weapon is MeleeWeapon;
}

// The focus test an action asks for.
class ActionTest {
  final String focusId;

  // Null for an opposed test.
  final int? targetNumber;

  // For Heal: how many times the dragon die counts in the Health an ally
  // regains on a success. Null for a test that heals nobody.
  final int? healingMultiplier;

  const ActionTest(this.focusId, {this.targetNumber, this.healingMultiplier});
}

// Something the character can do on its turn. At most one of [attack], [test]
// and [spell] is set; an action without them has nothing to roll.
class GameAction {
  // Key of the name and description in action_translations.dart, or of the
  // class power when [isClassPower].
  final String id;
  final ActionCost cost;
  final ActionBlock? block;
  final ActionAttack? attack;
  final ActionTest? test;

  // A test rolled before the attack to be allowed to make it. Takes nothing
  // out of the turn.
  final ActionTest? openingTest;
  final Spell? spell;

  // The weapon Reload is for.
  final RangedWeapon? reloads;

  // What the action leaves in effect. With several the player picks one.
  final List<CombatEffect> effects;

  // Whether the bow is in the hands after the action. Null for an action that
  // leaves the hands as they are.
  final bool? drawsBow;

  // Whether the character is mounted after the action. Null for an action that
  // changes nothing about it.
  final bool? mounts;

  // Whether the character lies on the ground after the action. Null for an
  // action that changes nothing about it.
  final bool? dropsProne;

  // Null for an action that is not a part of a Move.
  final MovePart? movePart;

  // How far the character moves, in meters. For half of a Move, what it takes
  // out of the Speed.
  final int? distance;

  // Whether the rules allow it only before the major action of the turn.
  final bool isBeforeMajorAction;

  // Whether the name and description are those of a class power.
  final bool isClassPower;

  // Talent ranks that give or change the action. Their descriptions are
  // shown under the action's own.
  final List<String> talentDescriptionIds;

  const GameAction({
    required this.id,
    required this.cost,
    this.block,
    this.attack,
    this.test,
    this.openingTest,
    this.spell,
    this.reloads,
    this.effects = const [],
    this.drawsBow,
    this.mounts,
    this.dropsProne,
    this.movePart,
    this.distance,
    this.isBeforeMajorAction = false,
    this.isClassPower = false,
    this.talentDescriptionIds = const [],
  });

  bool get isBlocked => block != null;

  // The last arrow or the last Mana is already spent when the damage of that
  // attack or spell is rolled, and the weapon is unloaded by then, so neither
  // stops the effect roll.
  bool get canRollEffect => switch (block) {
    null ||
    ActionBlock.noAmmunition ||
    ActionBlock.notLoaded ||
    ActionBlock.notEnoughMana => true,
    ActionBlock.dying ||
    ActionBlock.alreadyLoaded ||
    ActionBlock.weaponNotUsable ||
    ActionBlock.weaponNotDrawn ||
    ActionBlock.wrongWeapons ||
    ActionBlock.prone ||
    ActionBlock.mounted => false,
  };
}
