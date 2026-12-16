//lib/widgets/character/weapons/ranged_weapons_and_ammunition_section.dart
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';

import 'package:da_roller/widgets/character/weapons/ammunition_storage_section.dart';
import 'package:da_roller/widgets/character/weapons/ranged_weapons_section.dart';

class RangedWeaponsAndAmmunitionSection extends StatelessWidget {
  final ValueChanged<DiceRoll> onRoll;

  final AmmunitionStorage storage;
  final ValueChanged<AmmunitionStorage> onStorageChanged;

  final List<RangedWeapon> weapons;
  final ValueChanged<RangedWeapon> onAddWeapon;
  final ValueChanged<RangedWeapon> onUpdateWeapon;
  final ValueChanged<String> onRemoveWeapon;
  final String? equippedWeaponId;
  final ValueChanged<String?> onEquipWeapon;

  // See RangedWeaponsSection.
  final String? thrownWeaponId;
  final ValueChanged<String?>? onEquipThrownWeapon;
  final String? weaponInHandsId;

  final String? equippedAmmunitionId;
  final ValueChanged<String?> onEquipAmmunition;
  final ValueChanged<DiceRoll> onRangedAttack;
  final List<CharacterAttribute> attributes;

  // Whether the character can attack with the Arcane Lance.
  final bool hasArcaneLance;

  /// Whether the character is mounted.
  final bool isMounted;

  /// Whether the character can act (a dying one cannot attack).
  final bool canAct;

  /// Damage talents add to every attack.
  final int talentDamageBonus;

  /// Talents of the character, for the cost of reloading.
  final List<CharacterTalent> talents;

  /// Ids of the weapons that cannot attack until they are reloaded.
  final Set<String> unloadedWeaponIds;

  // Whether the ranged weapons and the ammunition are shown. Only used with
  // onToggleExpanded.
  final bool expanded;

  // Folds or unfolds both tables. Null hides the arrow in the header.
  final VoidCallback? onToggleExpanded;

  const RangedWeaponsAndAmmunitionSection({
    super.key,
    required this.attributes,
    this.expanded = true,
    this.onToggleExpanded,
    required this.onRoll,
    required this.storage,
    required this.onStorageChanged,
    required this.weapons,
    required this.onAddWeapon,
    required this.onUpdateWeapon,
    required this.onRemoveWeapon,
    required this.equippedWeaponId,
    required this.onEquipWeapon,
    this.thrownWeaponId,
    this.onEquipThrownWeapon,
    required this.weaponInHandsId,
    required this.equippedAmmunitionId,
    required this.onEquipAmmunition,
    required this.onRangedAttack,
    this.hasArcaneLance = false,
    this.isMounted = false,
    this.canAct = true,
    this.talentDamageBonus = 0,
    this.talents = const [],
    this.unloadedWeaponIds = const {},
  });

  @override
  Widget build(BuildContext context) {
    final hasAmmunition = storage.stacks.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 700;

        final rangedWeapons = RangedWeaponsSection(
          attributes: attributes,
          weapons: weapons,
          onAddWeapon: onAddWeapon,
          onUpdateWeapon: onUpdateWeapon,
          onRemoveWeapon: onRemoveWeapon,
          onRoll: onRoll,
          onRangedAttack: onRangedAttack,
          equippedWeaponId: equippedWeaponId,
          onEquipWeapon: onEquipWeapon,
          thrownWeaponId: thrownWeaponId,
          onEquipThrownWeapon: onEquipThrownWeapon,
          weaponInHandsId: weaponInHandsId,
          hasArcaneLance: hasArcaneLance,
          isMounted: isMounted,
          canAct: canAct,
          talentDamageBonus: talentDamageBonus,
          talents: talents,
          unloadedWeaponIds: unloadedWeaponIds,
          expanded: expanded,
          onToggleExpanded: onToggleExpanded,
          equippedAmmunition: storage.stacks
              .where((stack) => stack.id == equippedAmmunitionId)
              .firstOrNull,
        );

        final ammunition = AmmunitionStorageSection(
          storage: storage,
          onStorageChanged: onStorageChanged,
          expandToFill: !isNarrow,
          equippedStackId: equippedAmmunitionId,
          onEquipStack: onEquipAmmunition,
        );

        // Folded, only the ranged weapons header is left: the ammunition
        // folds with it.
        if (!expanded) return rangedWeapons;

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [rangedWeapons, const SizedBox(height: 8), ammunition],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: hasAmmunition ? 7 : 9, child: rangedWeapons),
              const SizedBox(width: 8),
              Expanded(flex: hasAmmunition ? 3 : 1, child: ammunition),
            ],
          ),
        );
      },
    );
  }
}
