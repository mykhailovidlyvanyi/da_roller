//lib/widgets/character/common/two_handed_checkbox.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';

/// Checkbox for whether a weapon is used with both hands.
class TwoHandedCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const TwoHandedCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: Colors.greenAccent,
      checkColor: Colors.black,
      value: value,
      onChanged: (checked) => onChanged(checked ?? false),
      title: Text(
        context.l10n.twoHandedWeapon,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }
}
