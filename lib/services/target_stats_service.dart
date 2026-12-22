//lib/services/target_stats_service.dart

import 'dart:math';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dm/npc.dart';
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
  final int armor;

  // Armour against penetrating damage.
  final int penetratingArmor;

  const TargetStats({
    required this.defence,
    this.meleeDefence = 0,
    required this.armor,
    this.penetratingArmor = 0,
  });

  int defenceAgainst({required bool isMelee}) =>
      defence + (isMelee ? meleeDefence : 0);

  // The armour taken off the damage.
  int armorAgainst({bool isPenetrating = false}) =>
      isPenetrating ? penetratingArmor : armor;

  // Health the target loses to [damage], never below 0.
  int healthLost(int damage, {bool isPenetrating = false}) =>
      max(0, damage - armorAgainst(isPenetrating: isPenetrating));

  @override
  bool operator ==(Object other) =>
      other is TargetStats &&
      other.defence == defence &&
      other.meleeDefence == meleeDefence &&
      other.armor == armor &&
      other.penetratingArmor == penetratingArmor;

  @override
  int get hashCode =>
      Object.hash(defence, meleeDefence, armor, penetratingArmor);

  @override
  String toString() =>
      'TargetStats($defence, +$meleeDefence melee, $armor, '
      '$penetratingArmor penetrating)';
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
    return TargetStats(
      defence: CharacterStatusService.defence(
        character,
        override: defenceOverride,
      ),
      meleeDefence: CombatEffectService.activeEffects(character)
          .fold(0, (sum, active) => sum + active.modifiers.meleeDefence),
      armor: CharacterStatusService.armor(character, override: armorOverride),
      penetratingArmor: ArmorPenaltyService.penetratingArmorRating(character),
    );
  }
}
