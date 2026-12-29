//lib/data/spells/spell_effects.dart

import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_modifiers.dart';

// Whom a spell knocks down.
enum SpellFall { nobody, thoseWhoFail, everyone }

// Where a spell throws those it is cast on, see MoveTokensBySpell.
enum SpellThrow {
  nowhere,

  // Away from the caster, all of them.
  away,

  // Out of the middle of the area to its edge, those who fail.
  toEdge,

  // To the middle of the area or next to the caster, those who fail.
  toMiddle,
}

// What the Magic of the caster, or their spellpower, gives in a spell.
enum SpellMagicBonus {
  none,

  // Magic to the armour of a target who wears none.
  armor,

  // Magic to the melee damage, and that part pierces no armour.
  meleeDamage,

  // Defence is the spellpower.
  shieldDefence,
}

// How the target of a spell may get rid of it on their turn.
enum SpellEscape {
  none,

  // A test at the start of the turn, which takes no action.
  startOfTurn,

  // One test as a free action.
  freeAction,

  // A test as a minor action, more than once if they have the actions for it.
  minorAction,

  // A minor action and no test, as to climb out of a pit.
  minorActionWithoutTest,

  // One test, all that the spell leaves them to do. It takes no action by itself, so
  // the one who passes has the whole turn, but the one who fails loses the rest of it.
  onlyAction;

  bool get hasTest => this != none && this != minorActionWithoutTest;

  // What it takes out of the turn.
  ActionCost get cost => switch (this) {
    minorAction || minorActionWithoutTest => ActionCost.minor,
    none || startOfTurn || freeAction || onlyAction => ActionCost.free,
  };

  bool get losesTurnOnFailure => this == onlyAction;
}

// What a spell does on each turn of its target while it lasts.
class SpellTurnRule {
  final SpellEscape escape;

  // What the caster rolls at the start of the turn. Null for nothing.
  final SpellRoll? roll;

  // Whether it is rolled only once the test at the start of the turn has failed.
  final bool isRollAfterFailure;

  // Added to Speed for every failed test, on top of what was there.
  final int speedPerFailure;

  // Whether SpellEffectRule.resisted goes on after a test passed on a later turn.
  final bool staysResisted;

  // Whether the target sleeps: any damage wakes them.
  final bool isSleep;

  const SpellTurnRule({
    this.escape = SpellEscape.none,
    this.roll,
    this.isRollAfterFailure = false,
    this.speedPerFailure = 0,
    this.staysResisted = false,
    this.isSleep = false,
  });
}

// What a spell does to those it is cast on, beside its damage and healing.
class SpellEffectRule {
  // What it changes while it lasts, for a target who fails the test or makes none,
  // and for one who passes it. Null when nothing lasts on them.
  final SpellModifiers? modifiers;
  final SpellModifiers? resisted;

  final SpellMagicBonus magicBonus;

  // Metres around its target in which their side has [modifiers] too, whoever
  // stands there at the moment. Null for a spell on its target only.
  final int? auraRadius;

  // Whether the melee damage it adds counts with bare hands too.
  final bool worksUnarmed;

  // Whether it also lasts on the caster themselves, whoever else is picked.
  final bool includesCaster;

  // Whether the caster may choose somebody else for it.
  final bool canBeOnOther;

  final SpellFall fall;

  // Whether all in its area lose the action they prepared.
  final bool losesPrepared;

  // How long it lasts when the caster does not keep track of it, see
  // spellDurations.
  final int? rounds;

  // Whether nothing lasts on the other targets when the main one passes the test.
  final bool isEndedByMainTarget;

  // Whether the cast itself puts nothing of this on its targets: the zone of the spell
  // leaves it on those who come to it, see SpellZoneRule.
  final bool isLeftByZone;

  // How long that lasts, for one that has no rounds of its own.
  final bool lastsUntilNextTurn;

  // The rounds that lasts are one die with this many sides, see
  // SpellEffectSpan.targetRounds. Null for no die.
  final int? roundsDie;

  // Whether those rounds are so many turns of the target, the one that goes on
  // included, see SpellEffectSpan.targetTurn.
  final bool countsTargetTurns;

  // Whether it lasts on the caster alone, whoever stands in the area of the spell.
  final bool isOnCasterOnly;

  // Whether the caster gains the Mana that SpellModifiers.castingCost adds to each
  // cast of the target.
  final bool drainsCastingCost;

  final SpellThrow throws;

