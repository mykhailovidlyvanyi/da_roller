//test/services/character_json_codec_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/models/character/character_language_source.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/character/home_county.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';
import 'package:da_roller/services/character_json_codec.dart';

// A level 2 Mage in play with a value other than the default in every
// field, so a field the codec loses changes the file.
Character _fullCharacter() {
  return Character(
    id: 'character-1',
    status: CharacterStatus.completed,
    creationStep: CharacterCreationStep.equipment,
    level: 2,
    unspentAdvances: 1,
    info: CharacterInfo(
      name: 'Merrill',
      backgroundId: 'apostate',
      homeCounty: HomeCounty.freeMarchesKirkwall,
      additionalBenefit: 'benefit',
      characterClassId: 'mage',
      backgroundBonusAttribute: 'Willpower +1',
      backgroundBonusFocus: 'willpower_self_discipline',
      backgroundCaste: 'caste',
      backgroundBonusLanguages: const ['trade_tongue', 'elven'],
      age: '30',
      gender: 'female',
      weight: '50',
      height: '160',
      appearance: 'Tattoos',
      experience: '1200',
      avatarBytes: Uint8List.fromList([1, 2, 3, 255]),
      race: 'elf',
      goals: 'Restore the mirror',
      relationships: 'Hawke - friend',
      isGreyWarden: true,
      isTranquil: true,
    ),
    attributes: [
      CharacterAttribute(
        name: 'MAGIC',
        baseValue: 3,
        bonuses: const {'background': 1, 'level_2': 1},
        customValue: -1,
        advanceProgress: 1,
        focuses: const [
          CharacterFocusAssignment(
            focusId: 'magic_spirit',
            source: CharacterFocusSource(
              type: CharacterFocusSourceType.level,
              id: 'level_2',
            ),
            isImproved: true,
          ),
        ],
      ),
      const CharacterAttribute(name: 'STRENGTH'),
    ],
    combat: CharacterCombat(
      shieldBonus: 2,
      shieldActive: true,
      armor: 3,
      armorPenalty: 1,
      maxHealth: 40,
      currentHealth: 25,
      maxMana: 22,
      currentMana: 7,
      bonusHealth: 4,
      bonusMana: 2,
      damageTaken: 9,
      includeArmor: false,
      isMounted: true,
    ),
    inventory: CharacterInventory(
      meleeWeapons: [
        MeleeWeapon(
          id: 'staff',
          catalogId: 'staff',
          name: 'Staff',
          attackBonus: 1,
          damageDice: 1,
          damageModifier: 1,
          details: 'Old',
          isTwoHanded: true,
          weaponGroup: WeaponGroup.staves,
          mainAttribute: WeaponAttribute.strength,
          minStrength: -1,
          cost: 150,
          isMageWeapon: true,
        ),
      ],
      rangedWeapons: [
        RangedWeapon(
          id: 'bow',
          name: 'My bow',
          attackBonus: 0,
          damageDice: 1,
          damageModifier: 3,
          shortRange: 16,
          longRange: 32,
          reload: ReloadAction.minorAction,
          ammunitionType: AmmunitionType.arrows,
          weaponGroup: WeaponGroup.bows,
          mainAttribute: WeaponAttribute.dexterity,
          cost: 900,
        ),
      ],
      ammunitionStorage: AmmunitionStorage(
        stacks: [
          AmmunitionStack(
            id: 'arrows',
            ammunition: const Ammunition(
              catalogId: 'arrows',
              name: 'Arrows',
              details: 'Sharp',
              type: AmmunitionType.arrows,
            ),
            quantity: 12,
            purchasedQuantity: 20,
          ),
        ],
      ),
      miscellaneousItems: [
        MiscellaneousItem(
          id: 'rope',
          catalogId: 'rope',
          name: 'Rope',
          quantity: 2,
          cost: 30,
          details: '10 m',
        ),
      ],
      armors: [
        Armor(
          id: 'robe',
          name: 'Robe',
          armorRating: 3,
          armorPenalty: 1,
          strain: 2,
          cost: 500,
          details: 'Light',
          isPlate: true,
        ),
      ],
      shields: [
        Shield(
          id: 'shield',
          catalogId: 'light_shield',
          name: 'Light shield',
          defenseBonus: 1,
          cost: 1000,
          details: 'Round',
        ),
      ],
    ),
    equipment: const CharacterEquipment(
      equippedMeleeWeaponId: 'staff',
      equippedRangedWeaponId: 'bow',
      equippedAmmunitionId: 'arrows',
      equippedArmorId: 'robe',
      equippedShieldId: 'shield',
    ),
    money: CharacterMoney(totalCopperCoins: 12345),
    classSelection: CharacterClassSelection(
      additionalWeaponGroups: const [WeaponGroup.lightBlades],
      powerSelections: const {
        'mage_initial_talent': ['knowledge'],
      },
    ),
    weaponProficiencies: const [WeaponGroup.staves, WeaponGroup.bows],
    languages: const [
      CharacterLanguage(
        languageId: 'elven',
        sources: [
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.race,
            id: 'elf',
          ),
        ],
      ),
    ],
    rollBackgroundBonuses: [
      CharacterRollBackgroundBonus.attribute(
        attribute: 'Magic',
        bonus: 1,
        diceResults: [1, 1],
      ),
      CharacterRollBackgroundBonus.focus(
        focusId: 'magic_arcane_lore',
        diceResults: [2, 3],
      ),
      CharacterRollBackgroundBonus.language(
        language: 'elven',
        diceResults: [4, 5],
      ),
      CharacterRollBackgroundBonus.weaponProficiency(
        weaponGroup: WeaponGroup.bows,
        fallbackFocusId: 'dexterity_bows',
        diceResults: [6, 6],
      ),
    ],
    talents: const [
      CharacterTalent(
        talentId: 'knowledge',
        level: TalentLevel.expert,
        source: CharacterTalentSource(
          type: CharacterTalentSourceType.levelUp,
          id: 'mage_level_2',
        ),
      ),
    ],
    spellIds: const ['stones_embrace', 'shelter'],
    startingMoneyRoll: 11,
    startingWeaponIds: const ['bow'],
    health: CharacterHealth.starting(
      baseHealth: 20,
      constitution: 1,
      roll: 4,
    ).addLevel(constitution: 2, roll: 5),
    mana: CharacterMana.starting(
      baseMana: 10,
      magic: 3,
      roll: 2,
    ).addLevel(magic: 4, roll: 6),
  );
}

