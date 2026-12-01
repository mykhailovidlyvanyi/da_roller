//lib/models/character/character.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/character_class_selection.dart';

const _uuid = Uuid();

enum CharacterStatus { draft, completed }

class Character {
  final String id;
  final CharacterStatus status;
  final String? creationStepId;

  final CharacterInfo info;
  final List<CharacterAttribute> attributes;
  final CharacterCombat combat;
  final CharacterInventory inventory;
  final CharacterEquipment equipment;
  final CharacterMoney money;
  final CharacterClassSelection classSelection;

  Character({
    String? id,
    this.status = CharacterStatus.draft,
    this.creationStepId,
    CharacterInfo? info,
    List<CharacterAttribute>? attributes,
    CharacterCombat? combat,
    CharacterInventory? inventory,
    CharacterEquipment? equipment,
    CharacterMoney? money,
    CharacterClassSelection? classSelection,
  }) : id = id ?? _uuid.v4(),
       info = info ?? const CharacterInfo(),
       attributes = attributes ?? _defaultAttributes(),
       combat = combat ?? CharacterCombat(),
       inventory = inventory ?? CharacterInventory(),
       equipment = equipment ?? const CharacterEquipment(),
       money = money ?? CharacterMoney(),
       classSelection = classSelection ?? CharacterClassSelection();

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

  Character copyWith({
    String? id,
    CharacterStatus? status,
    String? creationStepId,
    bool clearCreationStepId = false,
    CharacterInfo? info,
    List<CharacterAttribute>? attributes,
    CharacterCombat? combat,
    CharacterInventory? inventory,
    CharacterEquipment? equipment,
    CharacterMoney? money,
    CharacterClassSelection? classSelection,
  }) {
    return Character(
      id: id ?? this.id,
      status: status ?? this.status,
      creationStepId: clearCreationStepId
          ? null
          : creationStepId ?? this.creationStepId,
      info: info ?? this.info,
      attributes: attributes ?? this.attributes,
      combat: combat ?? this.combat,
      inventory: inventory ?? this.inventory,
      equipment: equipment ?? this.equipment,
      money: money ?? this.money,
      classSelection: classSelection ?? this.classSelection,
    );
  }
}
