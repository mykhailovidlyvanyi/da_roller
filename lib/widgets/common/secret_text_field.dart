import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

// A field for a key or a PIN: what is typed shows as asterisks until the
// player asks to see it with the button at the side.
class SecretTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;

  // The field the keyboard goes on to. Without it the next in line would be
  // the button at the side.
  final FocusNode? nextField;

  final String label;
  final String hint;
  final String? error;
  final bool enabled;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onSubmitted;

  const SecretTextField({
    super.key,
    required this.controller,
    this.focusNode,
    this.nextField,
    required this.label,
    required this.hint,
    this.error,
    this.enabled = true,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
  });

  @override
  State<SecretTextField> createState() => _SecretTextFieldState();
}

class _SecretTextFieldState extends State<SecretTextField> {
  bool _isShown = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      obscureText: !_isShown,
      obscuringCharacter: '*',
      autocorrect: false,
      enableSuggestions: false,
      textCapitalization: widget.textCapitalization,
      textInputAction: widget.nextField == null ? null : TextInputAction.next,
      onEditingComplete: widget.nextField?.requestFocus,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        // Keeps the hint in sight before the field is tapped.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintText: widget.hint,
        hintStyle: const TextStyle(color: AppColors.muted),
        errorText: widget.error,
        errorMaxLines: 3,
        suffixIcon: IconButton(
          tooltip: _isShown ? l10n.hideSecret : l10n.showSecret,
          icon: Icon(_isShown ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _isShown = !_isShown),
        ),
      ),
    );
  }
}
