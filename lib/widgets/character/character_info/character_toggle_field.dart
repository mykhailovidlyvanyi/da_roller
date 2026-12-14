//lib/widgets/character/character_info/character_toggle_field.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/character_info/character_field.dart';

// A yes or no field of the character info: the label before a narrow box
// that holds only the switch, as wide as the label of a CharacterField.
// The box is as tall as a CharacterField box. A tap anywhere on the box
// switches it.
class CharacterToggleField extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  // Room for the switch at the height of a line of field text, with the
  // field padding on both sides.
  static const double boxWidth = 72;

  const CharacterToggleField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: CharacterField.labelWidth,
          child: CharacterField.labelText(label),
        ),
        const SizedBox(width: CharacterField.labelGap),
        SizedBox(
          width: boxWidth,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(!value),
              child: Stack(
                children: [
                  // An empty field draws the box and gives it the height of
                  // every other field.
                  IgnorePointer(
                    child: ExcludeSemantics(
                      child: TextField(
                        readOnly: true,
                        canRequestFocus: false,
                        style: CharacterField.textStyle,
                        decoration: CharacterField.decoration(),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: CharacterField.contentPadding,
                      child: FittedBox(
                        alignment: Alignment.center,
                        child: Switch(
                          value: value,
                          onChanged: onChanged,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
