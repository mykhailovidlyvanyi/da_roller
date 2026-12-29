//lib/models/spells/cast_plan.dart

import 'package:da_roller/models/spells/spell_cast.dart';

// A successful cast with the numbers it was made with, before anybody is asked for a
// test: somebody may stop it first.
class CastPlan {
  // Without SpellCast.testIds.
  final SpellCast cast;

  // What the tests of the targets are against.
  final int spellpower;

  final int? castDragonDie;

  // The Mana it took.
  final int cost;

  // Its cost without anything that lowers or raises it, for Spell Shield.
  final int baseCost;

  // The Health it gives to a dying target. Null for a spell that revives nobody.
  final int? revival;

  const CastPlan({
    required this.cast,
    required this.spellpower,
    required this.castDragonDie,
    required this.cost,
    required this.baseCost,
    this.revival,
  });
}
