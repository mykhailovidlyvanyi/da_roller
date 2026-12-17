//lib/widgets/character/character_info/character_info_block.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';

// A card of the hero's title line that looks like a CombatStatCard, but grows
// with its text. A block without a label is a mark, such as Grey Warden.
class CharacterInfoBlock extends StatelessWidget {
  final String? label;
  final String? value;

  // The field of a block the player types in.
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  const CharacterInfoBlock({super.key, this.label, required String this.value})
    : controller = null,
      onChanged = null;

  // A block with a number the player types in.
  const CharacterInfoBlock.field({
    super.key,
    required String this.label,
    required TextEditingController this.controller,
    required this.onChanged,
  }) : value = null;

  // The width of the cards of the combat block.
  static const double _labelledWidth = 145;

  // Room for a six-digit number.
  static const double _fieldWidth = 60;

  Widget _field() {
    return SizedBox(
      width: _fieldWidth,
      height: CombatStatCard.fieldHeight,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: CombatStatCard.fieldStyle,
        decoration: CombatStatCard.fieldDecoration,
      ),
    );
  }

  Widget _value(String value) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: label == null ? 0 : 52),
      child: Text(
        value,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: CombatStatCard.valueStyle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = this.value;

    return IntrinsicWidth(
      child: Container(
        constraints: BoxConstraints(
          minWidth: label == null ? 0 : _labelledWidth,
        ),
        padding: CombatStatCard.padding,
        decoration: CombatStatCard.decoration,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (label case final label?) ...[
              Text(label, style: CombatStatCard.titleStyle),
              const SizedBox(width: 8),
            ],
            if (value == null) _field() else Flexible(child: _value(value)),
          ],
        ),
      ),
    );
  }
}
