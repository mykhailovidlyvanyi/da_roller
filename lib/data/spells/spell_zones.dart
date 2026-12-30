//lib/data/spells/spell_zones.dart

import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/models/spells/spell_modifiers.dart';

// What a zone does to a token at one of its triggers. The token tests against the
// spell when [hasTest], and the caster rolls the damage.
class SpellZoneEventRule {
  final bool hasTest;

  // What the caster rolls for one who failed the test or makes none, and for one who
  // passed it. Null for nothing.
  final SpellRoll? damage;
  final SpellRoll? passedDamage;

  // Damage of half the Magic of the caster, with no roll, for one who failed.
  final bool dealsHalfMagic;

  final bool knocksDownFailed;
  final bool knocksDownPassed;

  // Whether what SpellEffectRule gives, see SpellEffectRule.isLeftByZone, stays on one
  // who failed. It goes on out of the zone.
  final bool leavesEffect;

  // Whether it does nothing to those without Mana.
  final bool needsMana;

  const SpellZoneEventRule({
    this.hasTest = false,
    this.damage,
    this.passedDamage,
    this.dealsHalfMagic = false,
    this.knocksDownFailed = false,
    this.knocksDownPassed = false,
    this.leavesEffect = false,
    this.needsMana = false,
  });

  // Whether the roll of the caster is the same however the test comes out.
  bool get isRollFree => !hasTest || identical(damage, passedDamage);
}

// How many zones of one spell a caster keeps at once.
enum SpellZoneLimit { none, magic }

// A spell that lasts in a place of the battle map. What the cast itself does goes the
// way of any other spell.
class SpellZoneRule {
  // Metres around its middle, or around the caster.
  final int radius;

  // Whether it moves with the caster.
  final bool isAroundCaster;

  // Whether it stays where the caster stood at the cast: nobody picks a place for it.
  final bool startsAtCaster;

  // Whom its events work on.
  final AreaSide affects;
  final Map<SpellZoneTrigger, SpellZoneEventRule> events;

  // What changes for those who stand in it now: for the side of the caster and for
  // the other one.
  final SpellModifiers? onAllies;
  final SpellModifiers? onEnemies;

  // Whether one of [affects] makes one test for each stay in it, and only those who failed
  // get [onEnemies]. A stay begins when they come in, when it is cast over them and when
  // they or its caster change sides. With its end the test is forgotten.
  final bool testsStay;

  // Whether its test changes what the one who makes it rolls, so a hero makes it before
  // any other roll.
  final bool testsBeforeRolls;

  // Whether one who leaves it takes what SpellEffectRule gives along, until they are
  // free of it or in the zone again.
  final bool staysOnLeaving;

  // Whether only the caster and the game master see it until it works.
  final bool isHidden;

  // Whether it is gone once it has worked on somebody.
  final bool isSingleUse;

  final SpellZoneLimit limit;

  // How near to its middle one has to come to set it off, when that is not all of it.
  // Then its events happen to all who stand in it, on either side, with one roll of
  // the caster for them. [affects] tells who sets it off.
  final int? triggerMeters;

  // Whether the caster may end it on their turn for as many stunt points as it has
  // rounds left.
  final bool givesStuntPoints;

  // How near to its middle no token but that of the caster may be put before a fight
  // begins, so that nobody sets it off then. Null for one that keeps nobody away.
  final int? keepsAwayMeters;

  // The damage of a zone that can be set on fire: to all inside at once, and then to
  // those who start their turn there. It burns for Magic rounds. Null for the others.
  final SpellRoll? fire;

  const SpellZoneRule({
    required this.radius,
    this.isAroundCaster = false,
    this.startsAtCaster = false,
    this.affects = AreaSide.everyone,
    this.events = const {},
    this.onAllies,
    this.onEnemies,
    this.testsStay = false,
    this.testsBeforeRolls = false,
    this.staysOnLeaving = false,
    this.isHidden = false,
    this.isSingleUse = false,
    this.limit = SpellZoneLimit.none,
    this.triggerMeters,
    this.givesStuntPoints = false,
    this.keepsAwayMeters,
    this.fire,
  });

  // What [trigger] does in [zone]. Null for nothing.
  SpellZoneEventRule? eventOf(SpellZone zone, SpellZoneTrigger trigger) =>
      switch (fire) {
        final fire?
            when zone.isBurning &&
                (trigger == SpellZoneTrigger.ignited ||
                    trigger == SpellZoneTrigger.turnStarted) =>
          SpellZoneEventRule(damage: fire),
        _ => events[trigger],
      };
}

const _inferno = SpellZoneEventRule(
  hasTest: true,
  damage: SpellRoll.damage(3, attribute: 'MAGIC'),
  passedDamage: SpellRoll.damage(2),
  knocksDownPassed: true,
);
const _deathCloud = SpellZoneEventRule(
  hasTest: true,
  damage: SpellRoll.damage(3, attribute: 'MAGIC', isPenetrating: true),
  passedDamage: SpellRoll.damage(2, isPenetrating: true),
);
const _tempest = SpellZoneEventRule(
  hasTest: true,
  damage: SpellRoll.damage(2, attribute: 'MAGIC', isPenetrating: true),
  passedDamage: SpellRoll.damage(1, isPenetrating: true),
);
// TODO: Think over whether Earthquake and Grease are terrain. A spirit of Spirit Mark or
// Lasting Mark ignores the effects of it, but makes these tests, falls and has the
// penalties of the zone.
const _slip = SpellZoneEventRule(hasTest: true, knocksDownFailed: true);
const _hinders = SpellZoneEventRule(hasTest: true);
const _leaves = SpellZoneEventRule(hasTest: true, leavesEffect: true);

