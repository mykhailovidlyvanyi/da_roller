//test/services/healing_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/healing_service.dart';

void main() {
  Character bran(int health, {int bonus = 0}) => Character(
    info: const CharacterInfo(name: 'Bran'),
    attributes: [CharacterAttribute(name: 'CONSTITUTION', baseValue: 3)],
    combat: CharacterCombat(
      maxHealth: 30,
      currentHealth: health,
      bonusHealth: bonus,
    ),
  );

  HealthGiven given(int amount, {bool isRevival = false}) => HealthGiven(
    id: 'h1',
    target: const RollTarget(
      name: 'Bran',
      tokenId: 'bran',
      characterId: 'bran',
    ),
    amount: amount,
    targetAttribute: isRevival ? 'CONSTITUTION' : null,
    isForDying: isRevival,
  );

  test('gives Health and tells what it was before and after', () {
    final healed = HealingService.apply(bran(10), given(6))!;

    expect(healed.hero.combat.currentHealth, 16);
    expect(healed.healing, (gained: 6, healthBefore: 10));
    expect(healed.note.before, 10);
    expect(healed.note.healing, 6);
    expect(healed.note.after, 16);
    expect(healed.note.isFull, isFalse);
  });

  test('stops at the maximum and leaves the bonus Health as it is', () {
    final healed = HealingService.apply(bran(28, bonus: 4), given(5))!;

    expect(healed.hero.combat.currentHealth, 30);
    expect(healed.hero.combat.bonusHealth, 4);
    expect(healed.healing.gained, 2);
    expect((healed.note.before, healed.note.after), (32, 34));
    expect(healed.note.isFull, isTrue);
  });

  test('a reroll takes back only what the first one really added', () {
    final first = HealingService.apply(bran(28), given(5))!;
    final second = HealingService.apply(
      first.hero,
      given(1),
      replaced: first.healing,
    )!;

    expect(second.hero.combat.currentHealth, 29);
    expect(second.healing, (gained: 1, healthBefore: 28));
    expect((second.note.before, second.note.after), (28, 29));
  });

  test('a dying hero is dying no more', () {
    final hero = bran(0);
    hero.combat.dyingRoundsPassed = 2;

    final healed = HealingService.apply(hero, given(4))!;

    expect(healed.hero.combat.isDying, isFalse);
    expect(healed.hero.combat.currentHealth, 4);
    expect(healed.hero.combat.dyingRoundsPassed, 0);
  });

  test('what is for the dying adds their own attribute, and changes nobody '
      'else', () {
    final revived = HealingService.apply(bran(0), given(12, isRevival: true))!;
    expect(revived.hero.combat.currentHealth, 15);

    final hero = bran(1);
    expect(HealingService.apply(hero, given(12, isRevival: true)), isNull);
    expect(hero.combat.currentHealth, 1);
  });
}
