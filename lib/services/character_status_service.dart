//lib/services/character_status_service.dart

import 'dart:math';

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

// What the status card of a character on the battle map shows.
class CharacterStatusService {
  CharacterStatusService._();

  static const double _majorShare = 2 / 3;
  static const double _minorShare = 1 / 3;

  // Of a Health or Mana bar. With a bonus the two of them fill it whole, and
  // nothing shows as lost.
  static BarShares shares({
    required int current,
    required int bonus,
    required int max,
  }) {
    final full = bonus > 0 ? current + bonus : max;
    if (full <= 0) return (current: 0, bonus: 0);

    return (current: current / full, bonus: bonus / full);
  }

  // What is left of the turn: a major action is two thirds of it and a minor
  // one a third, but two minor ones are a whole turn. Metres paid for but not
  // walked yet count as their part of a Move, with the minor action. Whole out
  // of an encounter.
  static TurnShares turnLeft(Character character) {
    final allowance = CharacterActionsService.moveAllowance(character);
    if (allowance == null) return (major: _majorShare, minor: _minorShare);

    final combat = character.combat;
    final major = combat.majorActionsUsed == 0 && combat.minorActionsUsed < 2
        ? _majorShare
        : 0.0;
    final minor = combat.minorActionsUsed == 0 && combat.majorActionsUsed < 2
        ? _minorShare
        : 0.0;
    final walk = allowance.move > 0
        ? allowance.left / allowance.move * _minorShare
        : 0.0;

    return (major: major, minor: min(1 - major, minor + walk));
  }

  // The same Defence as in the combat block.
  static int defence(Character character) {
    final combat = character.combat;
    final talents = character.talents;
    final spells = ActiveSpellService.spellsInEffect(character);

    final base = combat.calculateDefence(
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

    // A spell that sets Defence does not stack with the ones that add to it.
    final withSpells = max(
      base + spells.total((m) => m.defence),
      spells.shieldDefence ?? 0,
    );
    final effects = CombatEffectService.activeEffects(character)
        .fold(0, (sum, active) => sum + active.modifiers.defence);

    return withSpells + effects + combat.customValue(CombatStat.defence);
  }

  // The same Armor Rating as in the combat block.
  static int armor(Character character) => max(
    0,
    ArmorPenaltyService.armorRating(character) +
        ActiveSpellService.spellsInEffect(character).total((m) => m.armor) +
        character.combat.customValue(CombatStat.armorRating),
  );
}
