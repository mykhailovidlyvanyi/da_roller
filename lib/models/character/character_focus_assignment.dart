//lib/models/character/character_focus_assignment.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/character/character_focus_source.dart';

const _uuid = Uuid();

class CharacterFocusAssignment {
  final String focusId;
  final String? customName;
  final CharacterFocusSource source;

  const CharacterFocusAssignment({
    required this.focusId,
    this.customName,
    required this.source,
  });

  factory CharacterFocusAssignment.custom(String name) {
    return CharacterFocusAssignment(
      focusId: _uuid.v4(),
      customName: name,
      source: const CharacterFocusSource(
        type: CharacterFocusSourceType.custom,
        id: 'manual',
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CharacterFocusAssignment &&
      other.focusId == focusId &&
      other.customName == customName &&
      other.source == source;

  @override
  int get hashCode => Object.hash(focusId, customName, source);
}
