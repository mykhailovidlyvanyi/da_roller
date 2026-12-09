//lib/widgets/character/character_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';

import 'package:da_roller/screens/level_up_screen.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/character_level_service.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';

class CharacterController extends StatefulWidget {
  final Character character;
  final ValueChanged<Character> onCharacterChanged;
  final ValueChanged<DiceRoll> onRoll;

  // Called when the player leaves the level up screen with Level up.
  final VoidCallback? onLeveledUp;

  const CharacterController({
    super.key,
    required this.character,
    required this.onCharacterChanged,
    required this.onRoll,
    this.onLeveledUp,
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

  // The level up screen saves nothing itself: it returns the raised
  // character on Level up and null otherwise.
  Future<void> _openLevelUp() async {
    final character = await LevelUpScreen.open(context, character: _character);

    if (character == null || !mounted) return;

    _updateCharacter(character);
    widget.onLeveledUp?.call();
  }

  void _updateAttributes(List<CharacterAttribute> attributes) {
    _updateCharacter(_character.copyWith(attributes: attributes));
  }

  // An edited weapon may now exclude the shield, so the shield is checked.
  void _updateInventory(CharacterInventory inventory) {
    _updateCharacter(
      CharacterEquipmentService.takeOffShieldBlockedByWeapon(
        _character.copyWith(inventory: inventory),
      ),
    );
  }

  void _updateEquipment(CharacterEquipment equipment) {
    _updateCharacter(_character.copyWith(equipment: equipment));
  }

  // An equipped weapon that leaves no hand free takes the shield off.
  void _updateWeaponEquipment(CharacterEquipment equipment) {
    _updateCharacter(
      CharacterEquipmentService.takeOffShieldBlockedByWeapon(
        _character.copyWith(equipment: equipment),
      ),
    );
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

    final shouldUnequipAmmunition =
        equippedAmmunitionId != null &&
        !storage.stacks.any((stack) => stack.id == equippedAmmunitionId);

    _updateCharacter(
      _character.copyWith(
        inventory: inventory.copyWith(ammunitionStorage: storage),
        equipment: shouldUnequipAmmunition
            ? equipment.copyWith(clearEquippedAmmunitionId: true)
            : equipment,
      ),
    );
  }

  void _rollRangedAttack(DiceRoll roll) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final equippedWeapon = _character.equippedRangedWeapon;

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

    _updateInventory(
      inventory.copyWith(ammunitionStorage: AmmunitionStorage(stacks: stacks)),
    );

    widget.onRoll(roll);
  }

  void _addRangedWeapon(RangedWeapon weapon) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(rangedWeapons: [...inventory.rangedWeapons, weapon]),
    );
  }

  void _updateRangedWeapon(RangedWeapon updatedWeapon) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        rangedWeapons: inventory.rangedWeapons.map((weapon) {
          return weapon.id == updatedWeapon.id ? updatedWeapon : weapon;
        }).toList(),
      ),
    );
  }

  void _removeRangedWeapon(String weaponId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedRangedWeaponId == weaponId
        ? equipment.copyWith(clearEquippedRangedWeaponId: true)
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: inventory.copyWith(
          rangedWeapons: inventory.rangedWeapons
              .where((weapon) => weapon.id != weaponId)
              .toList(),
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  void _addMeleeWeapon(MeleeWeapon weapon) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(meleeWeapons: [...inventory.meleeWeapons, weapon]),
    );
  }

  void _updateMeleeWeapon(MeleeWeapon updatedWeapon) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        meleeWeapons: inventory.meleeWeapons.map((weapon) {
          return weapon.id == updatedWeapon.id ? updatedWeapon : weapon;
        }).toList(),
      ),
    );
  }

  void _removeMeleeWeapon(String weaponId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedMeleeWeaponId == weaponId
        ? equipment.copyWith(clearEquippedMeleeWeaponId: true)
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: inventory.copyWith(
          meleeWeapons: inventory.meleeWeapons
              .where((weapon) => weapon.id != weaponId)
              .toList(),
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  void _addMiscellaneousItem(MiscellaneousItem item) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        miscellaneousItems: [...inventory.miscellaneousItems, item],
      ),
    );
  }

  void _updateMiscellaneousItem(MiscellaneousItem updatedItem) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        miscellaneousItems: inventory.miscellaneousItems.map((item) {
          return item.id == updatedItem.id ? updatedItem : item;
        }).toList(),
      ),
    );
  }

  void _removeMiscellaneousItem(String itemId) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        miscellaneousItems: inventory.miscellaneousItems
            .where((item) => item.id != itemId)
            .toList(),
      ),
    );
  }

  void _setEquippedMeleeWeapon(String? weaponId) {
    final equipment = _character.equipment;

    _updateWeaponEquipment(
      equipment.copyWith(
        equippedMeleeWeaponId: weaponId,
        clearEquippedMeleeWeaponId: weaponId == null,
      ),
    );
  }

  void _setEquippedRangedWeapon(String? weaponId) {
    final equipment = _character.equipment;

    _updateWeaponEquipment(
      equipment.copyWith(
        equippedRangedWeaponId: weaponId,
        clearEquippedRangedWeaponId: weaponId == null,
      ),
    );
  }

  void _setEquippedAmmunition(String? stackId) {
    final equipment = _character.equipment;

    _updateEquipment(
      equipment.copyWith(
        equippedAmmunitionId: stackId,
        clearEquippedAmmunitionId: stackId == null,
      ),
    );
  }

  void _setEquippedArmor(String? armorId) {
    final equipment = _character.equipment;

    _updateEquipment(
      equipment.copyWith(
        equippedArmorId: armorId,
        clearEquippedArmorId: armorId == null,
      ),
    );
  }

  // Equipping a shield takes off a weapon that leaves no hand free for it.
  void _setEquippedShield(String? shieldId) {
    _updateCharacter(
      CharacterEquipmentService.equipShield(_character, shieldId),
    );
  }

  void _addArmor(Armor armor) {
    final inventory = _character.inventory;

    _updateInventory(inventory.copyWith(armors: [...inventory.armors, armor]));
  }

  void _addShield(Shield shield) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(shields: [...inventory.shields, shield]),
    );
  }

  void _updateArmor(Armor updatedArmor) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        armors: inventory.armors.map((armor) {
          return armor.id == updatedArmor.id ? updatedArmor : armor;
        }).toList(),
      ),
    );
  }

  void _updateShield(Shield updatedShield) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        shields: inventory.shields.map((shield) {
          return shield.id == updatedShield.id ? updatedShield : shield;
        }).toList(),
      ),
    );
  }

  void _removeArmor(String armorId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedArmorId == armorId
        ? equipment.copyWith(clearEquippedArmorId: true)
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: inventory.copyWith(
          armors: inventory.armors
              .where((armor) => armor.id != armorId)
              .toList(),
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  void _removeShield(String shieldId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedShieldId == shieldId
        ? equipment.copyWith(clearEquippedShieldId: true)
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: inventory.copyWith(
          shields: inventory.shields
              .where((shield) => shield.id != shieldId)
              .toList(),
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CharacterSheet(
      onRoll: widget.onRoll,
      info: _character.info,
      onInfoChanged: _updateCharacterInfo,
      level: _character.level,
      onLevelUp: CharacterLevelService.canLevelUp(_character)
          ? _openLevelUp
          : null,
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
      onEquipArmor: _setEquippedArmor,
      onEquipShield: _setEquippedShield,
      onAddArmor: _addArmor,
      onAddShield: _addShield,
      onUpdateArmor: _updateArmor,
      onUpdateShield: _updateShield,
      onRemoveArmor: _removeArmor,
      onRemoveShield: _removeShield,
      onRangedAttack: _rollRangedAttack,
      attributes: _character.attributes,
      onAttributesChanged: _updateAttributes,
      combat: _character.combat,
      onCombatChanged: _updateCombat,
      weaponProficiencies: _character.weaponProficiencies,
      talents: _character.talents,
      languages: _character.languages,
      hasArcaneLance: _character.hasArcaneLance,
      unarmedWeapon: _character.unarmedWeapon,
    );
  }
}
