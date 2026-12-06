//lib/widgets/character/creation/steps/goals_and_relationships_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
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
          _buildGoalsField(context.l10n),
          const SizedBox(height: 24),
          _buildRelationshipsField(context.l10n),
        ],
      ),
    );
  }

  Widget _buildGoalsField(AppLocalizations l10n) {
    return TextFormField(
      key: const ValueKey('character-goals'),
      initialValue: info.goals,
      decoration: InputDecoration(
        labelText: l10n.goalsLabel,
        hintText: l10n.goalsHint,
        helperText: l10n.goalsHelper,
        border: const OutlineInputBorder(),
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

  Widget _buildRelationshipsField(AppLocalizations l10n) {
    return TextFormField(
      key: const ValueKey('character-relationships'),
      initialValue: info.relationships,
      decoration: InputDecoration(
        labelText: l10n.relationshipsLabel,
        hintText: l10n.relationshipsHint,
        helperText: l10n.relationshipsHelper,
        border: const OutlineInputBorder(),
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
