//lib/models/character/character_focus_assignment.dart

import 'package:da_roller/models/character/character_focus_source.dart';

const _manualSource = CharacterFocusSource(
  type: CharacterFocusSourceType.custom,
  id: 'manual',
);

class CharacterFocusAssignment {
  // A focus adds this to tests of its attribute.
  static const int baseBonus = 2;

  // Bonus of a focus improved from level 11 on.
  static const int improvedBonus = 3;

  final String focusId;
  final CharacterFocusSource source;

  // True once the focus is improved. Improving focuses comes with level up.
  final bool isImproved;

  const CharacterFocusAssignment({
    required this.focusId,
    required this.source,
    this.isImproved = false,
  });

  // A catalog focus the player picked on the character sheet.
  factory CharacterFocusAssignment.manual(String focusId) {
    return CharacterFocusAssignment(focusId: focusId, source: _manualSource);
  }

  int get bonus => isImproved ? improvedBonus : baseBonus;

  CharacterFocusAssignment copyWith({bool? isImproved}) {
    return CharacterFocusAssignment(
      focusId: focusId,
      source: source,
      isImproved: isImproved ?? this.isImproved,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CharacterFocusAssignment &&
      other.focusId == focusId &&
      other.source == source &&
      other.isImproved == isImproved;

  @override
  int get hashCode => Object.hash(focusId, source, isImproved);
}
