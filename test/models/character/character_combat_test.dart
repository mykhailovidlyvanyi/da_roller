//test/models/character/character_combat_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/models/character/character_combat.dart';

void main() {
  group('CharacterCombat', () {
    test('has correct default values', () {
      final combat = CharacterCombat();

      expect(combat.shieldActive, isTrue);

      expect(combat.maxHealth, 30);
      expect(combat.currentHealth, 30);

      expect(combat.maxMana, isNull);
      expect(combat.currentMana, isNull);

      expect(combat.damageTaken, isNull);
      expect(combat.includeArmor, true);
      expect(combat.isMounted, false);
    });

    test('allows setting mana and damage values', () {
      final combat = CharacterCombat();

      combat.maxMana = 20;
      combat.currentMana = 14;
      combat.damageTaken = 6;

      expect(combat.maxMana, 20);
      expect(combat.currentMana, 14);
      expect(combat.damageTaken, 6);
    });

    test('nobody is mounted and prone at once', () {
      final combat = CharacterCombat(isMounted: true)..isProne = true;
      expect((combat.isMounted, combat.isProne), (false, true));

      combat.isMounted = true;
      expect((combat.isMounted, combat.isProne), (true, false));
    });

    group('a Move', () {
      test('both halves take one action', () {
        final combat = CharacterCombat(isInEncounter: true)
          ..useMove(MovePart.half);
        expect((combat.minorActionsUsed, combat.hasHalfMoveLeft), (1, true));

        combat.useMove(MovePart.whole);
        expect((combat.minorActionsUsed, combat.hasHalfMoveLeft), (1, false));

        combat.useMove(MovePart.whole);
        expect((combat.minorActionsUsed, combat.hasHalfMoveLeft), (2, false));
      });

      test('ends with the turn, not with another action', () {
        CharacterCombat halfMoved() =>
            CharacterCombat(isInEncounter: true)..useMove(MovePart.half);

        for (final cost in ActionCost.values) {
          expect((halfMoved()..useAction(cost)).hasHalfMoveLeft, isTrue);
        }
        for (final combat in [
          halfMoved()..endTurn(),
          halfMoved()..startTurn(),
          halfMoved()..endEncounter(),
        ]) {
          expect(combat.hasHalfMoveLeft, isFalse);
        }
      });

      test('is not halved out of an encounter', () {
        final combat = CharacterCombat()..useMove(MovePart.half);
        expect(combat.hasHalfMoveLeft, isFalse);
      });
    });

    group('a walk', () {
      const fresh = MoveAllowance(move: 10, run: 20);

      ({int major, int minor, int left}) after(
        int meters, [
        MoveAllowance allowance = fresh,
      ]) {
        final combat = CharacterCombat(isInEncounter: true)
          ..walk(meters, allowance);
        return (
          major: combat.majorActionsUsed,
          minor: combat.minorActionsUsed,
          left: combat.metersLeft,
        );
      }

      test('takes a minor action up to the Speed, then a major one', () {
        expect(after(4), (major: 0, minor: 1, left: 6));
        expect(after(10), (major: 0, minor: 1, left: 0));
        expect(after(12), (major: 1, minor: 0, left: 8));
        expect(after(20), (major: 1, minor: 0, left: 0));
        expect(after(26), (major: 1, minor: 1, left: 4));
        expect(after(40), (major: 1, minor: 1, left: 0));
      });

      test('uses what is left of the last one first', () {
        const some = MoveAllowance(left: 6, move: 10, run: 20);

        expect(after(6, some), (major: 0, minor: 0, left: 0));
        expect(after(8, some), (major: 0, minor: 1, left: 8));
        expect(after(18, some), (major: 1, minor: 0, left: 8));
      });

      test('makes a Run of a Move that goes on', () {
        ({int major, int minor, int left}) then(int meters) {
          final combat = CharacterCombat(isInEncounter: true)..walk(4, fresh);
          expect(combat.canMoveBecomeRun, isTrue);

          combat.walk(
            meters,
            const MoveAllowance(left: 6, move: 10, run: 20, runInstead: 10),
          );
          return (
            major: combat.majorActionsUsed,
            minor: combat.minorActionsUsed,
            left: combat.metersLeft,
          );
        }

        expect(then(6), (major: 0, minor: 1, left: 0));
        expect(then(8), (major: 1, minor: 0, left: 8));
        expect(then(16), (major: 1, minor: 0, left: 0));
        expect(then(26), (major: 1, minor: 1, left: 0));
      });

      test('makes a Run of a whole Move, even after another action', () {
        CharacterCombat moved(MovePart part) =>
            CharacterCombat(isInEncounter: true)..useMove(part);

        for (final combat in [
          moved(MovePart.whole),
          moved(MovePart.whole)..useAction(ActionCost.minor),
          moved(MovePart.whole)..useMove(MovePart.half),
        ]) {
          expect(combat.canMoveBecomeRun, isTrue);
        }
        for (final combat in [
          moved(MovePart.half),
          moved(MovePart.half)..useMove(MovePart.whole),
          moved(MovePart.whole)..startTurn(),
        ]) {
          expect(combat.canMoveBecomeRun, isFalse);
        }
      });

      test('further than the half of a Move left takes one more action', () {
        final combat = CharacterCombat(isInEncounter: true)
          ..useMove(MovePart.half)
          ..walk(12, const MoveAllowance(left: 5, move: 10, run: 20));

        expect(
          (combat.minorActionsUsed, combat.metersLeft, combat.hasHalfMoveLeft),
          (2, 3, false),
        );
      });

      test('takes no major action from who cannot run, nor any from who cannot '
          'move', () {
        expect(after(14, const MoveAllowance(move: 10, run: 0)), (
          major: 0,
          minor: 1,
          left: 0,
        ));
        expect(after(14, const MoveAllowance(move: 0, run: 0)), (
          major: 0,
          minor: 0,
          left: 0,
        ));
      });

      test('is free out of an encounter', () {
        final combat = CharacterCombat()..walk(30, fresh);
        expect((combat.majorActionsUsed, combat.minorActionsUsed), (0, 0));
      });

      test('goes on after another action, until the turn ends', () {
        CharacterCombat walked() =>
            CharacterCombat(isInEncounter: true)..walk(4, fresh);

        for (final cost in ActionCost.values) {
          expect((walked()..useAction(cost)).metersLeft, 6);
        }
        for (final combat in [
          walked()..endTurn(),
          walked()..startTurn(),
          walked()..endEncounter(),
        ]) {
          expect(combat.metersLeft, 0);
        }
      });
    });

    group('healing', () {
      test('adds Health up to max Health', () {
        final combat = CharacterCombat(currentHealth: 20);

        combat.heal(6);
        expect(combat.currentHealth, 26);

        combat.heal(10);
        expect(combat.currentHealth, 30);
      });

      test('ignores negative healing', () {
        final combat = CharacterCombat(currentHealth: 20);

        combat.heal(-5);

        expect(combat.currentHealth, 20);
      });

      test('ends the dying rounds', () {
        final combat = CharacterCombat(currentHealth: 0, dyingRoundsPassed: 2);

        combat.heal(3);

        expect(combat.isDying, isFalse);
        expect(combat.dyingRoundsPassed, 0);
      });
    });

    group('bonus Health', () {
      test('is 0 by default and never below 0', () {
        final combat = CharacterCombat(bonusHealth: -2);
        expect(combat.bonusHealth, 0);

        combat.bonusHealth = 100;
        expect(combat.bonusHealth, 100);

        combat.bonusHealth = -1;
        expect(combat.bonusHealth, 0);
      });

      test('takes damage first and passes the rest to current Health', () {
        final combat = CharacterCombat(currentHealth: 30, bonusHealth: 1);

        combat.takeDamage(5);

        expect(combat.bonusHealth, 0);
        expect(combat.currentHealth, 26);
      });

      test('takes all the damage while it is enough', () {
        final combat = CharacterCombat(currentHealth: 30, bonusHealth: 10);

        combat.takeDamage(4);

        expect(combat.bonusHealth, 6);
        expect(combat.currentHealth, 30);
      });

      test('damage never takes Health below 0', () {
        final combat = CharacterCombat(currentHealth: 3, bonusHealth: 2);

        combat.takeDamage(20);

        expect(combat.bonusHealth, 0);
        expect(combat.currentHealth, 0);
      });

      test('ignores negative damage', () {
        final combat = CharacterCombat(currentHealth: 20, bonusHealth: 2);

        combat.takeDamage(-5);

        expect(combat.bonusHealth, 2);
        expect(combat.currentHealth, 20);
      });

      test('does not touch current Health when added', () {
        final combat = CharacterCombat(currentHealth: 25);

        combat.bonusHealth = 5;

        expect(combat.currentHealth, 25);
        expect(combat.maxHealth, 30);
      });

      test('is not restored by healing', () {
        final combat = CharacterCombat(currentHealth: 20, bonusHealth: 3);

        combat.takeDamage(5);
        combat.heal(10);

        expect(combat.bonusHealth, 0);
        expect(combat.currentHealth, 28);
      });
    });

    group('bonuses while dying', () {
      test('bonus Health cannot grow, and is cleared at 0 Health', () {
        final combat = CharacterCombat(currentHealth: 10, bonusHealth: 4);

        combat.currentHealth = 0;
        expect(combat.bonusHealth, 0);

        combat.bonusHealth = 5;
        expect(combat.bonusHealth, 0);

        combat.heal(3);
        combat.bonusHealth = 5;
        expect(combat.bonusHealth, 5);
      });

      test('a dying character is created without bonus Health', () {
        final combat = CharacterCombat(currentHealth: 0, bonusHealth: 4);

        expect(combat.bonusHealth, 0);
      });

      test('bonus Mana is kept but cannot grow', () {
        final combat = CharacterCombat(
          maxMana: 20,
          currentMana: 10,
          bonusMana: 4,
        );

        combat.currentHealth = 0;
        expect(combat.bonusMana, 4);

        combat.bonusMana = 9;
        expect(combat.bonusMana, 4);

        combat.bonusMana = 1;
        expect(combat.bonusMana, 1);

        combat.bonusMana = 0;
        expect(combat.bonusMana, 0);
      });
    });

    group('bonus Mana', () {
      test('is 0 by default and never below 0', () {
        final combat = CharacterCombat(bonusMana: -2);
        expect(combat.bonusMana, 0);

        combat.bonusMana = 50;
        expect(combat.bonusMana, 50);

        combat.bonusMana = -1;
        expect(combat.bonusMana, 0);
      });

      test('is spent first and the rest comes from current Mana', () {
        final combat = CharacterCombat(
          maxMana: 20,
          currentMana: 20,
          bonusMana: 1,
        );

        expect(combat.availableMana, 21);

        combat.spendMana(5);

        expect(combat.bonusMana, 0);
        expect(combat.currentMana, 16);
      });

      test('spends nothing when Mana is not enough', () {
        final combat = CharacterCombat(
          maxMana: 20,
          currentMana: 2,
          bonusMana: 1,
        );

        expect(combat.spendMana(10), isFalse);

        expect(combat.bonusMana, 1);
        expect(combat.currentMana, 2);
      });

      test('is not restored by rest', () {
        final combat = CharacterCombat(
          maxMana: 20,
          currentMana: 20,
          bonusMana: 4,
        );

        combat.spendMana(6);
        combat.restoreMana(3);
        combat.restoreAllMana();

        expect(combat.bonusMana, 0);
        expect(combat.currentMana, 20);
      });
    });

    group('spells in armour', () {
      test('strain is paid again for every spell', () {
        final combat = CharacterCombat(maxMana: 20, currentMana: 20);

        expect(combat.spendMana(2, armorStrain: 3), isTrue);
        expect(combat.spendMana(2, armorStrain: 3), isTrue);

        expect(combat.currentMana, 10);
      });

      test('strain is spent from bonus Mana first', () {
        final combat = CharacterCombat(
          maxMana: 20,
          currentMana: 20,
          bonusMana: 2,
        );

        combat.spendMana(3, armorStrain: 1);

        expect(combat.bonusMana, 0);
        expect(combat.currentMana, 18);
      });

      test('strain counts when Mana is not enough', () {
        final combat = CharacterCombat(maxMana: 20, currentMana: 5);

        expect(combat.spendMana(3, armorStrain: 3), isFalse);
        expect(combat.currentMana, 5);
      });
    });

    group('mana limits', () {
      test('keeps current Mana between 0 and max Mana', () {
        final combat = CharacterCombat(maxMana: 20, currentMana: 25);
        expect(combat.currentMana, 20);

        combat.currentMana = -3;
        expect(combat.currentMana, 0);

        combat.currentMana = 30;
        expect(combat.currentMana, 20);
      });

      test('lowering max Mana lowers current Mana', () {
        final combat = CharacterCombat(maxMana: 20, currentMana: 18);

        combat.maxMana = 12;

        expect(combat.currentMana, 12);
      });

      test('restores Mana up to max Mana', () {
        final combat = CharacterCombat(maxMana: 20, currentMana: 10);

        combat.restoreMana(4);
        expect(combat.currentMana, 14);

        combat.restoreMana(10);
        expect(combat.currentMana, 20);
      });

      test('restores all Mana', () {
        final combat = CharacterCombat(maxMana: 20, currentMana: 3);

        combat.restoreAllMana();

        expect(combat.currentMana, 20);
      });

      test('restores nothing without Mana', () {
        final combat = CharacterCombat();

        combat.restoreMana(5);
        combat.restoreAllMana();

        expect(combat.currentMana, isNull);
      });
    });

    group('health limits', () {
      test('limits current health to max health during initialization', () {
        final combat = CharacterCombat(maxHealth: 30, currentHealth: 50);

        expect(combat.currentHealth, 30);
      });

      test('does not allow current health below zero', () {
        final combat = CharacterCombat();

        combat.currentHealth = -10;

        expect(combat.currentHealth, 0);
      });

      test('does not allow current health above max health', () {
        final combat = CharacterCombat();

        combat.currentHealth = 50;

        expect(combat.currentHealth, 30);
      });

      test('does not allow negative damage to increase health above max', () {
        final combat = CharacterCombat();

        combat.currentHealth -= -10;

        expect(combat.currentHealth, 30);
      });

      test('reduces current health when max health decreases', () {
        final combat = CharacterCombat();

        combat.maxHealth = 20;

        expect(combat.currentHealth, 20);
      });

      test(
        'does not allow current health below zero after max health changes',
        () {
          final combat = CharacterCombat();

          combat.currentHealth = -10;
          combat.maxHealth = 20;

          expect(combat.currentHealth, 0);
        },
      );

      test('does not allow negative max health', () {
        final combat = CharacterCombat();

        combat.maxHealth = -10;

        expect(combat.maxHealth, 0);
        expect(combat.currentHealth, 0);
      });
    });

    group('Defence calculation', () {
      test('is 10 + Dexterity without bonuses', () {
        final combat = CharacterCombat();

        expect(combat.calculateDefence(4), 14);
      });

      test('adds the shield bonus', () {
        final combat = CharacterCombat();

        expect(combat.calculateDefence(4, shieldBonus: 2), 16);
      });

      test('leaves out the shield bonus while the shield is not active', () {
        final combat = CharacterCombat(shieldActive: false);

        expect(combat.calculateDefence(4, shieldBonus: 2), 14);
      });

      test('adds the mounted bonus', () {
        final combat = CharacterCombat();

        expect(combat.calculateDefence(4, mountedBonus: 1), 15);
      });
    });

    group('Speed calculation', () {
      final combat = CharacterCombat();

      test('calculates base speed for each race', () {
        expect(combat.calculateBaseSpeed('Dwarf'), 8);
        expect(combat.calculateBaseSpeed('Elf'), 12);
        expect(combat.calculateBaseSpeed('Human'), 10);
        expect(combat.calculateBaseSpeed('Qunari'), 10);
      });

      test('includes Dexterity in Speed', () {
        expect(combat.calculateSpeed(race: 'Elf', dexterity: 3), 15);
      });

      test('subtracts armor penalty from Speed', () {
        final combat = CharacterCombat();

        expect(
          combat.calculateSpeed(race: 'Human', dexterity: 3, armorPenalty: 2),
          11,
        );
      });

      test('calculates Charge and Run from Speed', () {
        expect(combat.calculateCharge(13), 6);
        expect(combat.calculateRun(13), 26);
      });
    });

    group('dying', () {
      test('is dying only at 0 Health', () {
        final combat = CharacterCombat();

        expect(combat.isDying, isFalse);

        combat.currentHealth = -5;

        expect(combat.isDying, isTrue);
      });

      test('lives Constitution + 2 rounds, never fewer than 0', () {
        expect(CharacterCombat.dyingRounds(3), 5);
        expect(CharacterCombat.dyingRounds(-1), 1);
        expect(CharacterCombat.dyingRounds(-4), 0);
      });

      test('keeps passed rounds only while dying', () {
        final combat = CharacterCombat();

        combat.dyingRoundsPassed = 2;
        expect(combat.dyingRoundsPassed, 0);

        combat.currentHealth = 0;
        combat.dyingRoundsPassed = 2;
        expect(combat.dyingRoundsPassed, 2);
      });

      test('resets passed rounds once healed', () {
        final combat = CharacterCombat(currentHealth: 0, dyingRoundsPassed: 3);

        expect(combat.dyingRoundsPassed, 3);

        combat.currentHealth = 4;

        expect(combat.dyingRoundsPassed, 0);
      });
    });
  });
}
