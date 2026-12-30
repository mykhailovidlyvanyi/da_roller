//lib/services/target_stats_service.dart

import 'dart:math';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/armor_penalty_service.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';

// What protects a target on the battle map from an attack: the Defence an
// attack roll must equal or beat to hit, and the armour taken off the damage
// of a hit.
// TODO: Add what the app does not know yet and the GM decides, such as
// cover, and the Pierce Armor stunt of the attacker.
class TargetStats {
  final int defence;

  // Added to [defence] against melee attacks only.
  final int meleeDefence;

  // The same against ranged attacks only.
  final int rangedDefence;
  final int armor;

  // Armour against penetrating damage.
  final int penetratingArmor;

  // Whether a spell such as Force Field keeps all damage off.
  final bool isImmuneToDamage;

  const TargetStats({
    required this.defence,
    this.meleeDefence = 0,
    this.rangedDefence = 0,
    required this.armor,
    this.penetratingArmor = 0,
    this.isImmuneToDamage = false,
  });

  // The same against what does no harm to the target at all.
  TargetStats get immune => TargetStats(
    defence: defence,
    meleeDefence: meleeDefence,
    rangedDefence: rangedDefence,
    armor: armor,
    penetratingArmor: penetratingArmor,
    isImmuneToDamage: true,
  );

  int defenceAgainst({required bool isMelee}) =>
      defence + (isMelee ? meleeDefence : rangedDefence);

  // What the armour takes off the damage, more than there is of it when it is all
  // of one kind, as the roll history tells the whole armour then.
  int armorAgainst(
    int damage, {
    bool isPenetrating = false,
    int penetrating = 0,
  }) => isImmuneToDamage || penetrating > 0 && !isPenetrating
      ? damage -
            healthLost(
              damage,
              isPenetrating: isPenetrating,
              penetrating: penetrating,
            )
      : isPenetrating
      ? penetratingArmor
      : armor;

  // Health the target loses to [damage], never below 0. [penetrating] of it
  // pierces armour, or all of it with [isPenetrating].
  int healthLost(
    int damage, {
    bool isPenetrating = false,
    int penetrating = 0,
  }) {
    if (isImmuneToDamage) return 0;

    final piercing = isPenetrating ? damage : min(damage, penetrating);
    final rest = damage - piercing;
    final offRest = min(rest, armor);
    // The armour that has stopped the rest does not stop this too.
    final offPiercing = min(piercing, max(0, penetratingArmor - offRest));

    return max(0, rest - offRest + piercing - offPiercing);
  }

  @override
  bool operator ==(Object other) =>
      other is TargetStats &&
      other.defence == defence &&
      other.meleeDefence == meleeDefence &&
      other.rangedDefence == rangedDefence &&
      other.armor == armor &&
      other.penetratingArmor == penetratingArmor &&
      other.isImmuneToDamage == isImmuneToDamage;

  @override
  int get hashCode => Object.hash(
    defence,
    meleeDefence,
    rangedDefence,
    armor,
    penetratingArmor,
    isImmuneToDamage,
  );

  @override
  String toString() =>
      'TargetStats($defence, +$meleeDefence melee, '
      '+$rangedDefence ranged, $armor, '
      '$penetratingArmor penetrating${isImmuneToDamage ? ', immune' : ''})';
}

class TargetStatsService {
  TargetStatsService._();

  // The same numbers as the sheet of the hero shows.
  static TargetStats ofHero(Character hero) => _of(hero);

  // The same numbers as the sheet of the NPC shows, the ratings of its stat
  // block included.
  static TargetStats ofNpc(Npc npc) => _of(
    npc.character,
    defenceOverride: npc.defenseOverride,
    armorOverride: npc.armorRatingOverride,
  );

  static TargetStats _of(
    Character character, {
    int? defenceOverride,
    int? armorOverride,
  }) {
    final spells = ActiveSpellService.spellsInEffect(character);

    return TargetStats(
      defence: CharacterStatusService.defence(
        character,
        override: defenceOverride,
      ),
      meleeDefence: CombatEffectService.activeEffects(character)
          .fold(0, (sum, active) => sum + active.modifiers.meleeDefence),
      rangedDefence: spells.total((modifiers) => modifiers.rangedDefence),
      armor: CharacterStatusService.armor(character, override: armorOverride),
      penetratingArmor: ArmorPenaltyService.penetratingArmorRating(character),
      isImmuneToDamage: spells.isImmuneToDamage,
    );
  }
}
