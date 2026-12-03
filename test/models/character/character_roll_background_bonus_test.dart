//test/models/character/character_roll_background_bonus_test.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CharacterRollBackgroundBonus', () {
    group('diceResults', () {
      test('accepts exactly two valid dice results', () {
        final bonus = CharacterRollBackgroundBonus.attribute(
          attribute: 'STRENGTH',
          bonus: 1,
          diceResults: [2, 5],
        );

        expect(bonus.diceResults, [2, 5]);
        expect(bonus.diceSum, 7);
      });

      test('throws ArgumentError when fewer than two dice are provided', () {
        expect(
          () => CharacterRollBackgroundBonus.attribute(
            attribute: 'STRENGTH',
            bonus: 1,
            diceResults: [3],
          ),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError when more than two dice are provided', () {
        expect(
          () => CharacterRollBackgroundBonus.attribute(
            attribute: 'STRENGTH',
            bonus: 1,
            diceResults: [2, 3, 4],
          ),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError when a die result is below 1', () {
        expect(
          () => CharacterRollBackgroundBonus.attribute(
            attribute: 'STRENGTH',
            bonus: 1,
            diceResults: [0, 4],
          ),
          throwsArgumentError,
        );
      });

      test('throws ArgumentError when a die result is above 6', () {
        expect(
          () => CharacterRollBackgroundBonus.attribute(
            attribute: 'STRENGTH',
            bonus: 1,
            diceResults: [3, 7],
          ),
          throwsArgumentError,
        );
      });

      test('does not allow modifying dice results', () {
        final bonus = CharacterRollBackgroundBonus.attribute(
          attribute: 'STRENGTH',
          bonus: 1,
          diceResults: [2, 5],
        );

        expect(() => bonus.diceResults.add(3), throwsUnsupportedError);
      });
    });

    group('hasSameBonusAs', () {
      test(
        'recognizes identical attribute bonuses despite case differences',
        () {
          final first = CharacterRollBackgroundBonus.attribute(
            attribute: 'STRENGTH',
            bonus: 1,
            diceResults: [1, 1],
          );
          final second = CharacterRollBackgroundBonus.attribute(
            attribute: 'strength',
            bonus: 1,
            diceResults: [3, 4],
          );

          expect(first.hasSameBonusAs(second), isTrue);
        },
      );

      test('recognizes different attribute bonuses as different', () {
        final first = CharacterRollBackgroundBonus.attribute(
          attribute: 'STRENGTH',
          bonus: 1,
          diceResults: [1, 1],
        );
        final second = CharacterRollBackgroundBonus.attribute(
          attribute: 'STRENGTH',
          bonus: 2,
          diceResults: [3, 4],
        );

        expect(first.hasSameBonusAs(second), isFalse);
      });

      test('recognizes different attributes as different bonuses', () {
        final first = CharacterRollBackgroundBonus.attribute(
          attribute: 'STRENGTH',
          bonus: 1,
          diceResults: [1, 1],
        );
        final second = CharacterRollBackgroundBonus.attribute(
          attribute: 'COMMUNICATION',
          bonus: 1,
          diceResults: [3, 4],
        );

        expect(first.hasSameBonusAs(second), isFalse);
      });

      test('recognizes identical focus bonuses', () {
        final first = CharacterRollBackgroundBonus.focus(
          focusId: 'strength_axes',
          diceResults: [1, 2],
        );
        final second = CharacterRollBackgroundBonus.focus(
          focusId: 'strength_axes',
          diceResults: [5, 6],
        );

        expect(first.hasSameBonusAs(second), isTrue);
      });

      test('recognizes different focus bonuses as different', () {
        final first = CharacterRollBackgroundBonus.focus(
          focusId: 'strength_axes',
          diceResults: [1, 2],
        );
        final second = CharacterRollBackgroundBonus.focus(
          focusId: 'strength_driving',
          diceResults: [5, 6],
        );

        expect(first.hasSameBonusAs(second), isFalse);
      });

      test('recognizes identical languages despite case and whitespace', () {
        final first = CharacterRollBackgroundBonus.language(
          language: 'Elven',
          diceResults: [1, 2],
        );
        final second = CharacterRollBackgroundBonus.language(
          language: ' elven ',
          diceResults: [5, 6],
        );

        expect(first.hasSameBonusAs(second), isTrue);
      });

      test('recognizes different languages as different bonuses', () {
        final first = CharacterRollBackgroundBonus.language(
          language: 'Elven',
          diceResults: [1, 2],
        );
        final second = CharacterRollBackgroundBonus.language(
          language: 'Dwarven',
          diceResults: [5, 6],
        );

        expect(first.hasSameBonusAs(second), isFalse);
      });

      test('recognizes identical weapon proficiencies', () {
        final weaponGroup = WeaponGroup.values.first;
        final first = CharacterRollBackgroundBonus.weaponProficiency(
          weaponGroup: weaponGroup,
          diceResults: [1, 2],
        );
        final second = CharacterRollBackgroundBonus.weaponProficiency(
          weaponGroup: weaponGroup,
          diceResults: [5, 6],
        );

        expect(first.hasSameBonusAs(second), isTrue);
      });

      test('recognizes different weapon proficiencies as different', () {
        if (WeaponGroup.values.length < 2) {
          return;
        }

        final first = CharacterRollBackgroundBonus.weaponProficiency(
          weaponGroup: WeaponGroup.values[0],
          diceResults: [1, 2],
        );
        final second = CharacterRollBackgroundBonus.weaponProficiency(
          weaponGroup: WeaponGroup.values[1],
          diceResults: [5, 6],
        );

        expect(first.hasSameBonusAs(second), isFalse);
      });

      test('recognizes bonuses of different types as different', () {
        final attributeBonus = CharacterRollBackgroundBonus.attribute(
          attribute: 'STRENGTH',
          bonus: 1,
          diceResults: [1, 1],
        );
        final focusBonus = CharacterRollBackgroundBonus.focus(
          focusId: 'strength_axes',
          diceResults: [1, 1],
        );

        expect(attributeBonus.hasSameBonusAs(focusBonus), isFalse);
      });
    });
  });
}
