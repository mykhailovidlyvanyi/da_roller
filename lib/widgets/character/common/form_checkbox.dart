//lib/widgets/character/common/form_checkbox.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

/// Labelled checkbox for an item editor form.
class FormCheckbox extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const FormCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppColors.action,
      checkColor: AppColors.onAction,
      value: value,
      onChanged: (checked) => onChanged(checked ?? false),
      title: Text(
        label,
        style: const TextStyle(color: AppColors.foreground, fontSize: 14),
      ),
    );
  }
}
