//lib/models/battle_map/token_effect.dart

import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/spells/spell_modifiers.dart';

// A spell on a token of the battle map with what it changes now.
class TokenEffect {
  final SpellEffect effect;
  final SpellModifiers modifiers;

  // The label of the token of the caster. Null once it has left the map.
  final String? casterName;

  // See BattleMap.roundsLeftOf.
  final int? roundsLeft;

  // Whether it only reaches here from the token it is on, see
  // SpellEffectRule.auraRadius.
  final bool isFromAura;

  // Whether the same spell of somebody else, whose aura reaches here too, counts in
  // its place.
  final bool isOverruled;

  const TokenEffect({
    required this.effect,
    required this.modifiers,
    this.casterName,
    this.roundsLeft,
    this.isFromAura = false,
    this.isOverruled = false,
  });

  bool get isOwn => effect.casterId == effect.targetId && !isFromAura;

  // Until its upkeep is paid the spell does not go on.
  bool get needsUpkeep => roundsLeft == 0;

  bool get isWorking => !needsUpkeep && !isOverruled;

  @override
  bool operator ==(Object other) =>
      other is TokenEffect &&
      other.effect == effect &&
      other.casterName == casterName &&
      other.roundsLeft == roundsLeft &&
      other.isFromAura == isFromAura &&
      other.isOverruled == isOverruled &&
      // Elemental Mastery of the caster changes it.
      other.modifiers.weight == modifiers.weight;

  @override
  int get hashCode =>
      Object.hash(effect, casterName, roundsLeft, isFromAura, isOverruled);
}
