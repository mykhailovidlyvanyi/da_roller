//test/services/own_bonus_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/dice_roll_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';

void main() {
  Weapon melee(String name) => CharacterEquipmentService.createMeleeWeapon(
    EquipmentCatalog.meleeWeapons.firstWhere((w) => w.name == name),
  );
  Weapon ranged(String name) => CharacterEquipmentService.createRangedWeapon(
    EquipmentCatalog.rangedWeapons.firstWhere((w) => w.name == name),
  );

  Character character({
    String classId = 'warrior',
    int level = 20,
    int cunning = 0,
    List<CharacterFocusAssignment> strengthFocuses = const [],
    (String, TalentLevel)? talent,
    Map<String, List<String>> powers = const {},
    List<ActiveSpell> spells = const [],
  }) => Character(
    level: level,
    info: CharacterInfo(characterClassId: classId),
    classSelection: CharacterClassSelection(powerSelections: powers),
    attributes: [
      CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 2,
        focuses: strengthFocuses,
      ),
      CharacterAttribute(name: 'CUNNING', baseValue: cunning),
      const CharacterAttribute(name: 'MAGIC', baseValue: 3),
    ],
    talents: [
      if (talent case (final id, final level))
        CharacterTalent(
          talentId: id,
          level: level,
          source: const CharacterTalentSource(
            type: CharacterTalentSourceType.other,
            id: 'test',
          ),
        ),
    ],
    combat: CharacterCombat(spells: spells),
  );

  int sum(List<OwnBonus> bonuses) =>
      bonuses.fold(0, (sum, bonus) => sum + bonus.bonus);

  test('Thrown Weapon Style adds to thrown weapons only', () {
    final thrower = character(
      talent: (OwnBonusService.thrownWeaponStyleId, TalentLevel.novice),
    );

    int bonus(Character character, Weapon weapon) =>
        sum(OwnBonusService.attackBonuses(character, weapon));
    expect(bonus(thrower, ranged('Javelin')), 1);
    expect(bonus(thrower, ranged('Longbow')), 0);
    expect(bonus(thrower, melee('Longsword')), 0);
    expect(bonus(character(), ranged('Javelin')), 0);
  });

  test('Veteran adds the focus of the weapon to the damage', () {
    final focus = CharacterFocusAssignment.manual('strength_heavy_blades');
    int bonus(int level, String weapon) => sum(
      OwnBonusService.damageBonuses(
        character(level: level, strengthFocuses: [focus]),
        melee(weapon),
      ),
    );

    expect(bonus(20, 'Longsword'), focus.bonus);
    expect(bonus(20, 'Battleaxe'), 0);
    expect(bonus(1, 'Longsword'), 0);
  });

  test('Lethality adds Cunning to ranged damage, but never lowers it', () {
    int bonus(int cunning, Weapon weapon) => sum(
      OwnBonusService.damageBonuses(
        character(classId: 'rogue', cunning: cunning),
        weapon,
      ),
    );

    expect(bonus(3, ranged('Longbow')), 3);
    expect(bonus(3, melee('Longsword')), 0);
    expect(bonus(-1, ranged('Longbow')), 0);
  });

  test('the talents of magic lower the cost of their school and protect', () {
    Character mage(TalentLevel level) => character(
      classId: 'mage',
      level: 1,
      talent: (OwnBonusService.creationMagicId, level),
    );

    expect(OwnBonusService.cheaperSchools(mage(TalentLevel.novice)), isEmpty);
    expect(OwnBonusService.cheaperSchools(mage(TalentLevel.expert)), {
      SpellSchool.creation,
    });
    expect(OwnBonusService.defenceBonus(mage(TalentLevel.expert).talents), 0);
    expect(OwnBonusService.defenceBonus(mage(TalentLevel.master).talents), 1);
  });

  test('the typed cost of a custom spell stays as it is', () {
    int discount(Spell spell) =>
        OwnBonusService.manaDiscount(spell, 0, {SpellSchool.primal});

    expect(discount(findSpellById('lightning')!), 1);
    expect(
      discount(
        const Spell(
          id: 'custom_spark',
          customName: 'Spark',
          school: SpellSchool.primal,
          type: SpellType.attack,
          manaCost: 6,
          castingTime: SpellCastingTime.majorAction,
          targetNumber: 10,
        ),
      ),
      0,
    );
  });

  group('stunt points', () {
    int? points(
      Character character,
      DiceRollType type, {
      List<int> dice = const [4, 4, 5],
    }) {
      final roll = DiceRoll(type: type, diceCount: 3);

      return DiceRollService()
          .createResult(
            roll: roll.withStuntPoints(
              OwnBonusService.stuntPoints(
                character,
                roll,
                powerName: (id) => id,
                spellName: (spell) => spell.id,
              ),
            ),
            diceResults: dice,
          )
          .stuntCount;
    }

    Character epic(String stuntType, {int level = 20}) => character(
      classId: 'mage',
      level: level,
      powers: {
        'mage_epic_mage': [stuntType],
      },
    );

    test('an epic power adds to the chosen type only', () {
      expect(points(epic('combat'), DiceRollType.attack), 6);
      expect(points(epic('combat'), DiceRollType.spellcasting), 5);
      expect(points(epic('spell'), DiceRollType.spellcasting), 6);
      expect(points(epic('combat', level: 19), DiceRollType.attack), 5);
    });

    test('Spell Might adds 2, but not to a roll without doubles', () {
      final mage = character(
        classId: 'mage',
        level: 1,
        spells: const [ActiveSpell(spellId: 'spell_might')],
      );

      expect(points(mage, DiceRollType.attack), 7);
      expect(points(mage, DiceRollType.spellcasting), 7);
      expect(points(mage, DiceRollType.attack, dice: [1, 2, 3]), isNull);
      expect(points(mage, DiceRollType.attribute), isNull);
    });
  });
}
