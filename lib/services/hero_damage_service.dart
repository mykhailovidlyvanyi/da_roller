//lib/services/hero_damage_service.dart

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/target_stats_service.dart';

// What damage dealt to a hero took: the Health it took off, and the Health the
// hero had before it, so a reroll can count from there.
typedef HeroHit = ({int healthLost, int healthBefore});

// Takes the damage other heroes deal off the sheet of a hero, on the device
// that holds it.
class HeroDamageService {
  HeroDamageService._();

  // The hero after [event], with what it took and the note for the roll
  // history. A reroll that replaces [replaced] gives back what that one took
  // first, and the note counts from the Health before it.
  static ({Character hero, HeroHit hit, HealthNote note}) apply(
    Character hero,
    DamageDealt event, {
    HeroHit? replaced,
  }) {
    final stats = TargetStatsService.ofHero(hero);
    final healthLost = stats.healthLost(
      event.damage,
      isPenetrating: event.isPenetrating,
    );

    final combat = hero.combat;
    int total() => combat.currentHealth + combat.bonusHealth;
    final before = total();
    final change = (replaced?.healthLost ?? 0) - healthLost;
    if (change < 0) combat.takeDamage(-change);
    if (change > 0) combat.heal(change);
    final healthBefore = replaced?.healthBefore ?? before;

    return (
      hero: hero.copyWith(combat: combat),
      hit: (healthLost: healthLost, healthBefore: healthBefore),
      note: HealthNote(
        name: event.target.name,
        characterId: hero.id,
        before: healthBefore,
        damage: event.damage,
        armor: stats.armorAgainst(isPenetrating: event.isPenetrating),
        after: total(),
      ),
    );
  }
}
