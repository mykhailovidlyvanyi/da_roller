//lib/models/character/character.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';

import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';

const _uuid = Uuid();

enum CharacterStatus { draft, completed }

class Character {
  final String id;
  final CharacterStatus status;
  final CharacterCreationStep? creationStep;

  final CharacterInfo info;

  // Level of the character, from 1 to maxLevel. Null while the character
  // is being created: it gets level 1 when the creation is completed.
  final int? level;

  // Attribute advances gained at level up and not spent yet. Raising an
  // attribute can cost more than one advance, so the player may keep them.
  final int unspentAdvances;
  final List<CharacterAttribute> attributes;
  final CharacterCombat combat;
  final CharacterInventory inventory;
  final CharacterEquipment equipment;
  final CharacterMoney money;
  final CharacterClassSelection classSelection;
  // Weapon groups the character is trained in, each with its source.
  final List<CharacterWeaponProficiency> weaponProficiencies;
  final List<CharacterLanguage> languages;
  final List<CharacterRollBackgroundBonus> rollBackgroundBonuses;

  // Each entry represents one acquired talent level.
  final List<CharacterTalent> talents;

  // Ids of the spells in the mage's grimoire, in the order they were added.
  // Empty for characters who know no spells.
  final List<String> spellIds;

  // Ids of the stunts marked with a star in the stunts table. Empty in files
  // exported before the stars.
  final List<String> favoriteStuntIds;

  // The 3d6 total rolled for starting money, or null before the roll.
  // Kept apart from money: the balance can drop to 0 after purchases,
  // but the roll stays done.
  final int? startingMoneyRoll;

  // Ids of the inventory weapons chosen for free on the Equipment step.
  // Weapons the class always gets, such as the Mage's Staff, are not here.
  final List<String> startingWeaponIds;

  // Every part of maximum Health: the class base value and what each
  // level added. Null until starting Health is rolled on the Class step.
  // combat.maxHealth holds the total used in play.
  final CharacterHealth? health;

  // Every part of maximum Mana: the class base value and what each level
  // added. Null for classes without Mana and until starting Mana is rolled
  // on the Class step. combat.maxMana holds the total used in play.
  final CharacterMana? mana;

  Character({
    String? id,
    this.status = CharacterStatus.draft,
    this.creationStep,
    CharacterInfo? info,
    this.level,
    this.unspentAdvances = 0,
    List<CharacterAttribute>? attributes,
    CharacterCombat? combat,
    CharacterInventory? inventory,
    CharacterEquipment? equipment,
    CharacterMoney? money,
    CharacterClassSelection? classSelection,
    List<CharacterWeaponProficiency>? weaponProficiencies,
    List<CharacterLanguage>? languages,
    List<CharacterRollBackgroundBonus>? rollBackgroundBonuses,
    List<CharacterTalent>? talents,
    List<String>? spellIds,
    List<String>? favoriteStuntIds,
    this.startingMoneyRoll,
    List<String>? startingWeaponIds,
    this.health,
    this.mana,
  }) : id = id ?? _uuid.v4(),
       info = info ?? const CharacterInfo(),
       attributes = attributes ?? _defaultAttributes(),
       combat = combat ?? CharacterCombat(),
       inventory = inventory ?? CharacterInventory(),
       equipment = equipment ?? const CharacterEquipment(),
       money = money ?? CharacterMoney(),
       classSelection = classSelection ?? CharacterClassSelection(),
       weaponProficiencies = List.unmodifiable(weaponProficiencies ?? const []),
       languages = List.unmodifiable(languages ?? const []),
       talents = List.unmodifiable(talents ?? const []),
       spellIds = List.unmodifiable(spellIds ?? const []),
       favoriteStuntIds = List.unmodifiable(favoriteStuntIds ?? const []),
       startingWeaponIds = List.unmodifiable(startingWeaponIds ?? const []),
       rollBackgroundBonuses = List.unmodifiable(
         rollBackgroundBonuses ?? const [],
       ) {
    final level = this.level;

    if (level != null && (level < 1 || level > maxLevel)) {
      throw ArgumentError('The level must be between 1 and $maxLevel.');
    }

    if (unspentAdvances < 0) {
      throw ArgumentError('Unspent advances cannot be negative.');
    }

    final roll = startingMoneyRoll;

    if (roll != null && (roll < 3 || roll > 18)) {
      throw ArgumentError('The starting money roll must be between 3 and 18.');
    }
  }

  static const int maxLevel = 20;

  static List<CharacterAttribute> _defaultAttributes() {
    return [
      'COMMUNICATION',
      'CONSTITUTION',
      'CUNNING',
      'DEXTERITY',
      'MAGIC',
      'PERCEPTION',
      'STRENGTH',
      'WILLPOWER',
    ].map((name) => CharacterAttribute(name: name)).toList();
  }

  /// The equipped armour, or null without one.
  Armor? get equippedArmor {
    final id = equipment.equippedArmorId;

    for (final armor in inventory.armors) {
      if (armor.id == id) return armor;
    }
    return null;
  }

  /// Whether the equipped armour is plate.
  bool get isWearingPlateArmor => equippedArmor?.isPlate ?? false;

  /// Strain of the equipped armour: extra Mana for each spell. 0 without
  /// armour.
  int get armorStrain => equippedArmor?.strain ?? 0;

  /// The equipped shield, or null without one.
  Shield? get equippedShield {
    final id = equipment.equippedShieldId;

    for (final shield in inventory.shields) {
      if (shield.id == id) return shield;
    }
    return null;
  }

