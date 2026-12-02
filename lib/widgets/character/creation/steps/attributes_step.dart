//lib/widgets/character/creation/steps/attributes_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';

import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';

class AttributesStep extends StatelessWidget {
  final Character character;
  final bool isRolling;
  final ValueChanged<int> onRollAttribute;

  const AttributesStep({
    super.key,
    required this.character,
    required this.isRolling,
    required this.onRollAttribute,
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

    return ListView.builder(
      itemCount: character.attributes.length,
      itemBuilder: (context, index) {
        final attribute = character.attributes[index];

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
              : IconButton(
                  onPressed: isRolling ? null : () => onRollAttribute(index),
                  icon: const Text('🎲'),
                  tooltip: 'Roll ${attribute.name}',
                ),
        );
      },
    );
  }
}