void main() {
  const codec = CharacterJsonCodec();

  group('CharacterJsonCodec', () {
    test('reads back every field it writes', () {
      final file = codec.encode(_fullCharacter());

      expect(codec.encode(codec.decode(file)), file);
    });

    test('reads back the values of a character in play', () {
      final character = codec.decode(codec.encode(_fullCharacter()));

      expect(character.id, 'character-1');
      expect(character.status, CharacterStatus.completed);
      expect(character.info.name, 'Merrill');
      expect(character.info.homeCounty, HomeCounty.freeMarchesKirkwall);
      expect(character.info.avatarBytes, [1, 2, 3, 255]);
      expect(character.attributes.first.value, 4);
      expect(character.combat.currentHealth, 25);
      expect(character.combat.bonusMana, 2);
      expect(character.equippedMeleeWeapon.name, 'Staff');
      expect(character.equippedRangedWeapon?.name, 'My bow');
      expect(character.armorStrain, 2);
      expect(character.money.goldCoins, 1);
      expect(character.health?.maxHealth, 32);
      expect(character.mana?.maxMana, 25);
      expect(character.spellIds, ['stones_embrace', 'shelter']);
    });

    test('reads back a new character without any choices', () {
      final character = Character(creationStep: CharacterCreationStep.grimoire);

      final file = codec.encode(character);
      final decoded = codec.decode(file);

      expect(codec.encode(decoded), file);
      expect(decoded.status, CharacterStatus.draft);
      expect(decoded.level, isNull);
      expect(decoded.health, isNull);
      expect(decoded.mana, isNull);
      expect(decoded.info.avatarBytes, isNull);
      expect(decoded.creationStep, CharacterCreationStep.grimoire);
      expect(decoded.spellIds, isEmpty);
    });

    test('reads the bytes it writes', () {
      final character = _fullCharacter();

      final decoded = codec.decodeBytes(codec.encodeBytes(character));

      expect(codec.encode(decoded), codec.encode(character));
    });

    test('marks the file with the format and the version', () {
      final json = jsonDecode(codec.encode(Character())) as Map;

      expect(json['format'], CharacterJsonCodec.format);
      expect(json['version'], CharacterJsonCodec.version);
    });

    test('rejects text that is not JSON', () {
      expect(() => codec.decode('not json'), throwsFormatException);
    });

    test('rejects bytes that are not text', () {
      expect(
        () => codec.decodeBytes(Uint8List.fromList([0xff, 0xfe, 0xfd])),
        throwsFormatException,
      );
    });

    test('rejects JSON of another format', () {
      expect(
        () => codec.decode(jsonEncode({'name': 'Merrill'})),
        throwsFormatException,
      );
    });

    test('rejects a file of a newer version', () {
      final json = jsonDecode(codec.encode(Character())) as Map;
      json['version'] = CharacterJsonCodec.version + 1;

      expect(() => codec.decode(jsonEncode(json)), throwsFormatException);
    });

    test('rejects a damaged character', () {
      final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
      (json['character'] as Map)['level'] = 'two';

      expect(() => codec.decode(jsonEncode(json)), throwsFormatException);
    });

    test('rejects values the models do not allow', () {
      final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
      (json['character'] as Map)['level'] = Character.maxLevel + 1;

      expect(() => codec.decode(jsonEncode(json)), throwsFormatException);
    });

    test('rejects an unknown weapon group', () {
      final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
      (json['character'] as Map)['weaponProficiencies'] = ['lightsabers'];

      expect(() => codec.decode(jsonEncode(json)), throwsFormatException);
    });
  });
}
