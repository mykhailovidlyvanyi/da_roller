//test/services/class_stunt_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/class_stunt_service.dart';

void main() {
  final dagger = EquipmentCatalog.meleeWeapons.firstWhere(
    (weapon) => weapon.catalogId == 'dagger',
  );
  final bow = EquipmentCatalog.rangedWeapons.firstWhere(
    (weapon) => weapon.catalogId == 'shortbow',
  );
  final lance = EquipmentCatalog.arcaneLance;

  Character hero(String classId, int? level) => Character(
    level: level,
    info: CharacterInfo(characterClassId: classId),
  );

  List<String> stuntIds(String classId, int? level, Weapon weapon) => [
    for (final own in ClassStuntService.stunts(
      character: hero(classId, level),
      roll: AttackRollService.createAttackRoll(
        weapon: weapon,
        attributes: const [],
        attributeLabel: '',
        focusLabel: '',
        weaponBonusLabel: '',
      ),
    ))
      own.stunt.id,
  ];

  test('Puncture: a rogue from level 15 with a melee attack', () {
    expect(stuntIds('rogue', 14, dagger), isEmpty);
    expect(stuntIds('rogue', 15, dagger), ['puncture']);
    expect(stuntIds('rogue', 15, bow), isEmpty);
    expect(stuntIds('warrior', 15, dagger), isEmpty);
  });

  test('Spell Lance: a mage from level 4 with an Arcane Lance', () {
    expect(stuntIds('mage', 3, lance), isEmpty);
    expect(stuntIds('mage', 4, lance), ['spell_lance']);
    expect(stuntIds('mage', 4, dagger), isEmpty);
  });

  test('gives nothing without a level or for a spellcasting roll', () {
    expect(stuntIds('mage', null, lance), isEmpty);
    expect(
      ClassStuntService.stunts(
        character: hero('mage', 20),
        roll: const DiceRoll(type: DiceRollType.spellcasting, diceCount: 3),
      ),
      isEmpty,
    );
  });
}