  // How far it throws, in metres. Null for as far as [throws] tells.
  final int? throwMeters;

  // The most on the Dragon Die of a failed test with which the target takes damage of
  // half the Magic of the caster too. Null for no such damage.
  final int? halfMagicUpToDragonDie;

  // Whether it is never on the caster: with nobody picked it lasts on nobody.
  final bool isForOthers;

  // Null for a spell that does nothing by itself from turn to turn.
  final SpellTurnRule? turn;

  // Added to the test a sleeping target makes when the spell is cast.
  final int sleeperTest;

  const SpellEffectRule({
    this.modifiers,
    this.resisted,
    this.magicBonus = SpellMagicBonus.none,
    this.auraRadius,
    this.worksUnarmed = false,
    this.includesCaster = false,
    this.canBeOnOther = false,
    this.fall = SpellFall.nobody,
    this.losesPrepared = false,
    this.rounds,
    this.isEndedByMainTarget = false,
    this.isLeftByZone = false,
    this.lastsUntilNextTurn = false,
    this.roundsDie,
    this.countsTargetTurns = false,
    this.isOnCasterOnly = false,
    this.drainsCastingCost = false,
    this.throws = SpellThrow.nowhere,
    this.throwMeters,
    this.halfMagicUpToDragonDie,
    this.isForOthers = false,
    this.turn,
    this.sleeperTest = 0,
  });

  bool get lasts => modifiers != null || resisted != null;
}

const _onCaster = SpellEffectRule(
  modifiers: SpellModifiers(),
  isOnCasterOnly: true,
);
const _onOther = SpellEffectRule(
  modifiers: SpellModifiers(),
  isForOthers: true,
);

