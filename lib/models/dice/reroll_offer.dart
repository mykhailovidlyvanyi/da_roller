//lib/models/dice/reroll_offer.dart

import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/talents/talent_level.dart';

// A talent that lets the hero reroll. [level] is the rank that gives it.
// [focusId] is set when the app cannot tell the roll was a test of that focus:
// the hero does not have it and rolled the attribute alone.
typedef RerollSource = ({String talentId, TalentLevel level, String? focusId});

// The right to reroll [result].
class RerollOffer {
  final DiceRollResult result;
  final List<RerollSource> sources;

  // Whether only a failed roll can be rerolled. The app knows the target number
  // of few tests, so the player tells whether it failed.
  final bool onlyIfFailed;

  const RerollOffer({
    required this.result,
    required this.sources,
    required this.onlyIfFailed,
  });

  // The talent for the roll history, null when it may be any of several.
  String? get talentId => sources.length == 1 ? sources.single.talentId : null;
}
