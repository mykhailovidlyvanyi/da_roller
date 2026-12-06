//lib/widgets/character/creation/steps/attributes_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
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
          return _buildHint(context, rolledCount, attributes.length);
        }

        final index = itemIndex - 1;
        final attribute = attributes[index];

        final focusNames = attribute.focuses
            .map((focus) => _getFocusName(focus, languageCode))
            .toList();

        return ListTile(
          title: Text(getAttributeName(attribute.name, languageCode)),
          subtitle: focusNames.isEmpty ? null : Text(focusNames.join(', ')),
          trailing: attribute.baseValue != null
              ? Text(
                  attribute.value.toString(),
                  style: Theme.of(context).textTheme.titleLarge,
                )
              : DiceRollButton(
                  diceCount: 3,
                  subject: getAttributeName(attribute.name, languageCode),
                  isRolling: rollingAttributeIndex == index,
                  onPressed: isRolling ? null : () => onRollAttribute(index),
                ),
        );
      },
    );
  }

  Widget _buildHint(BuildContext context, int rolledCount, int totalCount) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.attributesHint),
          const SizedBox(height: 4),
          Text(
            l10n.attributesRolledCount(rolledCount, totalCount),
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
