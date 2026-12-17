//lib/widgets/character/common/range_weapon_editor.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/services/reload_cost_service.dart';

import 'package:da_roller/widgets/character/common/form_dropdown.dart';
import 'package:da_roller/widgets/character/common/form_input.dart';
import 'package:da_roller/widgets/character/common/cost_input.dart';
import 'package:da_roller/widgets/character/common/reload_action_label.dart';
import 'package:da_roller/widgets/character/common/ammunition_type_label.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/equipment/weapon_description_translations.dart';
import 'package:da_roller/widgets/character/common/form_checkbox.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';

class RangedWeaponEditor {
  // A catalog bow shoots only arrows and a catalog crossbow only bolts. The
  // ammunition of any other weapon makes it a bow or a crossbow.
  static List<AmmunitionType> _ammunitionTypes(RangedWeapon? weapon) {
    final catalogType = EquipmentCatalog.rangedWeapons
        .where((other) => other.catalogId == weapon?.catalogId)
        .firstOrNull
        ?.ammunitionType;

    return [
      for (final type in AmmunitionType.values)
        if (catalogType == null ||
            type == catalogType ||
            type == weapon?.ammunitionType)
          type,
    ];
  }

  static Future<RangedWeapon?> show(
    BuildContext context, {
    RangedWeapon? existingWeapon,
  }) async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final nameController = TextEditingController(
      text: existingWeapon == null
          ? ''
          : getEquipmentName(
              catalogId: existingWeapon.catalogId,
              name: existingWeapon.name,
              languageCode: languageCode,
            ),
    );
    final attackBonusController = TextEditingController(
      text: (existingWeapon?.attackBonus ?? 0).toString(),
    );
    final damageDiceController = TextEditingController(
      text: (existingWeapon?.damageDice ?? 1).toString(),
    );
    final damageModifierController = TextEditingController(
      text: (existingWeapon?.damageModifier ?? 0).toString(),
    );
    final shortRangeController = TextEditingController(
      text: existingWeapon?.shortRange.toString() ?? '',
    );
    final longRangeController = TextEditingController(
      text: existingWeapon?.longRange.toString() ?? '',
    );
    final detailsController = TextEditingController(
      text: existingWeapon == null
          ? ''
          : getWeaponDetails(
              catalogId: existingWeapon.catalogId,
              details: existingWeapon.details,
              languageCode: languageCode,
            ),
    );
    final minStrengthController = TextEditingController(
      text: existingWeapon?.minStrength?.toString() ?? '',
    );
    final costControllers = CostControllers(existingWeapon?.cost);
    var isTwoHanded = existingWeapon?.isTwoHanded ?? false;

    WeaponAttribute? selectedMainAttribute = existingWeapon?.mainAttribute;
    AmmunitionType? selectedAmmunitionType = existingWeapon?.ammunitionType;
    // Only bows and crossbows shoot ammunition.
    WeaponGroup? selectedWeaponGroup = selectedAmmunitionType == null
        ? existingWeapon?.weaponGroup
        : WeaponGroup.bows;
    final ammunitionTypes = _ammunitionTypes(existingWeapon);
    ReloadAction selectedReload =
        existingWeapon?.reload ??
        ReloadCostService.usualReload(selectedAmmunitionType);
    // The reload of a new weapon follows its ammunition until the player
    // chooses one.
    var isReloadChosen = existingWeapon != null;

    void selectAmmunition(AmmunitionType? type) {
      selectedAmmunitionType = type;
      if (type != null) selectedWeaponGroup = WeaponGroup.bows;
      if (!isReloadChosen) selectedReload = ReloadCostService.usualReload(type);
    }

    void selectWeaponGroup(WeaponGroup? group) {
      selectedWeaponGroup = group;
      if (group != WeaponGroup.bows) {
        selectAmmunition(null);
      } else if (selectedAmmunitionType == null) {
        selectAmmunition(ammunitionTypes.first);
      }
    }

    final formKey = GlobalKey<FormState>();