const _manaLoss = SpellRoll.mana(3, isLoss: true, attribute: 'MAGIC');
const _neutralizes = SpellZoneEventRule(
  hasTest: true,
  damage: _manaLoss,
  passedDamage: _manaLoss,
  leavesEffect: true,
  needsMana: true,
);

const _shaking = SpellModifiers(defence: -2, speed: -5);
const _howlingWind = SpellModifiers(meleeAttack: -2, rangedAttack: -5);

// By the ids of the spells.
const Map<String, SpellZoneRule> spellZoneRules = {
  'inferno': SpellZoneRule(
    radius: 6,
    events: {
      SpellZoneTrigger.entered: _inferno,
      SpellZoneTrigger.turnStarted: _inferno,
    },
    staysOnLeaving: true,
  ),
  'blizzard': SpellZoneRule(
    radius: 5,
    events: {
      SpellZoneTrigger.turnStarted: SpellZoneEventRule(
        hasTest: true,
        damage: SpellRoll.damage(1, isPenetrating: true),
        passedDamage: SpellRoll.damage(1, isPenetrating: true),
        knocksDownFailed: true,
      ),
    },
    onAllies: _howlingWind,
    onEnemies: _howlingWind,
  ),
  'death_cloud': SpellZoneRule(
    radius: 5,
    events: {
      SpellZoneTrigger.entered: _deathCloud,
      SpellZoneTrigger.turnStarted: _deathCloud,
    },
  ),
  'tempest': SpellZoneRule(
    radius: 4,
    events: {
      SpellZoneTrigger.entered: _tempest,
      SpellZoneTrigger.turnStarted: _tempest,
    },
  ),
  'earthquake': SpellZoneRule(
    radius: 6,
    events: {
      SpellZoneTrigger.entered: _slip,
      SpellZoneTrigger.turnStarted: _slip,
    },
    onAllies: _shaking,
    onEnemies: _shaking,
  ),
  'grease': SpellZoneRule(
    radius: 5,
    events: {SpellZoneTrigger.entered: _slip, SpellZoneTrigger.moved: _slip},
    fire: SpellRoll.damage(1, isPenetrating: true),
  ),
  'miasma': SpellZoneRule(
    radius: 10,
    isAroundCaster: true,
    affects: AreaSide.enemies,
    events: {
      SpellZoneTrigger.entered: _leaves,
      SpellZoneTrigger.turnStarted: _leaves,
    },
    testsBeforeRolls: true,
  ),
  'wrath_of_the_elvhen': SpellZoneRule(
    radius: 4,
    isAroundCaster: true,
    affects: AreaSide.enemies,
    events: {
      SpellZoneTrigger.turnStarted: SpellZoneEventRule(
        hasTest: true,
        dealsHalfMagic: true,
      ),
    },
  ),
  'entropic_cloud': SpellZoneRule(
    radius: 20,
    startsAtCaster: true,
    affects: AreaSide.enemies,
    events: {
      SpellZoneTrigger.entered: _hinders,
      // For those whose test was not made when they came in.
      SpellZoneTrigger.turnStarted: _hinders,
    },
    onAllies: SpellModifiers(attack: 2, stuntPoints: 1),
    onEnemies: SpellModifiers(attack: -2, stuntPoints: -1),
    testsStay: true,
    testsBeforeRolls: true,
  ),
  'glyph_of_warding': SpellZoneRule(
    radius: 3,
    affects: AreaSide.allies,
    onAllies: SpellModifiers(willpowerTests: 2, rangedDefence: 2),
    limit: SpellZoneLimit.magic,
  ),
  'glyph_of_paralysis': SpellZoneRule(
    radius: 2,
    affects: AreaSide.enemies,
    events: {
      SpellZoneTrigger.entered: _leaves,
      SpellZoneTrigger.turnStarted: _leaves,
    },
    isHidden: true,
    isSingleUse: true,
    limit: SpellZoneLimit.magic,
    keepsAwayMeters: 2,
  ),
  'glyph_of_neutralization': SpellZoneRule(
    radius: 10,
    triggerMeters: 2,
    affects: AreaSide.enemies,
    events: {
      SpellZoneTrigger.entered: _neutralizes,
      SpellZoneTrigger.turnStarted: _neutralizes,
    },
    isHidden: true,
    isSingleUse: true,
    limit: SpellZoneLimit.magic,
    keepsAwayMeters: 2,
  ),
  'spellbloom': SpellZoneRule(
    radius: 4,
    events: {
      SpellZoneTrigger.turnStarted: SpellZoneEventRule(
        damage: SpellRoll.mana(1, isLoss: false),
        needsMana: true,
      ),
    },
    givesStuntPoints: true,
  ),
};
