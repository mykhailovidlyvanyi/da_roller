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
      armor: 4,
      penetratingArmor: 2,
    );

    test('adds the melee Defence against melee attacks only', () {
      expect(stats.defenceAgainst(isMelee: true), 13);
      expect(stats.defenceAgainst(isMelee: false), 12);
    });

    test('takes the armour off the damage, never below 0', () {
      expect(stats.healthLost(9), 5);
      expect(stats.healthLost(9, isPenetrating: true), 7);
      expect(stats.healthLost(3), 0);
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
