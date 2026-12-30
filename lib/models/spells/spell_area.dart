//lib/models/spells/spell_area.dart

// Whom a spell with an area works on, by the side of its caster, see
// BattleMapToken.side.
enum AreaSide {
  everyone,
  enemies,
  allies;

  // Whether the caster may take somebody out of the area, or take in one of the
  // other side. A spell on everyone spares nobody.
  bool get canBeChanged => this != everyone;
}

// Where a spell with more than one target works. All of them get their own test,
// and share one roll of the damage or healing.
sealed class SpellArea {
  final AreaSide affects;

  const SpellArea({required this.affects});
}

// Everything within [radius] metres of a hexagon the caster picks within the
// reach of the spell.
class CircleAtPoint extends SpellArea {
  final int radius;

  // The circle is around a main target, a token the caster picks in place of a
  // hexagon, as for Affliction Hex. It may be anyone, the caster too.
  final bool isAroundTarget;

  const CircleAtPoint(
    this.radius, {
    super.affects = AreaSide.everyone,
    this.isAroundTarget = false,
  });
}

// Everything within [radius] metres of the caster.
class CircleAroundCaster extends SpellArea {
  final int radius;

  const CircleAroundCaster(this.radius, {super.affects = AreaSide.everyone});
}

// A strip one hexagon wide and [length] metres long, from the caster in the
// direction they pick. They are not in it themselves.
class StripFromCaster extends SpellArea {
  final int length;

  const StripFromCaster(this.length, {super.affects = AreaSide.everyone});
}

// Targets the caster picks one by one within the reach of the spell. There are
// [perMagic] of them for each point of Magic or, when it is null, as many as the
// Mana pays for: the first one comes with the spell and each power step adds one.
class PickedTargets extends SpellArea {
  final int? perMagic;

  const PickedTargets({required super.affects, this.perMagic});

  bool get isPaidPerTarget => perMagic == null;
}
