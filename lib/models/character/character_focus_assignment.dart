//lib/models/character/character_focus_assignment.dart

import 'package:da_roller/models/character/character_focus_source.dart';

const _manualSource = CharacterFocusSource(
  type: CharacterFocusSourceType.custom,
  id: 'manual',
);

class CharacterFocusAssignment {
  final String focusId;
  final CharacterFocusSource source;

  const CharacterFocusAssignment({required this.focusId, required this.source});

  // A catalog focus the player picked on the character sheet.
  factory CharacterFocusAssignment.manual(String focusId) {
    return CharacterFocusAssignment(focusId: focusId, source: _manualSource);
  }

  @override
  bool operator ==(Object other) =>
      other is CharacterFocusAssignment &&
      other.focusId == focusId &&
      other.source == source;

  @override
  int get hashCode => Object.hash(focusId, source);
}
