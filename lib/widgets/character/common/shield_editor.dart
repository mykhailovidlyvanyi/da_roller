//lib/widgets/character/common/shield_editor.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/equipment/shield.dart';

import 'package:da_roller/widgets/character/common/form_input.dart';
import 'package:da_roller/widgets/character/common/cost_input.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';

class ShieldEditor {
  static Future<Shield?> show(
    BuildContext context, {
    Shield? existingShield,
  }) async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final nameController = TextEditingController(
      text: existingShield == null
          ? ''
          : getEquipmentName(
              catalogId: existingShield.catalogId,
              name: existingShield.name,
              languageCode: languageCode,
            ),
    );
    final bonusController = TextEditingController(
      text: existingShield?.defenseBonus.toString() ?? '',
    );
    final costControllers = CostControllers(existingShield?.cost);
    final detailsController = TextEditingController(
      text: existingShield?.details ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final screenWidth = MediaQuery.of(context).size.width;
    final contentWidth = (screenWidth - 128).clamp(160.0, 512.0);

    final bonusField = FormInput(
      controller: bonusController,
      label: l10n.shieldDefenseBonus,
      keyboardType: TextInputType.number,
      isRequired: true,
      isInteger: true,
      minValue: 0,
    );

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.surfaceRaised,
          title: Text(
            existingShield == null ? l10n.addShield : l10n.editShield,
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
                    bonusField,
                    const SizedBox(height: 12),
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
      );

      if (result != true) return null;

      final resolvedName = resolveEditedEquipmentName(
        catalogId: existingShield?.catalogId,
        storedName: existingShield?.name ?? '',
        editedName: nameController.text.trim(),
        languageCode: languageCode,
      );

      return Shield(
        id: existingShield?.id,
        catalogId: resolvedName.catalogId,
        name: resolvedName.name,
        defenseBonus: int.parse(bonusController.text.trim()),
        cost: costControllers.totalCopperCoins ?? 0,
        details: detailsController.text.trim(),
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        nameController.dispose();
        bonusController.dispose();
        costControllers.dispose();
        detailsController.dispose();
      });
    }
  }
}
