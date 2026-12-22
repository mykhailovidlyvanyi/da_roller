//test/services/character_status_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/character_status_service.dart';

void main() {
  group('shares', () {
    // The example of the design: 20 max Health and 20 bonus.
    test('follow the damage through the bonus into the Health', () {
      final combat = CharacterCombat(
        maxHealth: 20,
        currentHealth: 20,
        bonusHealth: 20,
      );
      BarShares shares() => CharacterStatusService.shares(
        current: combat.currentHealth,
        bonus: combat.bonusHealth,
        max: combat.maxHealth,
      );

      expect(shares(), (current: 0.5, bonus: 0.5));
      combat.takeDamage(15);
      expect(shares(), (current: 0.8, bonus: 0.2));
      combat.takeDamage(10);
      expect(shares(), (current: 0.75, bonus: 0));
    });

    test('show what is lost with a bonus too', () {
      final shares = CharacterStatusService.shares(
        current: 10,
        bonus: 5,
        max: 20,
      );
      expect(shares, (current: 0.4, bonus: 0.2));
    });

    test('are empty without any maximum', () {
      expect(CharacterStatusService.shares(current: 0, bonus: 0, max: 0), (
        current: 0,
        bonus: 0,
      ));
    });
  });

  group('turnLeft', () {
    test('and the metres follow the Speed a stat block sets', () {
      final hero = Character(combat: CharacterCombat(isInEncounter: true));
      hero.combat.useAction(ActionCost.minor);
      hero.combat.payMeters(12, ActionCost.minor);

      expect(
        CharacterStatusService.turnLeft(hero, speedOverride: 12).minor,
        closeTo(1 / 3, 1e-9),
      );
      expect(
        CharacterStatusService.turnLeft(hero, speedOverride: 24).minor,
        closeTo(1 / 6, 1e-9),
      );
    });

    // Speed 10.
    double left(void Function(CharacterCombat combat, Character hero) act) {
      final combat = CharacterCombat(isInEncounter: true);
      final hero = Character(level: 1, combat: combat);
      act(combat, hero);
      final left = CharacterStatusService.turnLeft(hero);
      return left.major + left.minor;
    }

    void Function(CharacterCombat, Character) walk(int meters) =>
        (combat, hero) =>
            combat.walk(meters, CharacterActionsService.moveAllowance(hero)!);

    test('is whole out of an encounter and on a new turn', () {
      final peace = CharacterStatusService.turnLeft(Character(level: 1));
      expect(peace.major, closeTo(2 / 3, .001));
      expect(peace.minor, closeTo(1 / 3, .001));
      expect(left((_, _) {}), 1);
    });

    test('loses two thirds for a major action and one for a minor', () {
      expect(
        left((c, _) => c.useAction(ActionCost.minor)),
        closeTo(2 / 3, .001),
      );
      expect(
        left((c, _) => c.useAction(ActionCost.major)),
        closeTo(1 / 3, .001),
      );
      expect(
        left(
          (c, _) => c
            ..useAction(ActionCost.major)
            ..useAction(ActionCost.minor)
            ..useAction(ActionCost.minor),
        ),
        0,
      );
    });

    test('is over after two minor actions, but for the rest of a move', () {
      expect(
        left(
          (c, _) => c
            ..useAction(ActionCost.minor)
            ..useAction(ActionCost.minor),
        ),
        0,
      );
      expect(
        left((combat, hero) {
          walk(5)(combat, hero);
          combat.useAction(ActionCost.minor);
        }),
        closeTo(1 / 6, .001),
      );
    });

    test('loses only the walked part of a move', () {
      expect(left(walk(5)), closeTo(2 / 3 + 1 / 6, .001));
      expect(left(walk(10)), closeTo(2 / 3, .001));
      expect(left(walk(15)), closeTo(1 / 3 + 1 / 6, .001));
      expect(left(walk(20)), closeTo(1 / 3, .001));
    });

    test('keeps the rest of a Run with the major action', () {
      final combat = CharacterCombat(isInEncounter: true);
      final hero = Character(level: 1, combat: combat);

      combat.useAction(ActionCost.minor);
      walk(4)(combat, hero);
      expect((combat.majorActionsUsed, combat.minorActionsUsed), (1, 1));

      final left = CharacterStatusService.turnLeft(hero);
      expect(left.major, closeTo(2 / 3 * 0.8, .001));
      expect(left.minor, 0);
    });

    test('stays empty when the hero walks on beyond the rules', () {
      final combat = CharacterCombat(isInEncounter: true);
      final hero = Character(level: 1, combat: combat);
      double now() {
        final left = CharacterStatusService.turnLeft(hero);
        return left.major + left.minor;
      }

      walk(20)(combat, hero);
      walk(10)(combat, hero);
      expect(now(), 0);
      for (final meters in [4, 2, 12, 26]) {
        walk(meters)(combat, hero);
        expect(now(), 0, reason: '$meters m more');
      }

      // A Move taken on the sheet and not walked yet is beyond them too.
      combat
        ..useAction(ActionCost.minor)
        ..payMeters(10, ActionCost.minor);
      expect(now(), 0);
    });

    test('keeps the rest of a move after an action beyond the rules', () {
      expect(
        left((combat, hero) {
          walk(5)(combat, hero);
          combat
            ..useAction(ActionCost.major)
            ..useAction(ActionCost.major);
        }),
        closeTo(1 / 6, .001),
      );
    });

    test('keeps the rest of a move after another action', () {
      expect(
        left((combat, hero) {
          walk(5)(combat, hero);
          combat.useAction(ActionCost.major);
        }),
        closeTo(1 / 6, .001),
      );
    });
  });
}
