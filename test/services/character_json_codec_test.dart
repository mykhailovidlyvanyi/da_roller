//test/services/character_json_codec_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/combat_stat.dart';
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
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
import 'package:da_roller/models/character/home_county.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/armor_type.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/strike_type.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';
import 'package:da_roller/services/character_json_codec.dart';

import '../helpers/weapon_proficiencies.dart';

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
      notes: 'Owes Varric 5 silver',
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
      shieldActive: false,
      maxHealth: 40,
      currentHealth: 25,
      maxMana: 22,
      currentMana: 7,
      bonusHealth: 4,
      bonusMana: 2,
      damageTaken: 9,
      includeArmor: false,
      penetratingDamage: true,
      isMounted: true,
      effects: const [
        CombatEffect(
          CombatEffectKind.guardUp,
          amount: 2,
          isFromEarlierTurn: true,
        ),
      ],
      spells: const [
        ActiveSpell(
          spellId: 'haste',
          step: 1,
          onSelf: false,
          roundsLeft: 2,
          upkeep: 10,
          extensionsLeft: 3,
        ),
        ActiveSpell(
          spellId: 'heroic_aura',
          endsWithEncounter: true,
          isOfMinutes: true,
          castId: 'cast',
          isOnMap: true,
        ),
      ],
      isInEncounter: true,
      majorActionsUsed: 1,
      minorActionsUsed: 1,
      hasHalfMoveLeft: true,
      metersLeft: 6,
      runMetersLeft: 2,
      metersPaid: 10,
      runMetersPaid: 4,
      canMoveBecomeRun: true,
      unloadedWeaponIds: const {'bow'},
      customValues: const {CombatStat.speed: 2, CombatStat.armorRating: -1},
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
          strikeType: StrikeType.slashing,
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
        RangedWeapon(
          id: 'javelin',
          name: 'Javelin',
          shortRange: 8,
          longRange: 16,
          reload: ReloadAction.minorAction,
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
          type: ArmorType.plate,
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
      equippedOffHandWeaponId: 'off_hand',
      equippedShieldId: 'shield',
      isBowInHands: true,
    ),
    money: CharacterMoney(totalCopperCoins: 12345),
    classSelection: CharacterClassSelection(
      additionalWeaponGroups: const [WeaponGroup.lightBlades],
      powerSelections: const {
        'mage_initial_talent': ['knowledge'],
      },
    ),
    weaponProficiencies: proficienciesOf([
      WeaponGroup.staves,
      WeaponGroup.bows,
    ]),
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
    talentFocusIds: const {
      'knowledge': ['cunning_cultural_lore', 'cunning_arcane_lore'],
    },
    spellIds: const ['stones_embrace', 'shelter'],
    favoriteStuntIds: const ['mighty_blow', 'fast_casting'],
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
      expect(character.combat.shieldActive, isFalse);
      expect(character.combat.penetratingDamage, isTrue);
      expect(character.combat.effects.single.kind, CombatEffectKind.guardUp);
      expect(character.combat.effects.single.amount, 2);
      expect(character.combat.effects.single.isFromEarlierTurn, isTrue);
      final [haste, aura] = character.combat.spells;
      expect(
        (aura.castId, aura.isOnMap, aura.isOfMinutes),
        ('cast', true, true),
      );
      expect(
        (haste.castId, haste.isOnMap, haste.isOfMinutes),
        (null, false, false),
      );
      expect((haste.spellId, haste.step, haste.onSelf), ('haste', 1, false));
      expect(
        (haste.roundsLeft, haste.upkeep, haste.extensionsLeft),
        (2, 10, 3),
      );
      expect((aura.roundsLeft, aura.endsWithEncounter), (null, true));
      expect(character.combat.isInEncounter, isTrue);
      expect(character.combat.majorActionsUsed, 1);
      expect(character.combat.minorActionsUsed, 1);
      expect(character.combat.hasHalfMoveLeft, isTrue);
      expect(character.combat.metersLeft, 6);
      expect(character.combat.runMetersLeft, 2);
      expect(character.combat.metersPaid, 10);
      expect(character.combat.runMetersPaid, 4);
      expect(character.combat.canMoveBecomeRun, isTrue);
      expect(character.combat.unloadedWeaponIds, {'bow'});
      expect(character.equippedMeleeWeapon.name, 'Staff');
      expect(character.rangedWeaponInHands?.name, 'My bow');
      expect(character.armorStrain, 2);
      expect(character.money.goldCoins, 1);
      expect(character.health?.maxHealth, 32);
      expect(character.mana?.maxMana, 25);
      expect(character.spellIds, ['stones_embrace', 'shelter']);
    });

    group('a file from before the bow got a slot of its own', () {
      Character read({required String? meleeId, required String rangedId}) {
        final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
        ((json['character'] as Map)['equipment'] as Map)
          ..remove('bowInHands')
          ..remove('thrownWeaponId')
          ..['meleeWeaponId'] = meleeId
          ..['rangedWeaponId'] = rangedId;

        return codec.decode(jsonEncode(json));
      }

      test('a thrown weapon goes to the main hand when it is free', () {
        final thrower = read(meleeId: null, rangedId: 'javelin').equipment;
        expect(thrower.equippedThrownWeaponId, 'javelin');
        expect(thrower.equippedRangedWeaponId, isNull);

        final fighter = read(meleeId: 'staff', rangedId: 'javelin').equipment;
        expect(fighter.equippedMeleeWeaponId, 'staff');
        expect(fighter.equippedThrownWeaponId, isNull);
        expect(fighter.equippedRangedWeaponId, isNull);
      });

      test('a bow is drawn when the main hand is free', () {
        expect(read(meleeId: null, rangedId: 'bow').isBowInHands, isTrue);

        final fighter = read(meleeId: 'staff', rangedId: 'bow');
        expect(fighter.isBowInHands, isFalse);
        expect(fighter.equippedBow?.id, 'bow');
      });
    });

    test('reads back a prone character', () {
      final hero = Character(combat: CharacterCombat(isProne: true));

      expect(codec.decode(codec.encode(hero)).combat.isProne, isTrue);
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

    test('keeps the source of every weapon proficiency', () {
      final character = Character(
        weaponProficiencies: const [
          CharacterWeaponProficiency(
            group: WeaponGroup.axes,
            source: CharacterWeaponProficiencySource(
              type: CharacterWeaponProficiencySourceType.classPower,
              id: 'warrior_level_4_weapon_group',
            ),
          ),
        ],
      );

      expect(
        codec.decode(codec.encode(character)).weaponProficiencies,
        character.weaponProficiencies,
      );
    });

    // Version 1 kept only the weapon groups. Their sources come from the
    // class and the Background rolls of the file; focuses and languages
    // kept their sources already.
    test('gives sources to the weapon groups of a version 1 draft', () {
      final json = jsonDecode(
        codec.encode(Character(creationStep: CharacterCreationStep.grimoire)),
      ) as Map<String, dynamic>;
      json['version'] = 1;
      final character = json['character'] as Map<String, dynamic>;

      (character['info'] as Map<String, dynamic>)
        ..['race'] = 'elf'
        ..['backgroundId'] = 'apostate'
        ..['characterClassId'] = 'mage';
      character['weaponProficiencies'] = ['brawling', 'staves', 'bows', 'axes'];
      character['rollBackgroundBonuses'] = [
        {
          'type': 'language',
          'attribute': null,
          'attributeBonus': null,
          'focusId': null,
          'language': 'elven',
          'weaponGroup': null,
          'fallbackFocusId': null,
          'diceResults': [1, 2],
        },
        {
          'type': 'weaponProficiency',
          'attribute': null,
          'attributeBonus': null,
          'focusId': null,
          'language': null,
          'weaponGroup': 'bows',
          'fallbackFocusId': null,
          'diceResults': [6, 6],
        },
      ];

      final decoded = codec.decode(jsonEncode(json));

      CharacterWeaponProficiency proficiency(
        WeaponGroup group,
        CharacterWeaponProficiencySourceType type,
        String id,
      ) {
        return CharacterWeaponProficiency(
          group: group,
          source: CharacterWeaponProficiencySource(type: type, id: id),
        );
      }

      expect(decoded.weaponProficiencies, [
        proficiency(
          WeaponGroup.brawling,
          CharacterWeaponProficiencySourceType.characterClass,
          'mage',
        ),
        proficiency(
          WeaponGroup.staves,
          CharacterWeaponProficiencySourceType.characterClass,
          'mage',
        ),
        proficiency(
          WeaponGroup.bows,
          CharacterWeaponProficiencySourceType.backgroundRoll,
          'background_roll_2',
        ),
        // Neither the class nor a roll gives it.
        proficiency(
          WeaponGroup.axes,
          CharacterWeaponProficiencySourceType.other,
          '',
        ),
      ]);
    });

    // Heroes exported before the stars of the stunts table must still open,
    // with everything else they have. Version 1 files are covered too.
    for (final version in [1, 2]) {
      test('reads a version $version hero saved without favourite stunts', () {
        final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
        final hero = json['character'] as Map;
        json['version'] = version;
        hero.remove('favoriteStuntIds');
        if (version == 1) hero['weaponProficiencies'] = ['staves', 'bows'];

        final character = codec.decode(jsonEncode(json));

        expect(character.favoriteStuntIds, isEmpty);
        expect(character.info.name, 'Merrill');
        expect(character.weaponGroups, [WeaponGroup.staves, WeaponGroup.bows]);

        // Everything the old file held comes out the same.
        final again = jsonDecode(codec.encode(character)) as Map;
        final read = again['character'] as Map;
        expect(read.remove('favoriteStuntIds'), isEmpty);
        read.remove('weaponProficiencies');
        hero.remove('weaponProficiencies');
        expect(read, hero);
      });
    }

    test('reads back the notes', () {
      final character = codec.decode(codec.encode(_fullCharacter()));

      expect(character.info.notes, 'Owes Varric 5 silver');
    });

    test('reads a file saved without notes', () {
      final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
      ((json['character'] as Map)['info'] as Map).remove('notes');

      expect(codec.decode(jsonEncode(json)).info.notes, isEmpty);
    });

    test('counts the shield in a file saved before the shield toggle', () {
      final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
      final combat = (json['character'] as Map)['combat'] as Map;
      combat.remove('shieldInUse');
      combat['shieldActive'] = false;

      expect(codec.decode(jsonEncode(json)).combat.shieldActive, isTrue);
    });

    test('reads the strike type of a file saved before strike types', () {
      final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
      final weapons =
          ((json['character'] as Map)['inventory'] as Map)['meleeWeapons']
              as List;
      final weapon = weapons.first as Map;

      StrikeType? readType() => codec
          .decode(jsonEncode(json))
          .inventory
          .meleeWeapons
          .first
          .strikeType;

      expect(readType(), StrikeType.slashing);

      weapon.remove('strikeType');
      weapon['catalogId'] = 'pike';
      expect(readType(), StrikeType.piercing);

      weapon['catalogId'] = null;
      expect(readType(), isNull);
    });

    test('reads the armour type of a file saved before armour types', () {
      final json = jsonDecode(codec.encode(_fullCharacter())) as Map;
      final armors =
          ((json['character'] as Map)['inventory'] as Map)['armors'] as List;
      final robe = armors.single as Map;
      robe.remove('type');

      ArmorType readType() =>
          codec.decode(jsonEncode(json)).inventory.armors.single.type;

      robe['isPlate'] = true;
      expect(readType(), ArmorType.plate);

      // Armour from the catalog takes the type of its entry.
      robe['isPlate'] = false;
      robe['catalogId'] = 'heavy_leather_armour';
      expect(readType(), ArmorType.leather);

      // Armour the player made counts as mail.
      robe['catalogId'] = null;
      expect(readType(), ArmorType.mail);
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
      (json['character'] as Map)['weaponProficiencies'] = [
        {
          'group': 'lightsabers',
          'source': {'type': 'other', 'id': ''},
        },
      ];

      expect(() => codec.decode(jsonEncode(json)), throwsFormatException);
    });
  });
}
