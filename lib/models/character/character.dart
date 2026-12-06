//lib/models/character/character.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/data/weapon_groups.dart';

import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';

const _uuid = Uuid();

enum CharacterStatus { draft, completed }

class Character {
  final String id;
  final CharacterStatus status;
  final CharacterCreationStep? creationStep;

  final CharacterInfo info;
  final List<CharacterAttribute> attributes;
  final CharacterCombat combat;
  final CharacterInventory inventory;
  final CharacterEquipment equipment;
  final CharacterMoney money;
  final CharacterClassSelection classSelection;
  final List<WeaponGroup> weaponProficiencies;
  final List<CharacterLanguage> languages;
  final List<CharacterRollBackgroundBonus> rollBackgroundBonuses;

  // Each entry represents one acquired talent level.
  final List<CharacterTalent> talents;

  // The 3d6 total rolled for starting money, or null before the roll.
  // Kept apart from money: the balance can drop to 0 after purchases,
  // but the roll stays done.
  final int? startingMoneyRoll;

  Character({
    String? id,
    this.status = CharacterStatus.draft,
    this.creationStep,
    CharacterInfo? info,
    List<CharacterAttribute>? attributes,
    CharacterCombat? combat,
    CharacterInventory? inventory,
    CharacterEquipment? equipment,
    CharacterMoney? money,
    CharacterClassSelection? classSelection,
    List<WeaponGroup>? weaponProficiencies,
    List<CharacterLanguage>? languages,
    List<CharacterRollBackgroundBonus>? rollBackgroundBonuses,
    List<CharacterTalent>? talents,
    this.startingMoneyRoll,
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
       rollBackgroundBonuses = List.unmodifiable(
         rollBackgroundBonuses ?? const [],
       ) {
    final roll = startingMoneyRoll;

    if (roll != null && (roll < 3 || roll > 18)) {
      throw ArgumentError('The starting money roll must be between 3 and 18.');
    }
  }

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

  bool isProficientWith(WeaponGroup group) {
    return weaponProficiencies.contains(group);
  }

  Character addWeaponProficiency(WeaponGroup group) {
    if (isProficientWith(group)) return this;

    return copyWith(weaponProficiencies: [...weaponProficiencies, group]);
  }

  Character removeWeaponProficiency(WeaponGroup group) {
    if (!isProficientWith(group)) return this;

    return copyWith(
      weaponProficiencies: weaponProficiencies
          .where((proficiency) => proficiency != group)
          .toList(),
    );
  }

  Character copyWith({
    String? id,
    CharacterStatus? status,
    CharacterCreationStep? creationStep,
    bool clearCreationStep = false,
    CharacterInfo? info,
    List<CharacterAttribute>? attributes,
    CharacterCombat? combat,
    CharacterInventory? inventory,
    CharacterEquipment? equipment,
    CharacterMoney? money,
    CharacterClassSelection? classSelection,
    List<WeaponGroup>? weaponProficiencies,
    List<CharacterLanguage>? languages,
    List<CharacterTalent>? talents,
    List<CharacterRollBackgroundBonus>? rollBackgroundBonuses,
    int? startingMoneyRoll,
    bool clearStartingMoneyRoll = false,
  }) {
    return Character(
      id: id ?? this.id,
      status: status ?? this.status,
      creationStep: clearCreationStep
          ? null
          : creationStep ?? this.creationStep,
      info: info ?? this.info,
      attributes: attributes ?? this.attributes,
      combat: combat ?? this.combat,
      inventory: inventory ?? this.inventory,
      equipment: equipment ?? this.equipment,
      money: money ?? this.money,
      classSelection: classSelection ?? this.classSelection,
      weaponProficiencies: weaponProficiencies ?? this.weaponProficiencies,
      languages: languages ?? this.languages,
      talents: talents ?? this.talents,
      rollBackgroundBonuses:
          rollBackgroundBonuses ?? this.rollBackgroundBonuses,
      startingMoneyRoll: clearStartingMoneyRoll
          ? null
          : startingMoneyRoll ?? this.startingMoneyRoll,
    );
  }
}
