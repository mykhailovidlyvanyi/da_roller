//lib/services/action_reach_service.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/class_level_power_service.dart';

// How far from the hero an action reaches, as the battle map shows it.
abstract final class ActionReachService {
  // A melee attack reaches the hexagons next to the hero.
  static const int meleeReach = BattleMap.metersPerCell;

  // The zones of [action] of [character]. The forbidden ones come first, the
  // others nearest first. Empty for an action that reaches nowhere.
  static List<ReachZone> reachOf(
    GameAction action,
    Character character, {
    int? speedOverride,
  }) {
    if (action.spell case final spell?) return spell.reach;

    final distance = action.distance;
    final weapon = action.attack?.weapon;

    if (action.id == 'charge') return _charge(distance ?? 0);
    if (action.id == 'backstab') return _backstab(character, speedOverride);

    if (weapon is RangedWeapon) {
      return [
        ReachZone(ReachKind.attack, weapon.shortRange),
        ReachZone(ReachKind.farAttack, weapon.longRange),
      ];
    }
    if (weapon != null) return const [ReachZone(ReachKind.attack, meleeReach)];

    return distance == null || distance <= 0
        ? const []
        : [ReachZone(ReachKind.move, distance)];
  }

  // Whether nothing tells how far [action] reaches, though it is made on
  // someone: a custom attack spell has no range. The game master judges it.
  static bool hasUnknownReach(GameAction action) => switch (action.spell) {
    final spell? =>
      spell.isCustom &&
          spell.reach.isEmpty &&
          (spell.type == SpellType.attack ||
              spell.roll?.kind == SpellRollKind.damage),
    null => false,
  };

  // The hero must run up to the foe: one already next to them is out.
  static List<ReachZone> _charge(int distance) => [
    const ReachZone(ReachKind.forbidden, meleeReach),
    if (distance > 0) ReachZone(ReachKind.move, distance),
    ReachZone(ReachKind.attack, distance + meleeReach),
  ];

  // The hero first comes up with a Move, and not to a foe that stood next to
  // them at the start of the turn, unless Feint fools that one.
  static List<ReachZone> _backstab(Character character, int? speedOverride) {
    final combat = character.combat;
    final hasFeint = ClassLevelPowerService.sheetPowers(character)
        .any((power) => power.id == 'rogue_feint');

    // What is left of a Move already taken, or a Move still to take.
    final approach = combat.metersPaid > 0
        ? combat.metersLeft
        : combat.hasMinorAction
        ? _moveDistance(character, speedOverride)
        : 0;

    return [
      if (!hasFeint)
        ReachZone(
          ReachKind.forbidden,
          meleeReach,
          // Out of an encounter there are no turns.
          fromTurnStart: combat.isInEncounter,
        ),
      if (approach > 0) ReachZone(ReachKind.move, approach),
      ReachZone(ReachKind.attack, approach + meleeReach),
    ];
  }

  static int _moveDistance(Character character, int? speedOverride) =>
      CharacterActionsService.actions(
        character,
        speedOverride: speedOverride,
      ).firstWhereOrNull((action) => action.id == 'move')?.distance ??
      0;
}
