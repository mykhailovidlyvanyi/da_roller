//lib/models/battle_map/battle_rules.dart

// How the app plays the fights of the battle map.
class BattleRules {
  BattleRules._();

  // Whether the app works out the attacks on tokens: a hit on the Defence of
  // the target, and the damage of a hit, less its armour, taken off its
  // Health. Off leaves both to the GM: every attack may hit, and nobody's
  // Health changes by itself.
  // TODO: Let it be chosen, once it is clear where.
  static const bool resolvesAttacks = true;
}
