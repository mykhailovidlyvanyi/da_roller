//lib/widgets/character/talents_section/talent_focuses.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/services/talents/talent_focus_service.dart';
import 'package:da_roller/widgets/character/common/talent_focus_picker.dart';

// The focuses chosen for the talents that reroll failed tests, a line for
// each talent. A talent with a focus still to choose has a button for it: an
// NPC gets its talents without the choice, and a hero may learn the second
// lore focus later than Lore (Master).
class TalentFocuses extends StatelessWidget {
  final Character character;
  final ValueChanged<Character>? onChanged;

  const TalentFocuses({
    super.key,
    required this.character,
    required this.onChanged,
  });

  static bool isNeededFor(Character character) =>
      TalentFocusService.talentIds(character).any(
        (id) =>
            TalentFocusService.chosen(character, id).isNotEmpty ||
            TalentFocusService.missingCount(character, id) > 0,
      );

  Future<void> _choose(BuildContext context, String talentId) async {
    final focusIds = await showDialog<List<String>>(
      context: context,
      builder: (_) =>
          _TalentFocusDialog(character: character, talentId: talentId),
    );

    if (focusIds == null || !context.mounted) return;

    onChanged?.call(
      TalentFocusService.addFocuses(character, talentId, focusIds),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final talentId in TalentFocusService.talentIds(character))
          ..._lines(context, talentId),
      ],
    );
  }

  List<Widget> _lines(BuildContext context, String talentId) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final talent = getTalentName('talent.$talentId.name', languageCode);
    final chosen = TalentFocusService.chosen(character, talentId);
    final missing = TalentFocusService.missingCount(character, talentId);

    return [
      if (chosen.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.talentFocusesChosen(
              talent,
              chosen
                  .map((id) => getCharacterFocusName(id, languageCode))
                  .join(', '),
            ),
          ),
        ),
      if (missing > 0 && onChanged != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: OutlinedButton(
            key: ValueKey('talent-focus-choose-$talentId'),
            onPressed: () => _choose(context, talentId),
            child: Text(l10n.talentFocusesMissing(missing, talent)),
          ),
        ),
    ];
  }
}

class _TalentFocusDialog extends StatefulWidget {
  final Character character;
  final String talentId;

  const _TalentFocusDialog({required this.character, required this.talentId});

  @override
  State<_TalentFocusDialog> createState() => _TalentFocusDialogState();
}

class _TalentFocusDialogState extends State<_TalentFocusDialog> {
  List<String> _selected = const [];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isValid = TalentFocusService.isChoiceValid(
      widget.character,
      widget.talentId,
      _selected,
    );

    return AlertDialog(
      title: Text(
        getTalentName(
          'talent.${widget.talentId}.name',
          Localizations.localeOf(context).languageCode,
        ),
      ),
      content: SingleChildScrollView(
        child: TalentFocusPicker(
          character: widget.character,
          talentId: widget.talentId,
          selectedFocusIds: _selected,
          onChanged: (focusIds) => setState(() => _selected = focusIds),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          key: const ValueKey('talent-focus-save'),
          onPressed: isValid
              ? () => Navigator.of(context).pop(_selected)
              : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
