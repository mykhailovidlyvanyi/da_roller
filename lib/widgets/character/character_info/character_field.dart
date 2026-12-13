//lib/widgets/character/character_info/character_field.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

class CharacterField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final bool horizontal;
  final bool readOnly;
  final ValueChanged<String>? onChanged;

  const CharacterField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.horizontal = false,
    this.readOnly = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final labelWidget = label.isEmpty
        ? const SizedBox.shrink()
        : Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          );

    final fieldWidget = TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      readOnly: readOnly,
      style: const TextStyle(color: AppColors.foreground, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.disabled, fontSize: 14),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );

    if (horizontal) {
      return LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 220) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label.isNotEmpty) ...[
                  labelWidget,
                  const SizedBox(height: 8),
                ],
                fieldWidget,
              ],
            );
          }

          return Row(
            children: [
              SizedBox(width: 105, child: labelWidget),
              const SizedBox(width: 12),
              Expanded(child: fieldWidget),
            ],
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[labelWidget, const SizedBox(height: 8)],
        fieldWidget,
      ],
    );
  }
}
