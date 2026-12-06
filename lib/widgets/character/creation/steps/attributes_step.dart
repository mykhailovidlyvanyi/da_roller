//lib/widgets/character/creation/steps/attributes_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';

import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';

class AttributesStep extends StatelessWidget {
  final Character character;
  // True while any roll is in progress; all roll buttons are disabled.
  final bool isRolling;
  // The attribute being rolled; its button shows the rolling state.
  final int? rollingAttributeIndex;
  final ValueChanged<int> onRollAttribute;

  const AttributesStep({
    super.key,
    required this.character,
    required this.isRolling,
    required this.onRollAttribute,
    this.rollingAttributeIndex,
  });

  String _getFocusName(
    CharacterFocusAssignment assignment,
    String languageCode,
  ) {
    if (assignment.customName != null) {
      return assignment.customName!;
    }

    for (final focus in focuses) {
      if (focus.id == assignment.focusId) {
        return getCharacterFocusName(focus.id, languageCode);
      }
    }

    return assignment.focusId;
  }

  // STRENGTH -> Strength
  String _formatAttributeName(String name) {
    if (name.isEmpty) return name;

    return '${name[0].toUpperCase()}${name.substring(1).toLowerCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    final attributes = character.attributes;
    final rolledCount = attributes
        .where((attribute) => attribute.baseValue != null)
        .length;

    return ListView.builder(
      padding: const EdgeInsets.only(top: 16),
      // The first item is the hint above the attributes.
      itemCount: attributes.length + 1,
      itemBuilder: (context, itemIndex) {
        if (itemIndex == 0) {
          return _buildHint(rolledCount, attributes.length);
        }

        final index = itemIndex - 1;
        final attribute = attributes[index];

        final focusNames = attribute.focuses
            .map((focus) => _getFocusName(focus, languageCode))
            .toList();

        return ListTile(
          title: Text(attribute.name),
          subtitle: focusNames.isEmpty ? null : Text(focusNames.join(', ')),
          trailing: attribute.baseValue != null
              ? Text(
                  attribute.value.toString(),
                  style: Theme.of(context).textTheme.titleLarge,
                )
              : DiceRollButton(
                  diceCount: 3,
                  subject: _formatAttributeName(attribute.name),
                  isRolling: rollingAttributeIndex == index,
                  onPressed: isRolling ? null : () => onRollAttribute(index),
                ),
        );
      },
    );
  }

  Widget _buildHint(int rolledCount, int totalCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Roll 3d6 for each attribute. The total sets the attribute value.',
          ),
          const SizedBox(height: 4),
          Text(
            '$rolledCount of $totalCount rolled',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
