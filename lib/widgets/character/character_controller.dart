//lib/widgets/character/character_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';

import 'package:da_roller/widgets/character/character_sheet.dart';

class CharacterController extends StatefulWidget {
  final Character character;
  final ValueChanged<Character> onCharacterChanged;
  final ValueChanged<DiceRoll> onRoll;

  const CharacterController({
    super.key,
    required this.character,
    required this.onCharacterChanged,
    required this.onRoll,
  });

  @override
  State<CharacterController> createState() => _CharacterControllerState();
}

class _CharacterControllerState extends State<CharacterController> {
  late Character _character;

  @override
  void initState() {
    super.initState();
    _character = widget.character;
  }

  @override
  void didUpdateWidget(covariant CharacterController oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.character.id != widget.character.id) {
      _character = widget.character;
    }
  }

  void _updateCharacter(Character character) {
    setState(() {
      _character = character;
    });

    widget.onCharacterChanged(_character);
  }

  void _updateCharacterInfo(CharacterInfo info) {
    _updateCharacter(_character.copyWith(info: info));
  }

  void _updateAttributes(List<CharacterAttribute> attributes) {
    _updateCharacter(_character.copyWith(attributes: attributes));
  }

  void _updateInventory(CharacterInventory inventory) {
    _updateCharacter(_character.copyWith(inventory: inventory));
  }

  void _updateEquipment(CharacterEquipment equipment) {
    _updateCharacter(_character.copyWith(equipment: equipment));
  }

  void _updateMoney(CharacterMoney money) {
    _updateCharacter(_character.copyWith(money: money));
  }

  void _updateCombat(CharacterCombat combat) {
    _updateCharacter(_character.copyWith(combat: combat));
  }

  void _updateAmmunitionStorage(AmmunitionStorage storage) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final equippedAmmunitionId = equipment.equippedAmmunitionId;

    final updatedEquipment =
        equippedAmmunitionId != null &&
            !storage.stacks.any((stack) => stack.id == equippedAmmunitionId)
        ? CharacterEquipment(
            equippedMeleeWeaponId: equipment.equippedMeleeWeaponId,
            equippedRangedWeaponId: equipment.equippedRangedWeaponId,
            equippedAmmunitionId: null,
          )
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: CharacterInventory(
          meleeWeapons: inventory.meleeWeapons,
          rangedWeapons: inventory.rangedWeapons,
          ammunitionStorage: storage,
          miscellaneousItems: inventory.miscellaneousItems,
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  void _rollRangedAttack(DiceRoll roll) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final weaponId = equipment.equippedRangedWeaponId;

    RangedWeapon? equippedWeapon;

    for (final weapon in inventory.rangedWeapons) {
      if (weapon.id == weaponId) {
        equippedWeapon = weapon;
        break;
      }
    }

    if (equippedWeapon == null) return;

    if (equippedWeapon.reload == ReloadAction.none) {
      widget.onRoll(roll);
      return;
    }

    final ammunitionId = equipment.equippedAmmunitionId;

    if (ammunitionId == null) return;

    final stacks = [...inventory.ammunitionStorage.stacks];

    final stackIndex = stacks.indexWhere((stack) => stack.id == ammunitionId);

    if (stackIndex == -1 || stacks[stackIndex].quantity <= 0) {
      return;
    }

    final stack = stacks[stackIndex];

    stacks[stackIndex] = AmmunitionStack(
      id: stack.id,
      ammunition: stack.ammunition,
      quantity: stack.quantity - 1,
    );

    _updateCharacter(
      _character.copyWith(
        inventory: CharacterInventory(
          meleeWeapons: inventory.meleeWeapons,
          rangedWeapons: inventory.rangedWeapons,
          ammunitionStorage: AmmunitionStorage(stacks: stacks),
          miscellaneousItems: inventory.miscellaneousItems,
        ),
      ),
    );

    widget.onRoll(roll);
  }

  void _addRangedWeapon(RangedWeapon weapon) {
    final inventory = _character.inventory;

    _updateInventory(
      CharacterInventory(
        meleeWeapons: inventory.meleeWeapons,
        rangedWeapons: [...inventory.rangedWeapons, weapon],
        ammunitionStorage: inventory.ammunitionStorage,
        miscellaneousItems: inventory.miscellaneousItems,
      ),
    );
  }

  void _updateRangedWeapon(RangedWeapon updatedWeapon) {
    final inventory = _character.inventory;

    _updateInventory(
      CharacterInventory(
        meleeWeapons: inventory.meleeWeapons,
        rangedWeapons: inventory.rangedWeapons.map((weapon) {
          return weapon.id == updatedWeapon.id ? updatedWeapon : weapon;
        }).toList(),
        ammunitionStorage: inventory.ammunitionStorage,
        miscellaneousItems: inventory.miscellaneousItems,
      ),
    );
  }

  void _removeRangedWeapon(String weaponId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedRangedWeaponId == weaponId
        ? CharacterEquipment(
            equippedMeleeWeaponId: equipment.equippedMeleeWeaponId,
            equippedRangedWeaponId: null,
            equippedAmmunitionId: equipment.equippedAmmunitionId,
          )
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: CharacterInventory(
          meleeWeapons: inventory.meleeWeapons,
          rangedWeapons: inventory.rangedWeapons
              .where((weapon) => weapon.id != weaponId)
              .toList(),
          ammunitionStorage: inventory.ammunitionStorage,
          miscellaneousItems: inventory.miscellaneousItems,
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  void _addMeleeWeapon(MeleeWeapon weapon) {
    final inventory = _character.inventory;

    _updateInventory(
      CharacterInventory(
        meleeWeapons: [...inventory.meleeWeapons, weapon],
        rangedWeapons: inventory.rangedWeapons,
        ammunitionStorage: inventory.ammunitionStorage,
        miscellaneousItems: inventory.miscellaneousItems,
      ),
    );
  }

  void _updateMeleeWeapon(MeleeWeapon updatedWeapon) {
    final inventory = _character.inventory;

    _updateInventory(
      CharacterInventory(
        meleeWeapons: inventory.meleeWeapons.map((weapon) {
          return weapon.id == updatedWeapon.id ? updatedWeapon : weapon;
        }).toList(),
        rangedWeapons: inventory.rangedWeapons,
        ammunitionStorage: inventory.ammunitionStorage,
        miscellaneousItems: inventory.miscellaneousItems,
      ),
    );
  }

  void _removeMeleeWeapon(String weaponId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedMeleeWeaponId == weaponId
        ? CharacterEquipment(
            equippedMeleeWeaponId: null,
            equippedRangedWeaponId: equipment.equippedRangedWeaponId,
            equippedAmmunitionId: equipment.equippedAmmunitionId,
          )
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: CharacterInventory(
          meleeWeapons: inventory.meleeWeapons
              .where((weapon) => weapon.id != weaponId)
              .toList(),
          rangedWeapons: inventory.rangedWeapons,
          ammunitionStorage: inventory.ammunitionStorage,
          miscellaneousItems: inventory.miscellaneousItems,
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  void _addMiscellaneousItem(MiscellaneousItem item) {
    final inventory = _character.inventory;

    _updateInventory(
      CharacterInventory(
        meleeWeapons: inventory.meleeWeapons,
        rangedWeapons: inventory.rangedWeapons,
        ammunitionStorage: inventory.ammunitionStorage,
        miscellaneousItems: [...inventory.miscellaneousItems, item],
      ),
    );
  }

  void _updateMiscellaneousItem(MiscellaneousItem updatedItem) {
    final inventory = _character.inventory;

    _updateInventory(
      CharacterInventory(
        meleeWeapons: inventory.meleeWeapons,
        rangedWeapons: inventory.rangedWeapons,
        ammunitionStorage: inventory.ammunitionStorage,
        miscellaneousItems: inventory.miscellaneousItems.map((item) {
          return item.id == updatedItem.id ? updatedItem : item;
        }).toList(),
      ),
    );
  }

  void _removeMiscellaneousItem(String itemId) {
    final inventory = _character.inventory;

    _updateInventory(
      CharacterInventory(
        meleeWeapons: inventory.meleeWeapons,
        rangedWeapons: inventory.rangedWeapons,
        ammunitionStorage: inventory.ammunitionStorage,
        miscellaneousItems: inventory.miscellaneousItems
            .where((item) => item.id != itemId)
            .toList(),
      ),
    );
  }

  void _setEquippedMeleeWeapon(String? weaponId) {
    final equipment = _character.equipment;

    _updateEquipment(
      CharacterEquipment(
        equippedMeleeWeaponId: weaponId,
        equippedRangedWeaponId: equipment.equippedRangedWeaponId,
        equippedAmmunitionId: equipment.equippedAmmunitionId,
      ),
    );
  }

  void _setEquippedRangedWeapon(String? weaponId) {
    final equipment = _character.equipment;

    _updateEquipment(
      CharacterEquipment(
        equippedMeleeWeaponId: equipment.equippedMeleeWeaponId,
        equippedRangedWeaponId: weaponId,
        equippedAmmunitionId: equipment.equippedAmmunitionId,
      ),
    );
  }

  void _setEquippedAmmunition(String? stackId) {
    final equipment = _character.equipment;

    _updateEquipment(
      CharacterEquipment(
        equippedMeleeWeaponId: equipment.equippedMeleeWeaponId,
        equippedRangedWeaponId: equipment.equippedRangedWeaponId,
        equippedAmmunitionId: stackId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CharacterSheet(
      onRoll: widget.onRoll,
      info: _character.info,
      onInfoChanged: _updateCharacterInfo,
      inventory: _character.inventory,
      equipment: _character.equipment,
      money: _character.money,
      onMoneyChanged: _updateMoney,
      onAddMeleeWeapon: _addMeleeWeapon,
      onUpdateMeleeWeapon: _updateMeleeWeapon,
      onRemoveMeleeWeapon: _removeMeleeWeapon,
      onAmmunitionStorageChanged: _updateAmmunitionStorage,
      onAddRangedWeapon: _addRangedWeapon,
      onUpdateRangedWeapon: _updateRangedWeapon,
      onRemoveRangedWeapon: _removeRangedWeapon,
      onAddMiscellaneousItem: _addMiscellaneousItem,
      onUpdateMiscellaneousItem: _updateMiscellaneousItem,
      onRemoveMiscellaneousItem: _removeMiscellaneousItem,
      onEquipMeleeWeapon: _setEquippedMeleeWeapon,
      onEquipRangedWeapon: _setEquippedRangedWeapon,
      onEquipAmmunition: _setEquippedAmmunition,
      onRangedAttack: _rollRangedAttack,
      attributes: _character.attributes,
      onAttributesChanged: _updateAttributes,
      combat: _character.combat,
      onCombatChanged: _updateCombat,
    );
  }
}
