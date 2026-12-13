//lib/widgets/character/common/ammunition_editor.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';

import 'package:da_roller/widgets/character/common/form_dropdown.dart';
import 'package:da_roller/widgets/character/common/form_input.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/widgets/character/common/ammunition_type_label.dart';

class AmmunitionEditor {
  static Future<AmmunitionStack?> show(
    BuildContext context, {
    AmmunitionStack? existingStack,
  }) async {
    final existingAmmunition = existingStack?.ammunition;

    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final nameController = TextEditingController(
      text: existingAmmunition == null
          ? ''
          : getEquipmentName(
              catalogId: existingAmmunition.catalogId,
              name: existingAmmunition.name,
              languageCode: languageCode,
            ),
    );
    final quantityController = TextEditingController(
      text: (existingStack?.quantity ?? 1).toString(),
    );
    final detailsController = TextEditingController(
      text: existingAmmunition?.details ?? '',
    );

    AmmunitionType? selectedType = existingAmmunition?.type;

    final formKey = GlobalKey<FormState>();

    final screenWidth = MediaQuery.of(context).size.width;
    final contentWidth = (screenWidth - 128).clamp(160.0, 512.0);

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            backgroundColor: AppColors.surfaceRaised,
            title: Text(
              existingStack == null ? l10n.addAmmunition : l10n.editAmmunition,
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
                      const SizedBox(height: 12),
                      FormInput(
                        controller: quantityController,
                        label: l10n.quantityLabel,
                        keyboardType: TextInputType.number,
                        isRequired: true,
                        isInteger: true,
                        minValue: 0,
                      ),
                      const SizedBox(height: 16),
                      FormDropdown<AmmunitionType>(
                        label: l10n.ammunitionType,
                        value: selectedType,
                        items: AmmunitionType.values,
                        itemLabel: (type) => ammunitionTypeLabel(type, l10n),
                        noneLabel: l10n.notSpecified,
                        onChanged: (type) {
                          setDialogState(() {
                            selectedType = type;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      FormInput(
                        controller: detailsController,
                        label: l10n.ammunitionDetails,
                        maxLines: 2,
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
        catalogId: existingAmmunition?.catalogId,
        storedName: existingAmmunition?.name ?? '',
        editedName: nameController.text.trim(),
        languageCode: languageCode,
      );

      return AmmunitionStack(
        id: existingStack?.id,
        ammunition: Ammunition(
          catalogId: resolvedName.catalogId,
          name: resolvedName.name,
          details: detailsController.text.trim(),
          type: selectedType,
        ),
        quantity: int.parse(quantityController.text.trim()),
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        nameController.dispose();
        quantityController.dispose();
        detailsController.dispose();
      });
    }
  }
}
