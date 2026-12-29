//lib/services/character_status_service.dart

import 'dart:math';

import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/armor_penalty_service.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/mounted_combat_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/shield_defence_service.dart';

// Parts of a bar, from 0 to 1. What they leave of it is lost.
typedef BarShares = ({double current, double bonus});
typedef TurnShares = ({double major, double minor});

// The metres each action gave this turn and how many of them are left. Null for
// an action that gave none.
typedef ActionMeters = ({int left, int paid});
typedef TurnMeters = ({ActionMeters? major, ActionMeters? minor});

// The actions a turn does not have, whatever is left of it.
typedef ForbiddenActions = ({bool major, bool minor});

// What the status card of a character on the battle map shows.
class CharacterStatusService {
  CharacterStatusService._();

  static const double _majorShare = 2 / 3;
  static const double _minorShare = 1 / 3;

  // Of a Health or Mana bar. The whole of it is the maximum with the bonus, so
  // what is lost shows with a bonus too.
  static BarShares shares({
    required int current,
    required int bonus,
    required int max,
  }) {
    final full = max + bonus;
    if (full <= 0) return (current: 0, bonus: 0);

    return (current: current / full, bonus: bonus / full);
  }

  // What the spells that forbid every action take out of the turn while they work. The
  // actions are not spent: they are back once the character is free. A minor action
  // that may still go on breaking free of another spell stays.
  //
  // TODO: Take the major action away under a spell that forbids only that one, and leave
  // the minor ones. The buttons of the major actions are grey under Mind Blast, but the
  // counter on the map and on the sheet still shows "1/1 major".
  // To see it: in a fight cast Mind Blast on a hero, fail the test and look at the
  // counter on their turn.
  static ForbiddenActions forbiddenActions(Character character) {
    final spells = ActiveSpellService.spellsInEffect(character);
    if (spells.forbiddingAll.isEmpty) return (major: false, minor: false);

    return (major: true, minor: !spells.any(_mayBreakFreeByMinorAction));
  }

  static bool _mayBreakFreeByMinorAction(SpellInEffect one) =>
      switch (one.onToken) {
        final onToken? =>
          onToken.isWorking &&
              !onToken.isFromAura &&
              !onToken.effect.isResisted &&
              spellEffectRules[one.spell.id]?.turn?.escape.cost ==
                  ActionCost.minor,
        null => false,
      };

  // What is left of the turn: a major action is two thirds of it and a minor
  // one a third, but two minor ones are a whole turn. Metres paid for but not
  // walked yet are left of the action that paid for them. Whole out of an
  // encounter.
  // [speedOverride] is the Speed an NPC's stat block sets.
  static TurnShares turnLeft(Character character, {int? speedOverride}) {
    final allowance = CharacterActionsService.moveAllowance(
      character,
      speedOverride: speedOverride,
    );
    if (allowance == null) return (major: _majorShare, minor: _minorShare);

    final combat = character.combat;
    final majorUsed = combat.majorActionsUsed;
    final minorUsed = combat.minorActionsUsed;

    final forbidden = forbiddenActions(character);
    if (forbidden.major) {
      return (
        major: 0,
        minor: !forbidden.minor && combat.hasMinorAction ? _minorShare : 0,
      );
    }

    final ofRun = allowance.leftOfRun;
    final ofMove = allowance.left - ofRun;
    double share(int meters) =>
        allowance.move > 0 ? meters / allowance.move * _minorShare : 0;

    return (
      major: majorUsed > 0
          ? min(_majorShare, share(ofRun))
          : minorUsed < 2
          ? _majorShare
          : 0,
      minor: min(
        _minorShare,
        (minorUsed == 0 ? _minorShare : 0) + share(ofMove),
      ),
    );
  }

  // None while a spell forbids to walk them with every other action.
  static TurnMeters turnMeters(Character character, {int? speedOverride}) {
    final all = CharacterActionsService.metersThisTurn(
      character,
      speedOverride: speedOverride,
    );
    if (all == null || forbiddenActions(character).major) {
      return (major: null, minor: null);
    }

    final combat = character.combat;
    ActionMeters? given(int left, int paid) =>
        paid > 0 ? (left: left, paid: paid) : null;

    return (
      major: given(combat.runMetersLeft, combat.runMetersPaid),
      minor: given(
        all.left - combat.runMetersLeft,
        all.paid - combat.runMetersPaid,
      ),
    );
  }

  // The same Defence as in the combat block. [override] is the Defence an
  // NPC's stat block sets in place of the one of the attributes.
  static int defence(Character character, {int? override}) {
    final combat = character.combat;
    final talents = character.talents;
    final spells = ActiveSpellService.spellsInEffect(character);

    final base = override != null
        ? override + spells.total((m) => m.attribute('DEXTERITY'))
        : combat.calculateDefence(
            character.attributes
                    .firstWhere((attribute) => attribute.name == 'DEXTERITY')
                    .value -
                ArmorPenaltyService.dexterityPenalty(character),
            shieldBonus: ShieldDefenceService.bonus(
              shield: character.shieldInHands,
              talents: talents,
            ),
            mountedBonus: MountedCombatService.defenceBonus(
              isMounted: combat.isMounted,
              talents: talents,
            ),
            talentBonus: OwnBonusService.defenceBonus(talents),
          );

    // A shield that sets Defence does not stack with the ones that add to it.
    final withSpells = max(
      base + spells.total((m) => m.defence),
      spells.shieldDefence ?? 0,
    );
    final effects = CombatEffectService.activeEffects(character)
        .fold(0, (sum, active) => sum + active.modifiers.defence);
    final defence = withSpells + effects;
    final change = spells.defenceChange(
      defence,
      dexterity:
          character.attributes
              .firstWhere((attribute) => attribute.name == 'DEXTERITY')
              .value -
          ArmorPenaltyService.dexterityPenalty(character),
    );

    return defence +
        (change?.change ?? 0) +
        combat.customValue(CombatStat.defence);
  }

  // The same Armor Rating as in the combat block. [override] is the rating
  // an NPC's stat block sets in place of the one of the armour.
  static int armor(Character character, {int? override}) => max(
    0,
    (override ?? ArmorPenaltyService.armorRating(character)) +
        ActiveSpellService.spellsInEffect(character).total((m) => m.armor) +
        character.combat.customValue(CombatStat.armorRating),
  );
}
