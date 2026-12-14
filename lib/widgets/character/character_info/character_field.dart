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

  // Lines the field shows: one by default. A null maxLines lets it grow
  // with the text.
  final int? minLines;
  final int? maxLines;
  final ValueChanged<String>? onChanged;

  const CharacterField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.horizontal = false,
    this.readOnly = false,
    this.minLines,
    this.maxLines = 1,
    this.onChanged,
  });

  // Room around the field text.
  static const EdgeInsets contentPadding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 14,
  );

  // Width of a label before its field, and the gap after it.
  static const double labelWidth = 105;
  static const double labelGap = 12;

  static Widget labelText(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 10,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // The look of the field box, shared with CharacterToggleField.
  static InputDecoration decoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.disabled, fontSize: 14),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: contentPadding,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  static const TextStyle textStyle = TextStyle(
    color: AppColors.foreground,
    fontSize: 15,
  );

  // Puts the label before the field, or above it in a narrow space or when
  // not [horizontal]. Shared with CharacterToggleField.
  static Widget layout({
    required String label,
    required Widget field,
    required bool horizontal,
  }) {
    final labelWidget = label.isEmpty
        ? const SizedBox.shrink()
        : labelText(label);

    if (horizontal) {
      return LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 220) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label.isNotEmpty) ...[
                  labelWidget,
                  const SizedBox(height: 8),
                ],
                field,
              ],
            );
          }

          return Row(
            children: [
              SizedBox(width: labelWidth, child: labelWidget),
              const SizedBox(width: labelGap),
              Expanded(child: field),
            ],
          );
        },
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[labelWidget, const SizedBox(height: 8)],
        field,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return layout(
      label: label,
      horizontal: horizontal,
      field: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: keyboardType,
        readOnly: readOnly,
        minLines: minLines,
        maxLines: maxLines,
        style: textStyle,
        decoration: decoration(hint: hint),
      ),
    );
  }
}
