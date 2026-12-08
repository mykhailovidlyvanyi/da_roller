// test/models/character/character_focus_assignment_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_focus_assignment.dart';

void main() {
  group('CharacterFocusAssignment', () {
    test('a focus gives +2', () {
      final focus = CharacterFocusAssignment.manual('dexterity_bows');

      expect(focus.isImproved, isFalse);
      expect(focus.bonus, 2);
    });

    test('an improved focus gives +3', () {
      final focus = CharacterFocusAssignment.manual('dexterity_bows')
          .copyWith(isImproved: true);

      expect(focus.bonus, 3);
    });

    test('copyWith keeps the focus and its source', () {
      final focus = CharacterFocusAssignment.manual('dexterity_bows');
      final improved = focus.copyWith(isImproved: true);

      expect(improved.focusId, focus.focusId);
      expect(improved.source, focus.source);
      expect(improved.copyWith(), improved);
    });

    test('an improved focus is not equal to the same plain focus', () {
      final focus = CharacterFocusAssignment.manual('dexterity_bows');

      expect(focus.copyWith(isImproved: true), isNot(focus));
      expect(focus.copyWith(isImproved: false), focus);
      expect(focus.copyWith(isImproved: false).hashCode, focus.hashCode);
    });
  });
}
