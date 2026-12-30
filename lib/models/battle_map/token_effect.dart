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

  // Whether it is a zone the token stands in, see SpellZone. Such a spell is not on
  // the token itself, so it cannot be ended there.
  final bool isFromZone;

  // Whether the same spell of somebody else, whose aura reaches here too, counts in
  // its place.
  final bool isOverruled;

  const TokenEffect({
    required this.effect,
    required this.modifiers,
    this.casterName,
    this.roundsLeft,
    this.isFromAura = false,
    this.isFromZone = false,
    this.isOverruled = false,
  });

  bool get isOwn =>
      effect.casterId == effect.targetId && !isFromAura && !isFromZone;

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
      other.isFromZone == isFromZone &&
      other.isOverruled == isOverruled &&
      // The side of the token and Elemental Mastery of the caster change them.
      other.modifiers == modifiers;

  @override
  int get hashCode => Object.hash(
    effect,
    modifiers,
    casterName,
    roundsLeft,
    isFromAura,
    isFromZone,
    isOverruled,
  );
}
