//test/services/mounted_combat_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/mounted_combat_service.dart';

void main() {
  List<CharacterTalent> talent(String id, TalentLevel level) => [
    for (final rank in TalentLevel.values.take(level.index + 1))
      CharacterTalent(
        talentId: id,
        level: rank,
        source: const CharacterTalentSource(
          type: CharacterTalentSourceType.other,
          id: 'test',
        ),
      ),
  ];

  group('damageBonus', () {
    int bonus(TalentLevel level, {bool isMounted = true}) =>
        MountedCombatService.damageBonus(
          isMounted: isMounted,
          talents: talent('mounted_combat_style', level),
        );

    test('Mounted Combat Style from Expert adds +1 while mounted', () {
      expect(bonus(TalentLevel.novice), 0);
      expect(bonus(TalentLevel.expert), 1);
      expect(bonus(TalentLevel.master), 1);
    });

    test('adds nothing on foot', () {
      expect(bonus(TalentLevel.master, isMounted: false), 0);
    });
  });

  group('defenceBonus', () {
    int bonus(TalentLevel level, {bool isMounted = true}) =>
        MountedCombatService.defenceBonus(
          isMounted: isMounted,
          talents: talent('riding', level),
        );

    test('Riding Master adds +1 while mounted', () {
      expect(bonus(TalentLevel.expert), 0);
      expect(bonus(TalentLevel.master), 1);
    });

    test('adds nothing on foot', () {
      expect(bonus(TalentLevel.master, isMounted: false), 0);
    });
  });
}
