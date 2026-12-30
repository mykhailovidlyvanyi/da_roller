//lib/services/mana_service.dart

import 'dart:math';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test_event.dart';

// What a change of Mana really took from a character, below 0 for what it gave:
// less than was asked when they had less, or less room for it.
typedef ManaTook = ({int current, int bonus, int manaBefore});

// Changes the Mana of a character on the device that holds their sheet.
class ManaService {
  ManaService._();

  // Whether the character has Mana at all.
  static bool hasMana(Character character) => character.combat.maxMana != null;

  // Changes [target] in place: what [event] takes goes off the bonus Mana first, and
  // what it gives comes up to the maximum. A reroll that replaces [replaced] takes
  // that back first, and the note counts from the Mana before it. Null for one
  // without Mana.
  static ({ManaTook took, ManaNote note})? apply(
    Character target,
    ManaChanged event, {
    ManaTook? replaced,
  }) {
    if (!hasMana(target)) return null;

    final combat = target.combat;
    if (replaced != null) {
      combat
        ..currentMana = max(0, (combat.currentMana ?? 0) + replaced.current)
        ..bonusMana = max(0, combat.bonusMana + replaced.bonus);
    }

    final current = combat.currentMana ?? 0;
    final bonus = combat.bonusMana;
    if (event.amount < 0) {
      combat.spendMana(min(-event.amount, combat.availableMana));
    } else {
      combat.restoreMana(event.amount);
    }
    final before = replaced?.manaBefore ?? current + bonus;

    return (
      took: (
        current: current - (combat.currentMana ?? 0),
        bonus: bonus - combat.bonusMana,
        manaBefore: before,
      ),
      note: ManaNote(
        name: event.target.name,
        characterId: event.target.characterId,
        before: before,
        change: event.amount,
        after: combat.availableMana,
      ),
    );
  }
}
