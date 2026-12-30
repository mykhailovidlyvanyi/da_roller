//lib/models/battle_map/area_pick_request.dart

import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell_area.dart';

// What the cast takes now: the Mana, whether it can be made at all, whether its
// action is used already, so the button is grey but works, and why, if there is
// something to tell.
typedef AreaPickTerms = ({int cost, bool isBlocked, bool isLate, String? note});

// A cast whose area or targets are picked on the battle map before it is made.
// Nothing is spent until [onCast].
class AreaPickRequest {
  final String spellName;
  final SpellArea area;

  // Where the area may be placed and the targets may stand, see Spell.reach.
  final List<ReachZone> reach;

  // How many targets may be picked one by one now, see PickedTargets. Null for
  // any other area.
  final int? Function() maxTargets;

  // Whether the caster may pick themselves one by one, see Spell.canTargetSelf.
  final bool canPickSelf;

  // The terms of the cast on that many targets. The Mana of the caster may change
  // while they pick.
  final AreaPickTerms Function(int targets) termsOf;

  // Casts the spell on those it covers now. [mainTargetId] is the token of the one
  // among them the area is around, see CircleAtPoint.isAroundTarget, and [place] the
  // middle of the area.
  final void Function(
    List<RollTarget> targets, {
    String? mainTargetId,
    HexCell? place,
  })
  onCast;

  const AreaPickRequest({
    required this.spellName,
    required this.area,
    required this.reach,
    required this.maxTargets,
    this.canPickSelf = false,
    required this.termsOf,
    required this.onCast,
  });
}

// Lets the one who acts pick on the map.
typedef AreaPickStarter = void Function(AreaPickRequest request);
