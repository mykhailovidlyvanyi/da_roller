//lib/data/spells/spell_effects.dart

import 'package:da_roller/models/spells/spell_modifiers.dart';

// Whom a spell knocks down.
enum SpellFall { nobody, thoseWhoFail, everyone }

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

  // Whether it belongs to a place rather than to its targets. Such a spell is not
  // put on the tokens yet, and works on the sheet of the caster alone.
  final bool isZone;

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
    this.isZone = false,
  });

  bool get lasts => modifiers != null || resisted != null;
}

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
    isZone: true,
  ),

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
  'fireball': SpellEffectRule(fall: SpellFall.thoseWhoFail),
  'fist_of_the_maker': SpellEffectRule(fall: SpellFall.everyone),
  'stonefist': SpellEffectRule(fall: SpellFall.thoseWhoFail),
};