  /// The weapon the character hits with when no melee weapon is equipped:
  /// the Gauntlet while wearing plate armour, otherwise the Fist, which
  /// deals more damage with the Unarmed Style talent of any level.
  MeleeWeapon get unarmedWeapon {
    if (isWearingPlateArmor) return EquipmentCatalog.plateGauntlet;

    return talents.any((talent) => talent.talentId == 'unarmed_style')
        ? EquipmentCatalog.unarmedStyleFist
        : EquipmentCatalog.fist;
  }

  /// The melee weapon the character fights with: the equipped one from the
  /// inventory, or [unarmedWeapon] when none is equipped.
  MeleeWeapon get equippedMeleeWeapon {
    final id = equipment.equippedMeleeWeaponId;

    return inventory.meleeWeapons
            .where((weapon) => weapon.id == id)
            .firstOrNull ??
        unarmedWeapon;
  }

  /// The melee weapon in the off hand, or null without one.
  MeleeWeapon? get equippedOffHandWeapon {
    final id = equipment.equippedOffHandWeaponId;

    return inventory.meleeWeapons
        .where((weapon) => weapon.id == id)
        .firstOrNull;
  }

  /// Whether the character can attack with the Arcane Lance: a Mage
  /// holding a mage weapon.
  bool get hasArcaneLance {
    return info.isMage && equippedMeleeWeapon.isMageWeapon;
  }

  /// The ranged weapon the character attacks with: the equipped one from
  /// the inventory, or the Arcane Lance when none is equipped and the
  /// character has it, or null.
  RangedWeapon? get equippedRangedWeapon {
    final id = equipment.equippedRangedWeaponId;

    return inventory.rangedWeapons
            .where((weapon) => weapon.id == id)
            .firstOrNull ??
        (hasArcaneLance ? EquipmentCatalog.arcaneLance : null);
  }

  // The weapon groups the character is trained in, in order.
  List<WeaponGroup> get weaponGroups =>
      weaponProficiencies.map((proficiency) => proficiency.group).toList();

  bool isProficientWith(WeaponGroup group) {
    return weaponProficiencies.any((proficiency) => proficiency.group == group);
  }

  Character addWeaponProficiency(
    WeaponGroup group,
    CharacterWeaponProficiencySource source,
  ) {
    if (isProficientWith(group)) return this;

    return copyWith(
      weaponProficiencies: [
        ...weaponProficiencies,
        CharacterWeaponProficiency(group: group, source: source),
      ],
    );
  }

  Character removeWeaponProficiency(WeaponGroup group) {
    if (!isProficientWith(group)) return this;

    return copyWith(
      weaponProficiencies: weaponProficiencies
          .where((proficiency) => proficiency.group != group)
          .toList(),
    );
  }

  // Puts the star on a stunt, or takes it off.
  Character withFavoriteStunt(String stuntId, {required bool isFavorite}) {
    return copyWith(
      favoriteStuntIds: [
        for (final id in favoriteStuntIds)
          if (id != stuntId) id,
        if (isFavorite) stuntId,
      ],
    );
  }

  Character copyWith({
    String? id,
    CharacterStatus? status,
    CharacterCreationStep? creationStep,
    bool clearCreationStep = false,
    CharacterInfo? info,
    int? level,
    int? unspentAdvances,
    List<CharacterAttribute>? attributes,
    CharacterCombat? combat,
    CharacterInventory? inventory,
    CharacterEquipment? equipment,
    CharacterMoney? money,
    CharacterClassSelection? classSelection,
    List<CharacterWeaponProficiency>? weaponProficiencies,
    List<CharacterLanguage>? languages,
    List<CharacterTalent>? talents,
    List<String>? spellIds,
    List<String>? favoriteStuntIds,
    List<CharacterRollBackgroundBonus>? rollBackgroundBonuses,
    int? startingMoneyRoll,
    bool clearStartingMoneyRoll = false,
    List<String>? startingWeaponIds,
    CharacterHealth? health,
    bool clearHealth = false,
    CharacterMana? mana,
    bool clearMana = false,
  }) {
    return Character(
      id: id ?? this.id,
      status: status ?? this.status,
      creationStep: clearCreationStep
          ? null
          : creationStep ?? this.creationStep,
      info: info ?? this.info,
      level: level ?? this.level,
      unspentAdvances: unspentAdvances ?? this.unspentAdvances,
      attributes: attributes ?? this.attributes,
      combat: combat ?? this.combat,
      inventory: inventory ?? this.inventory,
      equipment: equipment ?? this.equipment,
      money: money ?? this.money,
      classSelection: classSelection ?? this.classSelection,
      weaponProficiencies: weaponProficiencies ?? this.weaponProficiencies,
      languages: languages ?? this.languages,
      talents: talents ?? this.talents,
      spellIds: spellIds ?? this.spellIds,
      favoriteStuntIds: favoriteStuntIds ?? this.favoriteStuntIds,
      rollBackgroundBonuses:
          rollBackgroundBonuses ?? this.rollBackgroundBonuses,
      startingMoneyRoll: clearStartingMoneyRoll
          ? null
          : startingMoneyRoll ?? this.startingMoneyRoll,
      startingWeaponIds: startingWeaponIds ?? this.startingWeaponIds,
      health: clearHealth ? null : health ?? this.health,
      mana: clearMana ? null : mana ?? this.mana,
    );
  }
}
