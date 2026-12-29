//lib/services/healing_service.dart

import 'dart:math';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';

// What Health given to a character really added, less than was given when they
// had less to regain, and the Health they had before it, so a reroll can count
// from there.
typedef Healing = ({int gained, int healthBefore});

// Gives Health to a character on the device that holds their sheet. Bonus Health
// stays as it is.
class HealingService {
  HealingService._();

  // Whether a spell keeps all Health from coming back to [target].
  static bool isForbidden(Character target) =>
      ActiveSpellService.spellsInEffect(target).blocksHealing;

  // Why [event] gives [target] nothing, or null when it does.
  static HealthRefusalReason? refusalOf(Character target, HealthGiven event) =>
      event.isForDying && !target.combat.isDying
      ? HealthRefusalReason.notDying
      : isForbidden(target)
      ? HealthRefusalReason.forbidden
      : null;

  // How much [event] gives [target], or null when it is refused, see [refusalOf].
  static int? amountFor(Character target, HealthGiven event) {
    if (refusalOf(target, event) != null) return null;

    final bonus = switch (event.targetAttribute) {
      final name? => SpellRollService.attributeValue(target.attributes, name),
      null => 0,
    };
    return max(0, event.amount + bonus);
  }

  // The Health after [amount] is given in place of what gave [replaced].
  static int healthAfter({
    required int health,
    required int maxHealth,
    required int amount,
    int replaced = 0,
  }) => min(max(health, maxHealth), max(0, health - replaced) + amount);

  // The hero after [event], with what it gave and the note for the roll history.
  // A reroll that replaces [replaced] takes that back first, and the note counts
  // from the Health before it. Null when the hero is refused, see [refusalOf].
  static ({Character hero, Healing healing, HealthNote note})? apply(
    Character hero,
    HealthGiven event, {
    Healing? replaced,
  }) {
    final amount = amountFor(hero, event);
    if (amount == null) return null;

    final combat = hero.combat;
    final firstGained = replaced?.gained ?? 0;
    final before = combat.currentHealth;
    final restored = max(0, before - firstGained);
    combat.currentHealth = healthAfter(
      health: before,
      maxHealth: combat.maxHealth,
      amount: amount,
      replaced: firstGained,
    );
    final after = combat.currentHealth;
    final healing = (
      gained: after - restored,
      healthBefore: replaced?.healthBefore ?? before + combat.bonusHealth,
    );

    return (
      hero: hero.copyWith(combat: combat),
      healing: healing,
      note: HealthNote.healed(
        name: event.target.name,
        characterId: hero.id,
        before: healing.healthBefore,
        healing: amount,
        after: after + combat.bonusHealth,
        isFull: after == combat.maxHealth,
      ),
    );
  }
}
