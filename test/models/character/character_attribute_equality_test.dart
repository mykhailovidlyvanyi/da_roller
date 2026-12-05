// test/models/character/character_attribute_equality_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';

CharacterFocusAssignment _focus(
  String focusId, {
  String sourceId = 'soldier',
  CharacterFocusSourceType type = CharacterFocusSourceType.background,
  String? customName,
}) {
  return CharacterFocusAssignment(
    focusId: focusId,
    customName: customName,
    source: CharacterFocusSource(type: type, id: sourceId),
  );
}

void main() {
  group('CharacterFocusSource equality', () {
    test('is equal for the same type and id', () {
      const a = CharacterFocusSource(
        type: CharacterFocusSourceType.background,
        id: 'soldier',
      );
      const b = CharacterFocusSource(
        type: CharacterFocusSourceType.background,
        id: 'soldier',
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('differs by type or id', () {
      const base = CharacterFocusSource(
        type: CharacterFocusSourceType.background,
        id: 'soldier',
      );

      expect(
        base,
        isNot(
          const CharacterFocusSource(
            type: CharacterFocusSourceType.characterClass,
            id: 'soldier',
          ),
        ),
      );
      expect(
        base,
        isNot(
          const CharacterFocusSource(
            type: CharacterFocusSourceType.background,
            id: 'apostate',
          ),
        ),
      );
    });
  });

  group('CharacterFocusAssignment equality', () {
    test('is equal for the same values', () {
      expect(_focus('strength_might'), _focus('strength_might'));
      expect(
        _focus('strength_might').hashCode,
        _focus('strength_might').hashCode,
      );
    });

    test('differs by focus, custom name or source', () {
      final base = _focus('strength_might');

      expect(base, isNot(_focus('strength_climbing')));
      expect(base, isNot(_focus('strength_might', customName: 'Lifting')));
      expect(base, isNot(_focus('strength_might', sourceId: 'apostate')));
    });
  });

  group('CharacterAttribute equality', () {
    CharacterAttribute attribute({
      int? baseValue = 2,
      Map<String, int> bonuses = const {'background': 1},
      List<CharacterFocusAssignment>? focuses,
    }) {
      return CharacterAttribute(
        name: 'STRENGTH',
        baseValue: baseValue,
        bonuses: bonuses,
        focuses: focuses ?? [_focus('strength_might')],
      );
    }

    test('is equal for the same values in new collections', () {
      final a = attribute(bonuses: {'background': 1});
      final b = attribute(bonuses: {'background': 1});

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('ignores bonus order', () {
      final a = attribute(bonuses: {'background': 1, 'background_roll_1': 1});
      final b = attribute(bonuses: {'background_roll_1': 1, 'background': 1});

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('differs by name, base value, bonuses or focuses', () {
      final base = attribute();

      expect(base, isNot(base.copyWith(name: 'MAGIC')));
      expect(base, isNot(attribute(baseValue: 3)));
      expect(base, isNot(base.clearBaseValue()));
      expect(base, isNot(attribute(bonuses: {'background': 2})));
      expect(base, isNot(attribute(bonuses: {})));
      expect(base, isNot(attribute(focuses: [])));
      expect(base, isNot(attribute(focuses: [_focus('strength_climbing')])));
    });

    test('takes focus order into account', () {
      final first = _focus('strength_might');
      final second = _focus('strength_climbing');

      expect(
        attribute(focuses: [first, second]),
        isNot(attribute(focuses: [second, first])),
      );
    });

    test('works as a Set element', () {
      final set = {attribute(), attribute()};

      expect(set, hasLength(1));
    });
  });
}
