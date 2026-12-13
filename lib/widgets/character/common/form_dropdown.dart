//lib/widgets/character/common/form_dropdown.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';

class FormDropdown<T extends Enum> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;

  /// When set, a first item with this label lets the user choose no value.
  final String? noneLabel;

  const FormDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.noneLabel,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      dropdownColor: AppColors.surfaceRaised,
      style: const TextStyle(color: AppColors.foreground, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.disabled),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.muted),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      hint: Text(
        context.l10n.select,
        style: const TextStyle(color: AppColors.faint),
      ),
      iconEnabledColor: AppColors.muted,
      items: [
        if (noneLabel != null)
          DropdownMenuItem<T>(value: null, child: Text(noneLabel!)),
        ...items.map((item) {
          return DropdownMenuItem<T>(value: item, child: Text(itemLabel(item)));
        }),
      ],
      onChanged: onChanged,
    );
  }
}
