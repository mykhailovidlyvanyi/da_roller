//lib/widgets/character/common/armor_editor.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/armor_type.dart';

import 'package:da_roller/widgets/character/common/armor_type_name.dart';
import 'package:da_roller/widgets/character/common/form_dropdown.dart';
import 'package:da_roller/widgets/character/common/form_input.dart';
import 'package:da_roller/widgets/character/common/cost_input.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';

class ArmorEditor {
  static Future<Armor?> show(
    BuildContext context, {
    Armor? existingArmor,
    bool showStrain = false,
  }) async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final nameController = TextEditingController(
      text: existingArmor == null
          ? ''
          : getEquipmentName(
              catalogId: existingArmor.catalogId,
              name: existingArmor.name,
              languageCode: languageCode,
            ),
    );
    final ratingController = TextEditingController(
      text: existingArmor?.armorRating.toString() ?? '',
    );
    final penaltyController = TextEditingController(
      text: existingArmor?.armorPenalty.toString() ?? '',
    );
    final strainController = TextEditingController(
      text: existingArmor?.strain.toString() ?? '',
    );
    final costControllers = CostControllers(existingArmor?.cost);
    final detailsController = TextEditingController(
      text: existingArmor?.details ?? '',
    );
    var type = existingArmor?.type ?? ArmorType.mail;

    final formKey = GlobalKey<FormState>();

    final screenWidth = MediaQuery.of(context).size.width;
    final contentWidth = (screenWidth - 128).clamp(160.0, 512.0);
    final isWide = contentWidth >= 440;

    final numberFields = [
      FormInput(
        controller: ratingController,
        label: l10n.armorRating,
        keyboardType: TextInputType.number,
        isRequired: true,
        isInteger: true,
        minValue: 0,
      ),
      FormInput(
        controller: penaltyController,
        label: l10n.armorPenalty,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        isRequired: true,
        isInteger: true,
      ),
      // Strain only costs Mages Mana, so others do not see it.
      if (showStrain)
        FormInput(
          controller: strainController,
          label: l10n.armorStrain,
          keyboardType: TextInputType.number,
          isInteger: true,
          minValue: 0,
        ),
    ];

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            backgroundColor: AppColors.surfaceRaised,
            title: Text(
              existingArmor == null ? l10n.addArmor : l10n.editArmor,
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
                      FormInput(
                        controller: nameController,
                        label: l10n.itemName,
                        isRequired: true,
                      ),
                      const SizedBox(height: 8),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < numberFields.length; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              Expanded(child: numberFields[i]),
                            ],
                          ],
                        )
                      else
                        Column(
                          children: [
                            for (var i = 0; i < numberFields.length; i++) ...[
                              if (i > 0) const SizedBox(height: 8),
                              numberFields[i],
                            ],
                          ],
                        ),
                      const SizedBox(height: 8),
                      FormDropdown<ArmorType>(
                        key: const ValueKey('armor_type'),
                        label: l10n.armorType,
                        value: type,
                        items: ArmorType.values,
                        itemLabel: (item) => armorTypeName(l10n, item),
                        onChanged: (value) {
                          if (value == null) return;
                          setDialogState(() {
                            type = value;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      CostInput(controllers: costControllers),
                      const SizedBox(height: 8),
                      FormInput(
                        controller: detailsController,
                        label: l10n.details,
                        maxLines: 3,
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
        catalogId: existingArmor?.catalogId,
        storedName: existingArmor?.name ?? '',
        editedName: nameController.text.trim(),
        languageCode: languageCode,
      );

      return Armor(
        id: existingArmor?.id,
        catalogId: resolvedName.catalogId,
        name: resolvedName.name,
        armorRating: int.parse(ratingController.text.trim()),
        armorPenalty: int.parse(penaltyController.text.trim()),
        // A hidden field still holds the strain the armour had.
        strain: int.tryParse(strainController.text.trim()) ?? 0,
        cost: costControllers.totalCopperCoins ?? 0,
        details: detailsController.text.trim(),
        type: type,
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        nameController.dispose();
        ratingController.dispose();
        penaltyController.dispose();
        strainController.dispose();
        costControllers.dispose();
        detailsController.dispose();
      });
    }
  }
}
