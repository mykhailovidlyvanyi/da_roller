//test/services/stunt_cost_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/stunts/stunt_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/strike_type.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/stunt_cost_service.dart';

import '../helpers/talents.dart';

void main() {
  MeleeWeapon melee(String id) =>
      EquipmentCatalog.meleeWeapons.firstWhere((w) => w.catalogId == id);
  Weapon ranged(String id) =>
      EquipmentCatalog.rangedWeapons.firstWhere((w) => w.catalogId == id);

  DiceRoll attack(Weapon weapon) => AttackRollService.createAttackRoll(
    weapon: weapon,
    attributes: const [],
    attributeLabel: '',
    focusLabel: '',
    weaponBonusLabel: '',
  );

  // The costs of an attack with [weapon], which is in the main hand.
  Map<String, int> costs(
    String talentId,
    TalentLevel level,
    Weapon weapon, {
    MeleeWeapon? offHand,
    bool hasShield = false,
    bool shieldActive = true,
    bool isMounted = false,
  }) {
    final character = Character(
      talents: talentUpTo(talentId, level),
      combat: CharacterCombat(shieldActive: shieldActive, isMounted: isMounted),
      inventory: CharacterInventory(
        meleeWeapons: [if (weapon is MeleeWeapon) weapon, ?offHand],
        shields: [
          if (hasShield)
            Shield(id: 'shield', name: 'Shield', defenseBonus: 1, cost: 0),
        ],
      ),
      equipment: CharacterEquipment(
        equippedMeleeWeaponId: weapon is MeleeWeapon ? weapon.id : null,
        equippedOffHandWeaponId: offHand?.id,
        equippedShieldId: hasShield ? 'shield' : null,
      ),
    );

    return StuntCostService.reductions(
      character: character,
      roll: attack(weapon),
    ).map((id, reduction) => MapEntry(id, reduction.cost));
  }

  const novice = TalentLevel.novice;
  const expert = TalentLevel.expert;
  const master = TalentLevel.master;

  test('Scouting Expert: Seize the Initiative with any weapon', () {
    final sword = melee('longsword');

    expect(costs('scouting', novice, sword), isEmpty);
    expect(costs('scouting', expert, sword), {'seize_the_initiative': 2});
  });

  test('Two-Handed Style Expert: Mighty Blow with a two-handed melee '
      'weapon', () {
    const id = 'two_handed_style';

    expect(costs(id, novice, melee('greatsword')), isEmpty);
    expect(costs(id, expert, melee('greatsword')), {'mighty_blow': 1});
    expect(costs(id, expert, melee('longsword')), isEmpty);
    expect(costs(id, expert, ranged('longbow')), isEmpty);
  });

  test('Dual Weapon Style Expert: Lightning Attack with two weapons', () {
    const id = 'dual_weapon_style';
    final sword = melee('longsword');
    final dagger = melee('dagger');

    expect(costs(id, novice, sword, offHand: dagger), isEmpty);
    expect(costs(id, expert, sword, offHand: dagger), {'lightning_attack': 2});
    expect(costs(id, expert, sword), isEmpty);
    expect(costs(id, expert, ranged('shortbow'), offHand: dagger), isEmpty);
  });

  test('Dual Weapon Style Expert: a cavalry lance in the off hand counts only '
      'while mounted', () {
    const id = 'dual_weapon_style';
    final sword = melee('longsword');
    final lance = melee('jousting_lance');

    expect(costs(id, expert, sword, offHand: lance), isEmpty);
    expect(costs(id, expert, sword, offHand: lance, isMounted: true), {
      'lightning_attack': 2,
    });
  });

  test('Polearm Style Master: the stunt depends on the weapon', () {
    const id = 'polearm_style';

    expect(costs(id, expert, melee('pike')), isEmpty);
    expect(costs(id, master, melee('pike')), {'pierce_armor': 1});
    expect(costs(id, master, melee('military_fork')), {'pierce_armor': 1});
    expect(costs(id, master, melee('spear')), isEmpty);
    expect(costs(id, master, melee('halberd')), {'knock_prone': 1});
    expect(costs(id, master, melee('glaive')), {'knock_prone': 1});
  });

  test('Polearm Style Master: a weapon of the player by its strike type', () {
    MeleeWeapon custom(StrikeType? strikeType) => MeleeWeapon(
      isTwoHanded: true,
      weaponGroup: WeaponGroup.polearms,
      strikeType: strikeType,
    );
    const id = 'polearm_style';

    expect(costs(id, master, custom(StrikeType.piercing)), {'pierce_armor': 1});
    expect(costs(id, master, custom(StrikeType.slashing)), {'knock_prone': 1});
    expect(costs(id, master, custom(null)), isEmpty);
  });

  test('Weapon and Shield Style Expert: Defensive Stance with a shield in '
      'use', () {
    const id = 'weapon_and_shield_style';
    final sword = melee('longsword');

    expect(costs(id, novice, sword, hasShield: true), isEmpty);
    expect(costs(id, expert, sword, hasShield: true), {'defensive_stance': 1});
    expect(costs(id, expert, sword), isEmpty);
    expect(
      costs(id, expert, sword, hasShield: true, shieldActive: false),
      isEmpty,
    );
  });

  test('Archery Style Master: Lightning Attack with a bow or a crossbow', () {
    const id = 'archery_style';

    expect(costs(id, expert, ranged('longbow')), isEmpty);
    expect(costs(id, master, ranged('longbow')), {'lightning_attack': 2});
    expect(costs(id, master, ranged('crossbow')), {'lightning_attack': 2});
    expect(costs(id, master, ranged('javelin')), isEmpty);
  });

  test('Unarmed Style Expert: Knock Prone with a fist or a gauntlet', () {
    const id = 'unarmed_style';

    expect(costs(id, novice, EquipmentCatalog.fist), isEmpty);
    for (final weapon in [
      EquipmentCatalog.fist,
      EquipmentCatalog.plateGauntlet,
      melee('gauntlet'),
      MeleeWeapon(name: 'Knuckles', weaponGroup: WeaponGroup.brawling),
    ]) {
      expect(costs(id, expert, weapon), {'knock_prone': 1});
    }
    expect(costs(id, expert, EquipmentCatalog.improvisedWeapon), isEmpty);
  });

  test('names the talent with the current rank of the character', () {
    final reduction = StuntCostService.reductions(
      character: Character(talents: talentUpTo('two_handed_style', master)),
      roll: attack(melee('maul')),
    )['mighty_blow']!;

    final source = reduction.sources.single as TalentStuntSource;
    expect(source.talentId, 'two_handed_style');
    expect(source.level, master);
  });

  group('class powers', () {
    Map<String, int> classCosts(String classId, int? level, Weapon weapon) =>
        StuntCostService.reductions(
          character: Character(
            level: level,
            info: CharacterInfo(characterClassId: classId),
          ),
          roll: attack(weapon),
        ).map((id, reduction) => MapEntry(id, reduction.cost));

    test('Warrior: Dual Strike from level 4 and Threaten from level 7', () {
      final sword = melee('longsword');

      expect(classCosts('warrior', null, sword), isEmpty);
      expect(classCosts('warrior', 3, sword), isEmpty);
      expect(classCosts('warrior', 4, sword), {'dual_strike': 3});
      expect(classCosts('warrior', 7, ranged('longbow')), {
        'dual_strike': 3,
        'threaten': 1,
      });
    });

    test('Rogue: Pierce Armor from level 2', () {
      expect(classCosts('rogue', 1, melee('dagger')), isEmpty);
      expect(classCosts('rogue', 2, melee('dagger')), {'pierce_armor': 1});
    });

    test('Mage: Lightning Attack from level 12 with an Arcane Lance', () {
      final lance = EquipmentCatalog.arcaneLance;

      expect(classCosts('mage', 11, lance), isEmpty);
      expect(classCosts('mage', 12, lance), {'lightning_attack': 2});
      expect(classCosts('mage', 12, melee('staff')), isEmpty);
    });

    test('a talent and a class power for one stunt do not add up', () {
      final reduction = StuntCostService.reductions(
        character: Character(
          level: 2,
          info: const CharacterInfo(characterClassId: 'rogue'),
          talents: talentUpTo('polearm_style', master),
        ),
        roll: attack(melee('pike')),
      )['pierce_armor']!;

      expect(reduction.cost, 1);
      expect(reduction.sources, [
        isA<TalentStuntSource>(),
        isA<ClassPowerStuntSource>()
            .having((source) => source.classId, 'classId', 'rogue')
            .having((source) => source.level, 'level', 2),
      ]);
    });
  });

  test('lowers no cost of a spellcasting roll', () {
    expect(
      StuntCostService.reductions(
        character: Character(talents: talentUpTo('scouting', expert)),
        roll: const DiceRoll(type: DiceRollType.spellcasting, diceCount: 3),
      ),
      isEmpty,
    );
  });

  test('every lowered cost is below the cost of its stunt', () {
    final reductions = {
      ...costs('scouting', expert, melee('longsword')),
      ...costs('two_handed_style', expert, melee('maul')),
      ...costs('polearm_style', master, melee('pike')),
      ...costs('polearm_style', master, melee('halberd')),
      ...costs('archery_style', master, ranged('longbow')),
    };

    for (final entry in reductions.entries) {
      final stunt = combatStunts.firstWhere((stunt) => stunt.id == entry.key);
      expect(entry.value, lessThan(stunt.cost));
    }
  });

  test('Telekinetic Weapons take 1 off Pierce Armor, down to 0', () {
    int? cost(
      Weapon weapon, {
      ActiveSpell spell = const ActiveSpell(spellId: 'telekinetic_weapons'),
      bool isRogue = false,
    }) => StuntCostService.reductions(
      character: Character(
        level: 2,
        info: CharacterInfo(characterClassId: isRogue ? 'rogue' : 'mage'),
        combat: CharacterCombat(spells: [spell]),
      ),
      roll: attack(weapon),
    )['pierce_armor']?.cost;

    expect(cost(melee('longsword')), 1);
    expect(cost(melee('longsword'), isRogue: true), 0);
    expect(cost(Character().unarmedWeapon), isNull);
    expect(cost(ranged('longbow')), isNull);
    expect(
      cost(
        melee('longsword'),
        spell: const ActiveSpell(spellId: 'telekinetic_weapons', onSelf: false),
      ),
      isNull,
    );
  });
}
