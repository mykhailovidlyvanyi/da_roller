//lib/widgets/character/notes_section/notes_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/character/character_info/character_field.dart';

// The player's notes on the character sheet: a text that grows with what
// is written. The section title above names it, so the field has no label.
class NotesSection extends StatefulWidget {
  final String notes;
  final ValueChanged<String> onChanged;

  const NotesSection({super.key, required this.notes, required this.onChanged});

  @override
  State<NotesSection> createState() => _NotesSectionState();
}

class _NotesSectionState extends State<NotesSection> {
  late final _controller = TextEditingController(text: widget.notes);

  @override
  void didUpdateWidget(covariant NotesSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Notes changed elsewhere, such as another character opened. Typing
    // gives back the same text, which keeps the cursor where it is.
    if (_controller.text != widget.notes) {
      _controller.value = TextEditingValue(
        text: widget.notes,
        selection: TextSelection.collapsed(offset: widget.notes.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CharacterField(
      key: const ValueKey('character-notes'),
      label: '',
      controller: _controller,
      hint: context.l10n.characterNotesHint,
      keyboardType: TextInputType.multiline,
      minLines: 4,
      maxLines: null,
      onChanged: widget.onChanged,
    );
  }
}
