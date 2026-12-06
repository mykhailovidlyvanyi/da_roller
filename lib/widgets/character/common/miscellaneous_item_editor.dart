//lib/widgets/character/common/miscellaneous_item_editor.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';

import 'package:da_roller/widgets/character/common/form_input.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';

class MiscellaneousItemEditor {
  static Future<MiscellaneousItem?> show(
    BuildContext context, {
    MiscellaneousItem? existingItem,
  }) async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final nameController = TextEditingController(
      text: existingItem == null
          ? ''
          : getEquipmentName(
              catalogId: existingItem.catalogId,
              name: existingItem.name,
              languageCode: languageCode,
            ),
    );
    final quantityController = TextEditingController(
      text: (existingItem?.quantity ?? 1).toString(),
    );
    final costController = TextEditingController(
      text: existingItem?.cost?.toString() ?? '',
    );
    final detailsController = TextEditingController(
      text: existingItem?.details ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final screenWidth = MediaQuery.of(context).size.width;
    final contentWidth = (screenWidth - 128).clamp(160.0, 512.0);
    final isWide = contentWidth >= 440;

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          title: Text(
            existingItem == null
                ? l10n.addMiscellaneousItem
                : l10n.editMiscellaneousItem,
            style: const TextStyle(color: Colors.white, fontSize: 18),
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
                          Expanded(
                            child: FormInput(
                              controller: quantityController,
                              label: l10n.quantityLabel,
                              keyboardType: TextInputType.number,
                              isRequired: true,
                              isInteger: true,
                              minValue: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FormInput(
                              controller: costController,
                              label: l10n.cost,
                              keyboardType: TextInputType.number,
                              isInteger: true,
                              minValue: 0,
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          FormInput(
                            controller: quantityController,
                            label: l10n.quantityLabel,
                            keyboardType: TextInputType.number,
                            isRequired: true,
                            isInteger: true,
                            minValue: 1,
                          ),
                          const SizedBox(height: 8),
                          FormInput(
                            controller: costController,
                            label: l10n.cost,
                            keyboardType: TextInputType.number,
                            isInteger: true,
                            minValue: 0,
                          ),
                        ],
                      ),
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
                style: const TextStyle(color: Colors.white54),
              ),
            ),
            TextButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                l10n.save,
                style: const TextStyle(color: Colors.greenAccent),
              ),
            ),
          ],
        ),
      );

      if (result != true) return null;

      final resolvedName = resolveEditedEquipmentName(
        catalogId: existingItem?.catalogId,
        storedName: existingItem?.name ?? '',
        editedName: nameController.text.trim(),
        languageCode: languageCode,
      );

      return MiscellaneousItem(
        id: existingItem?.id,
        catalogId: resolvedName.catalogId,
        name: resolvedName.name,
        quantity: int.parse(quantityController.text.trim()),
        cost: int.tryParse(costController.text.trim()),
        details: detailsController.text.trim(),
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        nameController.dispose();
        quantityController.dispose();
        costController.dispose();
        detailsController.dispose();
      });
    }
  }
}
