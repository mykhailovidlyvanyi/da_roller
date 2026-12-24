//lib/models/battle_map/initiative_roll.dart

// An initiative roll, with all that decides a tie.
class InitiativeRoll {
  static const int diceCount = 3;

  // The Dragon Die is the last one.
  final List<int> dice;

  // Every modifier of the roll summed into one number.
  final int modifier;

  // 0 without the Initiative focus, 2 with it, 3 when it is improved.
  final int focusBonus;

  // As it was rolled, the armour penalty included.
  final int dexterity;

  // Whether the players see only the total, see Npc.hidesRollDetails.
  final bool hidesDetails;

  InitiativeRoll({
    required List<int> dice,
    required this.modifier,
    this.focusBonus = 0,
    this.dexterity = 0,
    this.hidesDetails = false,
  }) : dice = List.unmodifiable(dice) {
    if (dice.length != diceCount || dice.any((die) => die < 1 || die > 6)) {
      throw ArgumentError('An initiative roll is 3d6.');
    }
  }

  int get dragonDie => dice.last;

  int get total => dice.fold(0, (sum, die) => sum + die) + modifier;
}
