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
    expect(taken.hit, (healthLost: 6, bonusLost: 0, healthBefore: 20));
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

  test('a reroll gives back no more than the hero had to lose', () {
    final hero = bran()..combat.currentHealth = 5;
    final armor = CharacterStatusService.armor(hero);
    final first = HeroDamageService.apply(hero, damage(armor + 12));
    expect(first.hero.combat.currentHealth, 0);

    final reroll = HeroDamageService.apply(
      first.hero,
      damage(armor + 2, id: 'd2', replacesId: 'd1'),
      replaced: first.hit,
    );

    expect(reroll.hero.combat.currentHealth, 3);
    expect(reroll.hit, (healthLost: 2, bonusLost: 0, healthBefore: 5));
    expect(reroll.note.before, 5);
    expect(reroll.note.after, 3);
  });

  test('a reroll gives the bonus Health back last', () {
    final hero = bran()
      ..combat.currentHealth = 5
      ..combat.bonusHealth = 5;
    final armor = CharacterStatusService.armor(hero);
    (int, int) healthOf(Character hero) =>
        (hero.combat.currentHealth, hero.combat.bonusHealth);

    final first = HeroDamageService.apply(hero, damage(armor + 20));
    expect(healthOf(first.hero), (0, 0));

    final second = HeroDamageService.apply(
      first.hero,
      damage(armor + 2, id: 'd2', replacesId: 'd1'),
      replaced: first.hit,
    );
    expect(healthOf(second.hero), (5, 3));
    expect(second.hit, (healthLost: 2, bonusLost: 2, healthBefore: 10));

    final third = HeroDamageService.apply(
      second.hero,
      damage(armor + 7, id: 'd3', replacesId: 'd2'),
      replaced: second.hit,
    );
    expect(healthOf(third.hero), (3, 0));
    expect(third.hit, (healthLost: 7, bonusLost: 5, healthBefore: 10));
  });
}
