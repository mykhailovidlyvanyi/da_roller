//test/services/target_stats_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/services/target_stats_service.dart';

void main() {
  group('TargetStats', () {
    const stats = TargetStats(
      defence: 12,
      meleeDefence: 1,
      rangedDefence: 3,
      armor: 4,
      penetratingArmor: 2,
    );

    test('adds what counts against melee or ranged attacks only', () {
      expect(stats.defenceAgainst(isMelee: true), 13);
      expect(stats.defenceAgainst(isMelee: false), 15);
    });

    test('takes the armour off the damage, never below 0', () {
      expect(stats.healthLost(9), 5);
      expect(stats.healthLost(9, isPenetrating: true), 7);
      expect(stats.healthLost(3), 0);
    });

    test('takes the armour off the piercing part of the damage last', () {
      const armored = TargetStats(defence: 10, armor: 5);
      expect(armored.healthLost(10, penetrating: 2), 5);
      expect(armored.healthLost(4, penetrating: 2), 2);
      // Half of the armour of a master works against piercing damage too, but
      // no part of it twice.
      expect(stats.healthLost(10, penetrating: 2), 6);
      expect(stats.healthLost(5, penetrating: 4), 3);
      expect(stats.armorAgainst(10, penetrating: 2), 4);
    });

    test('takes no damage at all under Force Field', () {
      const shielded = TargetStats(
        defence: 10,
        armor: 0,
        isImmuneToDamage: true,
      );
      expect(shielded.healthLost(30, isPenetrating: true), 0);
      expect(shielded.armorAgainst(30), 30);
    });
  });

  group('TargetStatsService.ofNpc', () {
    test('takes the ratings of the stat block set by hand', () {
      final stats = TargetStatsService.ofNpc(
        Npc(defenseOverride: 15, armorRatingOverride: 5),
      );

      expect(stats.defence, 15);
      expect(stats.armor, 5);
    });

    test('works the rest out as the sheet does', () {
      final npc = Npc();
      final stats = TargetStatsService.ofNpc(npc);

      expect(stats.defence, CharacterStatusService.defence(npc.character));
      expect(stats.armor, CharacterStatusService.armor(npc.character));
      expect(stats.penetratingArmor, 0);
    });
  });
}