// By the ids of the spells. Those not here change no numbers by themselves.
const Map<String, SpellEffectRule> spellEffectRules = {
  // Good for their target.
  'haste': SpellEffectRule(
    modifiers: SpellModifiers(speed: 10, lightningAttackCost: 2),
    canBeOnOther: true,
  ),
  'heroic_aura': SpellEffectRule(
    modifiers: SpellModifiers(defence: 2),
    canBeOnOther: true,
  ),
  'heroic_defense': SpellEffectRule(
    modifiers: SpellModifiers(defence: 5, armor: 2),
    canBeOnOther: true,
  ),
  'heroic_offense': SpellEffectRule(
    modifiers: SpellModifiers(attributes: {'STRENGTH': 1}),
    canBeOnOther: true,
  ),
  'anti_magic_ward': SpellEffectRule(
    modifiers: SpellModifiers(testsAgainstSpellpower: 5),
    canBeOnOther: true,
  ),
  'force_field': SpellEffectRule(
    modifiers: SpellModifiers(
      restriction: SpellRestriction.noMoveOrAttack,
      isImmuneToDamage: true,
    ),
    canBeOnOther: true,
  ),
  'frost_weapons': SpellEffectRule(
    modifiers: SpellModifiers(penetratingMeleeDamage: 2),
    includesCaster: true,
    canBeOnOther: true,
  ),
  'flaming_weapons': SpellEffectRule(
    modifiers: SpellModifiers(meleeDamageDice: 1),
    includesCaster: true,
    canBeOnOther: true,
  ),
  'telekinetic_weapons': SpellEffectRule(
    modifiers: SpellModifiers(pierceArmorDiscount: 1),
    magicBonus: SpellMagicBonus.meleeDamage,
    includesCaster: true,
    canBeOnOther: true,
  ),
  'invigorate': SpellEffectRule(
    modifiers: SpellModifiers(stuntPoints: 1),
    auraRadius: 10,
  ),
  'rejuvenate': _rejuvenation,
  'mass_rejuvenation': _rejuvenation,

  // On the caster only.
  'elemental_mastery': SpellEffectRule(
    modifiers: SpellModifiers(primalDamage: 2),
  ),
  // Does nothing for a mage in armour.
  'rock_armor': SpellEffectRule(
    modifiers: SpellModifiers(),
    magicBonus: SpellMagicBonus.armor,
  ),
  'arcane_shield': SpellEffectRule(
    modifiers: SpellModifiers(),
    magicBonus: SpellMagicBonus.shieldDefence,
  ),
  'fade_shield': SpellEffectRule(
    modifiers: SpellModifiers(spellpower: 2),
    magicBonus: SpellMagicBonus.shieldDefence,
  ),
  'spell_wisp': SpellEffectRule(modifiers: SpellModifiers(spellpower: 1)),
  'spell_might': SpellEffectRule(
    modifiers: SpellModifiers(spellpower: 2, castingCost: 2, stuntPoints: 2),
  ),
  'aura_of_might': SpellEffectRule(
    modifiers: SpellModifiers(meleeDamage: 2),
    worksUnarmed: true,
  ),
  'entropic_cloud': SpellEffectRule(
    modifiers: SpellModifiers(attack: 2, stuntPoints: 1),
    canBeOnOther: true,
    isLeftByZone: true,
  ),

  // These change no numbers. On a token they can be dispelled as any other spell.
  'small_animal_form': SpellEffectRule(modifiers: SpellModifiers()),
  'large_animal_form': SpellEffectRule(modifiers: SpellModifiers()),
  'vicious_beast_form': SpellEffectRule(modifiers: SpellModifiers()),
  'repulsion_field': _onCaster,
  'death_magic': _onCaster,
  'death_syphon': _onCaster,
  'life_ward': SpellEffectRule(modifiers: SpellModifiers(), canBeOnOther: true),
  'stinging_swarm': _onOther,
  'spirit_mark': _onOther,
  'lasting_mark': _onOther,

  // What they do to the casts of others is in SpellCastsController.
  'spell_shield': SpellEffectRule(modifiers: SpellModifiers()),
  'mana_cleanse': _onCaster,

  // Attacks, which never work on the sheet of the caster by themselves.
  'daze': SpellEffectRule(
    modifiers: SpellModifiers(
      tests: -1,
      restriction: SpellRestriction.noActions,
    ),
    resisted: SpellModifiers(tests: -1),
  ),
  'weakness': SpellEffectRule(
    modifiers: SpellModifiers(
      attributes: {'STRENGTH': -1, 'DEXTERITY': -1},
      speed: -5,
    ),
    resisted: SpellModifiers(speed: -5),
  ),
  'vulnerability_hex': SpellEffectRule(
    modifiers: SpellModifiers(defence: -1, testsAgainstSpellpower: -2),
    resisted: SpellModifiers(defence: -1),
  ),
  'affliction_hex': SpellEffectRule(
    modifiers: SpellModifiers(testsAgainstSpellpower: -2),
    resisted: SpellModifiers(testsAgainstSpellpower: -1),
    isEndedByMainTarget: true,
  ),
  'mana_drain': SpellEffectRule(
    modifiers: SpellModifiers(castingCost: 1),
    isForOthers: true,
    drainsCastingCost: true,
  ),
  'cone_of_cold': SpellEffectRule(
    modifiers: SpellModifiers(speed: -10),
    resisted: SpellModifiers(speed: -5),
  ),
  'mind_blast': SpellEffectRule(
    modifiers: SpellModifiers(restriction: SpellRestriction.noMajorAction),
    fall: SpellFall.everyone,
    losesPrepared: true,
    rounds: 1,
  ),
  'winters_grasp': SpellEffectRule(
    modifiers: SpellModifiers(),
    turn: SpellTurnRule(
      escape: SpellEscape.startOfTurn,
      roll: SpellRoll.damage(1, isPenetrating: true),
      isRollAfterFailure: true,
      speedPerFailure: -2,
    ),
  ),
  'curse_of_mortality': SpellEffectRule(
    modifiers: SpellModifiers(blocksHealing: true),
    resisted: SpellModifiers(),
    turn: SpellTurnRule(
      roll: SpellRoll.damage(1, attribute: 'MAGIC', isPenetrating: true),
    ),
  ),
  'misdirection_hex': SpellEffectRule(
    modifiers: SpellModifiers(attack: -2, blocksStuntPoints: true),
    turn: SpellTurnRule(escape: SpellEscape.freeAction),
  ),
  'death_hex': SpellEffectRule(
    modifiers: SpellModifiers(
      attackAgainst: 3,
      damageAgainst: 3,
      stuntPointsAgainst: 2,
    ),
    turn: SpellTurnRule(escape: SpellEscape.freeAction),
  ),
  'horror': SpellEffectRule(
    modifiers: SpellModifiers(restriction: SpellRestriction.noActions),
    turn: SpellTurnRule(escape: SpellEscape.startOfTurn),
  ),
  'sleep': SpellEffectRule(
    modifiers: SpellModifiers(
      restriction: SpellRestriction.noActions,
      setDefence: 10,
    ),
    turn: SpellTurnRule(escape: SpellEscape.startOfTurn, isSleep: true),
  ),
  'paralyze': SpellEffectRule(
    modifiers: SpellModifiers(
      restriction: SpellRestriction.noActions,
      setSpeed: 0,
      losesDexterityToDefence: true,
    ),
    resisted: SpellModifiers(speedCutPercent: 25),
    turn: SpellTurnRule(escape: SpellEscape.startOfTurn, staysResisted: true),
  ),
  'mass_paralysis': SpellEffectRule(
    modifiers: SpellModifiers(
      restriction: SpellRestriction.noActions,
      setSpeed: 2,
      losesDexterityToDefence: true,
    ),
    resisted: SpellModifiers(losesDexterityToSpeed: true),
    turn: SpellTurnRule(escape: SpellEscape.startOfTurn, staysResisted: true),
  ),
  // What the target does in the trance the game master tells.
  'waking_nightmare': SpellEffectRule(
    modifiers: SpellModifiers(),
    turn: SpellTurnRule(escape: SpellEscape.startOfTurn),
    sleeperTest: -3,
  ),
  'petrify': SpellEffectRule(
    modifiers: SpellModifiers(
      restriction: SpellRestriction.noActions,
      setDefence: 7,
      armor: 5,
    ),
    turn: SpellTurnRule(escape: SpellEscape.onlyAction),
  ),
  'stones_embrace': SpellEffectRule(
    modifiers: SpellModifiers(restriction: SpellRestriction.noMove),
    turn: SpellTurnRule(escape: SpellEscape.minorAction),
  ),
  'pit': SpellEffectRule(
    modifiers: SpellModifiers(restriction: SpellRestriction.noMove),
    turn: SpellTurnRule(escape: SpellEscape.minorActionWithoutTest),
  ),
  // What the zones leave on those who were in them, and whom their casts knock down.
  'inferno': SpellEffectRule(
    modifiers: SpellModifiers(),
    isLeftByZone: true,
    turn: SpellTurnRule(
      escape: SpellEscape.startOfTurn,
      roll: SpellRoll.damage(1),
      isRollAfterFailure: true,
    ),
  ),
  'miasma': SpellEffectRule(
    modifiers: SpellModifiers(attack: -2, defence: -2),
    isLeftByZone: true,
    lastsUntilNextTurn: true,
  ),
  'glyph_of_paralysis': SpellEffectRule(
    modifiers: SpellModifiers(
      restriction: SpellRestriction.noActions,
      setDefence: 7,
    ),
    isLeftByZone: true,
    roundsDie: 3,
  ),
  'glyph_of_neutralization': SpellEffectRule(
    modifiers: SpellModifiers(blocksCasting: true),
    isLeftByZone: true,
    roundsDie: 3,
    countsTargetTurns: true,
  ),
  'blizzard': SpellEffectRule(fall: SpellFall.thoseWhoFail),
  'earthquake': SpellEffectRule(fall: SpellFall.thoseWhoFail),
  'grease': SpellEffectRule(fall: SpellFall.thoseWhoFail),
  // They move those they are cast on.
  'glyph_of_repulsion': SpellEffectRule(
    fall: SpellFall.thoseWhoFail,
    throws: SpellThrow.away,
    throwMeters: 10,
  ),
  'telekinetic_burst': SpellEffectRule(
    fall: SpellFall.everyone,
    throws: SpellThrow.toEdge,
  ),
  'ensnare': SpellEffectRule(
    throws: SpellThrow.toMiddle,
    halfMagicUpToDragonDie: 3,
  ),
  'pull_of_the_abyss': SpellEffectRule(
    modifiers: SpellModifiers(
      attack: -2,
      spellcasting: -2,
      speed: -6,
      restriction: SpellRestriction.noRun,
    ),
    resisted: SpellModifiers(attack: -1, spellcasting: -1),
    throws: SpellThrow.toMiddle,
  ),
  'fireball': SpellEffectRule(fall: SpellFall.thoseWhoFail),
  'fist_of_the_maker': SpellEffectRule(fall: SpellFall.everyone),
  'stonefist': SpellEffectRule(fall: SpellFall.thoseWhoFail),
};

// Nothing changes on the sheet: they only regain Health.
const _rejuvenation = SpellEffectRule(
  modifiers: SpellModifiers(),
  isForOthers: true,
  turn: SpellTurnRule(roll: SpellRoll.healing(1)),
);
