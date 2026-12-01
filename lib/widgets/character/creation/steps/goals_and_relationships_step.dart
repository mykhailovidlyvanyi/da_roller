//lib/widgets/character/creation/steps/goals_and_relationships_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_info.dart';

class GoalsAndRelationshipsStep extends StatelessWidget {
  final CharacterInfo info;
  final ValueChanged<CharacterInfo> onChanged;

  const GoalsAndRelationshipsStep({
    super.key,
    required this.info,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildGoalsField(),
          const SizedBox(height: 24),
          _buildRelationshipsField(),
        ],
      ),
    );
  }

  Widget _buildGoalsField() {
    return TextFormField(
      key: const ValueKey('character-goals'),
      initialValue: info.goals,
      decoration: const InputDecoration(
        labelText: 'Goals',
        hintText: 'What does your character want to achieve?',
        helperText:
            'Consider short-term and long-term goals. '
            'At least three goals are recommended.',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      minLines: 4,
      maxLines: 8,
      textCapitalization: TextCapitalization.sentences,
      onChanged: (value) {
        onChanged(info.copyWith(goals: value));
      },
    );
  }

  Widget _buildRelationshipsField() {
    return TextFormField(
      key: const ValueKey('character-relationships'),
      initialValue: info.relationships,
      decoration: const InputDecoration(
        labelText: 'Relationships',
        hintText: 'Describe your character\'s connections...',
        helperText:
            'Think about bonds with other party members '
            'and important people in your character\'s life.',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      minLines: 4,
      maxLines: 8,
      textCapitalization: TextCapitalization.sentences,
      onChanged: (value) {
        onChanged(info.copyWith(relationships: value));
      },
    );
  }
}
