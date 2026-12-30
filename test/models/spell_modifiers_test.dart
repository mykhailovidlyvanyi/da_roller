//test/models/spell_modifiers_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/spells/spell_modifiers.dart';

void main() {
  test('modifiers are equal when all they change is the same', () {
    // Made anew, as each look at the map does.
    SpellModifiers make({int attack = 2, int strength = 1}) => SpellModifiers(
      attack: attack,
      attributes: {'STRENGTH': strength, 'MAGIC': 1},
      restriction: SpellRestriction.noRun,
    );
    expect(make(), make());
    expect(make().hashCode, make().hashCode);

    expect(make(attack: -2), isNot(make()));
    expect(make(strength: -1), isNot(make()));
  });

  test('modifiers with a difference in any one field are not equal', () {
    const all = [
      SpellModifiers(),
      SpellModifiers(defence: 1),
      SpellModifiers(shieldDefence: 1),
      SpellModifiers(rangedDefence: 1),
      SpellModifiers(armor: 1),
      SpellModifiers(speed: 1),
      SpellModifiers(attack: 1),
      SpellModifiers(meleeAttack: 1),
      SpellModifiers(rangedAttack: 1),
      SpellModifiers(spellcasting: 1),
      SpellModifiers(damage: 1),
      SpellModifiers(meleeDamage: 1),
      SpellModifiers(penetratingMeleeDamage: 1),
      SpellModifiers(meleeDamageDice: 1),
      SpellModifiers(primalDamage: 1),
      SpellModifiers(spellpower: 1),
      SpellModifiers(castingCost: 1),
      SpellModifiers(stuntPoints: 1),
      SpellModifiers(pierceArmorDiscount: 1),
      SpellModifiers(tests: 1),
      SpellModifiers(testsAgainstSpellpower: 1),
      SpellModifiers(willpowerTests: 1),
      SpellModifiers(attributes: {'MAGIC': 1}),
      SpellModifiers(lightningAttackCost: 1),
      SpellModifiers(restriction: SpellRestriction.noRun),
      SpellModifiers(isImmuneToDamage: true),
      SpellModifiers(setDefence: 1),
      SpellModifiers(setSpeed: 1),
      SpellModifiers(losesDexterityToDefence: true),
      SpellModifiers(losesDexterityToSpeed: true),
      SpellModifiers(speedCutPercent: 1),
      SpellModifiers(blocksHealing: true),
      SpellModifiers(blocksStuntPoints: true),
      SpellModifiers(blocksCasting: true),
      SpellModifiers(attackAgainst: 1),
      SpellModifiers(damageAgainst: 1),
      SpellModifiers(stuntPointsAgainst: 1),
    ];
    expect(all.toSet(), hasLength(all.length));
  });
}
