//lib/services/recovery_service.dart

import 'package:da_roller/models/character/character_mana.dart';

// How much Health and Mana a character gets back on their own, without
// magic or potions.
//
// - Breather: a 5-minute rest after an encounter restores
//   5 + Constitution + level Health. A character with 0 Health at the end
//   of the encounter cannot take one.
// - Sleep: at least 6 hours of quiet sleep restore
//   10 + Constitution + level Health.
// - Rest or meditation: every hour restores 1d6 + Magic Mana, and 8 hours
//   without a break restore all of it.
//
// A negative Constitution or Magic never makes recovery take anything away.
class RecoveryService {
  RecoveryService._();

  static const int breatherBase = 5;
  static const int sleepBase = 10;

  // Minutes a breather takes.
  static const int breatherMinutes = 5;

  // Hours of quiet sleep that restore Health.
  static const int sleepHours = 6;

  // Hours of rest without a break that restore all Mana.
  static const int fullManaRestHours = 8;

  static int breatherHealing({required int constitution, required int level}) {
    return _atLeastZero(breatherBase + constitution + level);
  }

  static int sleepHealing({required int constitution, required int level}) {
    return _atLeastZero(sleepBase + constitution + level);
  }

  // Mana one hour of rest restores: the total of a 1d6 + Magic roll.
  static int restManaPerHour(int rollTotal) => _atLeastZero(rollTotal);

  // The most Mana one hour of rest can restore: 6 on the die + Magic.
  static int maxRestManaPerHour(int magic) =>
      restManaPerHour(CharacterMana.diceSides + magic);

  static int _atLeastZero(int value) => value < 0 ? 0 : value;
}
