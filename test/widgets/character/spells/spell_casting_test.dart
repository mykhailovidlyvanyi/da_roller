// test/widgets/character/spells/spell_casting_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';

void main() {
  SpellCasting casting({
    int mana = 30,
    CharacterCombat? combat,
    int armorStrain = 0,
    bool countsActions = true,
    Map<String, int> steps = const {},
  }) => SpellCasting(
    attributes: [CharacterAttribute(name: 'MAGIC', baseValue: 3)],
    combat: combat ?? CharacterCombat(maxMana: 30, currentMana: mana),
    armorStrain: armorStrain,
    countsActions: countsActions,
    steps: steps,
    onStepChanged: (_, _) {},
    onCast: (_, {target}) {},
    onRollEffect: (_) {},
  );

  final lightning = findSpellById('lightning')!;
  final rockArmor = findSpellById('rock_armor')!;
  final frostWeapons = findSpellById('frost_weapons')!;

  test('the cost adds the power step and the armour strain', () {
    final strong = casting(armorStrain: 2, steps: {'frost_weapons': 2});

    expect(strong.costOf(frostWeapons), 6 + 3 + 3 + 2);
  });

  test('a spell is blocked when its step costs more than the Mana left', () {
    expect(casting(mana: 8).blockOf(frostWeapons), isNull);
    expect(
      casting(mana: 8, steps: {'frost_weapons': 1}).blockOf(frostWeapons),
      ActionBlock.notEnoughMana,
    );
  });

  test('a spell grows up to the limit of the rulebook or of the Mana', () {
    expect(casting(steps: {'rock_armor': 4}).canStrengthen(rockArmor), isTrue);
    expect(casting(steps: {'rock_armor': 5}).canStrengthen(rockArmor), isFalse);
    expect(casting(mana: 9).canStrengthen(frostWeapons), isTrue);
    expect(
      casting(mana: 9, armorStrain: 1).canStrengthen(frostWeapons),
      isFalse,
    );
  });

  test('only a spell of a major action takes it, and only from a hero', () {
    expect(casting().takesMajorAction(lightning), isTrue);
    expect(casting().takesMajorAction(rockArmor), isFalse);
    expect(casting(countsActions: false).takesMajorAction(lightning), isFalse);
  });

  test('a used action is told but does not block the spell', () {
    final used = casting(
      combat: CharacterCombat(
        maxMana: 30,
        currentMana: 30,
        majorActionsUsed: 1,
      ),
    );

    expect(used.isActionUsed(lightning), isTrue);
    expect(used.blockOf(lightning), isNull);
    expect(used.isActionUsed(rockArmor), isFalse);
  });

  test('a dying mage can neither cast nor roll the damage', () {
    final dying = casting(
      combat: CharacterCombat(
        maxHealth: 30,
        currentHealth: 0,
        maxMana: 30,
        currentMana: 30,
      ),
    );

    expect(dying.blockOf(lightning), ActionBlock.dying);
    expect(dying.canRollEffect, isFalse);
  });
}