    try {
      final screenWidth = MediaQuery.of(context).size.width;
      final contentWidth = (screenWidth - 128).clamp(160.0, 512.0);
      final isWide = contentWidth >= 440;

      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            backgroundColor: AppColors.surfaceRaised,
            title: Text(
              existingWeapon == null
                  ? l10n.addRangedWeapon
                  : l10n.editRangedWeapon,
              style: const TextStyle(color: AppColors.foreground, fontSize: 18),
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: contentWidth,
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: FormInput(
                                controller: nameController,
                                label: l10n.itemName,
                                isRequired: true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FormInput(
                                controller: attackBonusController,
                                label: l10n.attackBonus,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      signed: true,
                                    ),
                                isRequired: true,
                                isInteger: true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: _buildDamageInputs(
                                l10n,
                                damageDiceController,
                                damageModifierController,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            FormInput(
                              controller: nameController,
                              label: l10n.itemName,
                              isRequired: true,
                            ),
                            const SizedBox(height: 8),
                            FormInput(
                              controller: attackBonusController,
                              label: l10n.attackBonus,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    signed: true,
                                  ),
                              isRequired: true,
                              isInteger: true,
                            ),
                            const SizedBox(height: 8),
                            _buildDamageInputs(
                              l10n,
                              damageDiceController,
                              damageModifierController,
                            ),
                          ],
                        ),
                      const SizedBox(height: 16),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: FormInput(
                                controller: shortRangeController,
                                label: l10n.shortRange,
                                keyboardType: TextInputType.number,
                                isRequired: true,
                                isInteger: true,
                                minValue: 0,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FormInput(
                                controller: longRangeController,
                                label: l10n.longRange,
                                keyboardType: TextInputType.number,
                                isRequired: true,
                                isInteger: true,
                                minValue: 0,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FormDropdown<ReloadAction>(
                                value: selectedReload,
                                label: l10n.reload,
                                items: ReloadAction.values,
                                itemLabel: (action) =>
                                    reloadActionLabel(action, l10n),
                                onChanged: (value) {
                                  if (value == null) return;
                                  setDialogState(() {
                                    selectedReload = value;
                                    isReloadChosen = true;
                                  });
                                },
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            FormInput(
                              controller: shortRangeController,
                              label: l10n.shortRange,
                              keyboardType: TextInputType.number,
                              isRequired: true,
                              isInteger: true,
                              minValue: 0,
                            ),
                            const SizedBox(height: 8),
                            FormInput(
                              controller: longRangeController,
                              label: l10n.longRange,
                              keyboardType: TextInputType.number,
                              isRequired: true,
                              isInteger: true,
                              minValue: 0,
                            ),
                            const SizedBox(height: 8),
                            FormDropdown<ReloadAction>(
                              value: selectedReload,
                              label: l10n.reload,
                              items: ReloadAction.values,
                              itemLabel: (action) =>
                                  reloadActionLabel(action, l10n),
                              onChanged: (value) {
                                if (value == null) return;
                                setDialogState(() {
                                  selectedReload = value;
                                  isReloadChosen = true;
                                });
                              },
                            ),
                          ],
                        ),
                      const SizedBox(height: 16),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: FormDropdown<WeaponGroup>(
                                value: selectedWeaponGroup,
                                label: l10n.weaponGroup,
                                items: WeaponGroup.rangedGroups,
                                itemLabel: (group) =>
                                    getWeaponGroupName(group, languageCode),
                                onChanged: (value) {
                                  setDialogState(() {
                                    selectWeaponGroup(value);
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FormDropdown<WeaponAttribute>(
                                value: selectedMainAttribute,
                                label: l10n.mainAttribute,
                                items: WeaponAttribute.values,
                                itemLabel: (attribute) => getAttributeName(
                                  attribute.name,
                                  languageCode,
                                ),
                                onChanged: (value) {
                                  setDialogState(() {
                                    selectedMainAttribute = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            FormDropdown<WeaponGroup>(
                              value: selectedWeaponGroup,
                              label: l10n.weaponGroup,
                              items: WeaponGroup.rangedGroups,
                              itemLabel: (group) =>
                                  getWeaponGroupName(group, languageCode),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectWeaponGroup(value);
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            FormDropdown<WeaponAttribute>(
                              value: selectedMainAttribute,
                              label: l10n.mainAttribute,
                              items: WeaponAttribute.values,
                              itemLabel: (attribute) => getAttributeName(
                                attribute.name,
                                languageCode,
                              ),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedMainAttribute = value;
                                });
                              },
                            ),
                          ],
                        ),
                      const SizedBox(height: 8),
                      FormDropdown<AmmunitionType>(
                        value: selectedAmmunitionType,
                        label: l10n.ammunition,
                        items: ammunitionTypes,
                        itemLabel: (type) => ammunitionTypeLabel(type, l10n),
                        noneLabel: l10n.noAmmunitionNeeded,
                        onChanged: (value) {
                          setDialogState(() {
                            selectAmmunition(value);
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      FormInput(
                        controller: minStrengthController,
                        label: l10n.minStrength,
                        // A light weapon asks for -1.
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                        ),
                        isInteger: true,
                      ),
                      FormCheckbox(
                        label: l10n.twoHandedWeapon,
                        value: isTwoHanded,
                        onChanged: (value) {
                          setDialogState(() {
                            isTwoHanded = value;
                          });
                        },
                      ),
                      const SizedBox(height: 4),
                      CostInput(controllers: costControllers),
                      const SizedBox(height: 8),
                      FormInput(
                        controller: detailsController,
                        label: l10n.weaponDetails,
                        maxLines: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(
                  l10n.cancel,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
              TextButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.pop(dialogContext, true);
                },
                child: Text(
                  l10n.save,
                  style: const TextStyle(color: AppColors.action),
                ),
              ),
            ],
          ),
        ),
      );

      if (result != true) return null;

      final resolvedName = resolveEditedEquipmentName(
        catalogId: existingWeapon?.catalogId,
        storedName: existingWeapon?.name ?? '',
        editedName: nameController.text.trim(),
        languageCode: languageCode,
      );

      return RangedWeapon(
        id: existingWeapon?.id,
        catalogId: resolvedName.catalogId,
        name: resolvedName.name,
        attackBonus: int.parse(attackBonusController.text.trim()),
        damageDice: int.parse(damageDiceController.text.trim()),
        damageModifier: int.parse(damageModifierController.text.trim()),
        shortRange: int.parse(shortRangeController.text.trim()),
        longRange: int.parse(longRangeController.text.trim()),
        reload: selectedReload,
        ammunitionType: selectedAmmunitionType,
        details: resolveEditedWeaponDetails(
          catalogId: resolvedName.catalogId,
          editedDetails: detailsController.text.trim(),
          languageCode: languageCode,
        ),
        isTwoHanded: isTwoHanded,
        weaponGroup: selectedWeaponGroup,
        mainAttribute: selectedMainAttribute,
        minStrength: int.tryParse(minStrengthController.text.trim()),
        cost: costControllers.totalCopperCoins,
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        nameController.dispose();
        attackBonusController.dispose();
        damageDiceController.dispose();
        damageModifierController.dispose();
        shortRangeController.dispose();
        longRangeController.dispose();
        detailsController.dispose();
        minStrengthController.dispose();
        costControllers.dispose();
      });
    }
  }

  static Widget _buildDamageInputs(
    AppLocalizations l10n,
    TextEditingController diceController,
    TextEditingController modifierController,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: FormInput(
            controller: diceController,
            label: l10n.damage,
            keyboardType: TextInputType.number,
            isRequired: true,
            isInteger: true,
            minValue: 1,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 16),
          child: Text(
            'd6',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: FormInput(
            controller: modifierController,
            label: l10n.damage,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            isRequired: true,
            isInteger: true,
          ),
        ),
      ],
    );
  }
}
