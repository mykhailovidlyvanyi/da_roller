//test/services/hero_damage_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/services/hero_damage_service.dart';

void main() {
  Character bran() => Character(
    info: const CharacterInfo(name: 'Bran'),
    combat: CharacterCombat(maxHealth: 20, currentHealth: 20),
  );

  DamageDealt damage(int amount, {String id = 'd1', String? replacesId}) =>
      DamageDealt(
        id: id,
        target: const RollTarget(
          name: 'Bran',
          tokenId: 't-bran',
          characterId: 'bran',
        ),
        damage: amount,
        replacesId: replacesId,
      );

  test('takes the damage less the armour off the Health of the hero', () {
    final hero = bran();
    final armor = CharacterStatusService.armor(hero);

    final taken = HeroDamageService.apply(hero, damage(armor + 6));

    expect(taken.hero.combat.currentHealth, 14);
    expect(taken.hit, (healthLost: 6, healthBefore: 20));
    expect(taken.note.characterId, hero.id);
    expect(taken.note.before, 20);
    expect(taken.note.after, 14);
    expect(taken.note.armor, armor);
  });

  test('a reroll gives back what the first damage took', () {
    final hero = bran();
    final armor = CharacterStatusService.armor(hero);
    final first = HeroDamageService.apply(hero, damage(armor + 6));

    final reroll = HeroDamageService.apply(
      first.hero,
      damage(armor + 2, id: 'd2', replacesId: 'd1'),
      replaced: first.hit,
    );

    expect(reroll.hero.combat.currentHealth, 18);
    expect(reroll.note.before, 20);
    expect(reroll.note.after, 18);
  });
}
