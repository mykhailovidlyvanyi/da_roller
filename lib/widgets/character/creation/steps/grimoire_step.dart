//lib/widgets/character/creation/steps/grimoire_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/character_spell_service.dart';

import 'package:da_roller/data/l10n/spell/spell_translations.dart';

import 'package:da_roller/widgets/character/creation/steps/creation_blocks.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';
import 'package:da_roller/widgets/character/spells/spell_list_details.dart';

// The mage's Grimoire step: the grimoire with the chosen spells on top,
// below it the spells the mage can learn and the details of the viewed one.
class GrimoireStep extends StatefulWidget {
  final Character character;
  final ValueChanged<String> onAddSpell;
  final ValueChanged<String> onRemoveSpell;

  const GrimoireStep({
    super.key,
    required this.character,
    required this.onAddSpell,
    required this.onRemoveSpell,
  });

  @override
  State<GrimoireStep> createState() => _GrimoireStepState();
}

class _GrimoireStepState extends State<GrimoireStep> {
  // The spell whose details are shown, or null.
  String? _viewedSpellId;

  void _viewSpell(String spellId) {
    setState(() => _viewedSpellId = spellId);
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final character = widget.character;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 16, 12),
          child: _GrimoireCard(
            spells: CharacterSpellService.knownSpells(character),
            spellName: (spell) => getSpellText(spell.nameId, languageCode),
            viewedSpellId: _viewedSpellId,
            onViewSpell: _viewSpell,
            onRemoveSpell: widget.onRemoveSpell,
          ),
        ),
        Expanded(
          child: SpellListDetails(
            spells: CharacterSpellService.availableSpells(character),
            knownSpellIds: character.spellIds.toSet(),
            viewedSpellId: _viewedSpellId,
            onViewSpell: _viewSpell,
            actionBuilder: (spell) => _buildAction(context, spell),
          ),
        ),
      ],
    );
  }

  Widget _buildAction(BuildContext context, Spell spell) {
    final l10n = context.l10n;
    final character = widget.character;

    if (CharacterSpellService.knowsSpell(character, spell.id)) {
      return OutlinedButton.icon(
        onPressed: () => widget.onRemoveSpell(spell.id),
        icon: const Icon(Icons.remove_circle_outline),
        label: Text(l10n.removeFromGrimoire),
      );
    }

    final canAdd = CharacterSpellService.canAddSpell(character, spell.id);

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: canAdd ? () => widget.onAddSpell(spell.id) : null,
          icon: const Icon(Icons.add),
          label: Text(l10n.addToGrimoire),
        ),
        if (!canAdd) Text(l10n.grimoireFullHint),
      ],
    );
  }
}

// The grimoire: how many spells are still to add and the added ones.
// Tapping a spell shows its details, its delete icon removes it.
class _GrimoireCard extends StatelessWidget {
  final List<Spell> spells;
  final String Function(Spell spell) spellName;
  final String? viewedSpellId;
  final ValueChanged<String> onViewSpell;
  final ValueChanged<String> onRemoveSpell;

  const _GrimoireCard({
    required this.spells,
    required this.spellName,
    required this.viewedSpellId,
    required this.onViewSpell,
    required this.onRemoveSpell,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const count = CharacterSpellService.startingSpellCount;

    return CreationBlockCard(
      title: l10n.grimoire,
      children: [
        CreationChoiceStatus(
          isSelected: spells.length >= count,
          pendingMessage: l10n.chooseSpellsToContinue(count, spells.length),
          selectedMessage: l10n.grimoireComplete,
        ),
        const SizedBox(height: 12),
        // A hidden chip keeps the row as tall as a row of chips, so the
        // card does not change its height when the first spell is added.
        Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Visibility(
              visible: false,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: ExcludeSemantics(
                child: _buildChip(label: '', onDeleted: () {}),
              ),
            ),
            if (spells.isEmpty)
              Text(l10n.grimoireEmpty)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: spells.map((spell) {
                  return _buildChip(
                    key: ValueKey('grimoire_spell_${spell.id}'),
                    label: spellName(spell),
                    isSelected: spell.id == viewedSpellId,
                    onPressed: () => onViewSpell(spell.id),
                    onDeleted: () => onRemoveSpell(spell.id),
                    deleteTooltip: l10n.removeFromGrimoire,
                  );
                }).toList(),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildChip({
    Key? key,
    required String label,
    bool isSelected = false,
    VoidCallback? onPressed,
    required VoidCallback onDeleted,
    String? deleteTooltip,
  }) {
    return InputChip(
      key: key,
      avatar: const Icon(Icons.auto_stories_outlined, size: 18),
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      onPressed: onPressed,
      onDeleted: onDeleted,
      deleteButtonTooltipMessage: deleteTooltip,
    );
  }
}
