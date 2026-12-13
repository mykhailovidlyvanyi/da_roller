//lib/widgets/character/common/form_input.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';

class FormInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType keyboardType;
  final int maxLines;
  final bool isRequired;
  final bool isInteger;
  final int? minValue;

  const FormInput({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.isRequired = false,
    this.isInteger = false,
    this.minValue,
  });

  String? _validate(AppLocalizations l10n, String? value) {
    final text = value?.trim() ?? '';

    if (isRequired && text.isEmpty) {
      return l10n.fieldRequired;
    }

    if (text.isEmpty || !isInteger) {
      return null;
    }

    final number = int.tryParse(text);

    if (number == null) {
      return l10n.enterValidNumber;
    }

    if (minValue != null && number < minValue!) {
      return l10n.minimumValue(minValue!);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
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
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.error),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.error),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      validator: (value) => _validate(context.l10n, value),
    );
  }
}
