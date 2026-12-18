//lib/widgets/character/spells/spell_casting.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// What casting a spell costs and gives now, and the ways to cast it. The
// spell table, the actions block and the grimoire share it, so a spell works
// and costs the same in all of them, its power step included.
class SpellCasting {
  final List<CharacterAttribute> attributes;
  final CharacterCombat combat;

  // Extra Mana every spell costs in the equipped armour.
  final int armorStrain;

  // Spells that still last: some raise the spellpower or the cost.
  final List<SpellInEffect> spellsInEffect;

  // False for an NPC, whose sheet does not count the actions of a turn.
  final bool countsActions;

  // The power step of each spell, by spell id. A spell not here is at its
  // weakest version. A step stays after the Mana is spent: the damage of the
  // cast is rolled next.
  final Map<String, int> steps;

  // What became of the last cast of each spell this turn, by spell id. A spell
  // not here was not cast yet.
  final Map<String, EffectRollStage> effectStages;
  final void Function(Spell spell, int step) onStepChanged;

  // Makes the casting roll, then spends the Mana and the action.
  final ValueChanged<Spell> onCast;

  // Rolls the damage or healing of the spell.
  final ValueChanged<Spell> onRollEffect;

  const SpellCasting({
    required this.attributes,
    required this.combat,
    this.armorStrain = 0,
    this.spellsInEffect = const [],
    this.countsActions = true,
    this.steps = const {},
    this.effectStages = const {},
    required this.onStepChanged,
    required this.onCast,
    required this.onRollEffect,
  });

  int stepOf(Spell spell) => steps[spell.id] ?? 0;

  // Mana spells in effect, such as Spell Might, add to every cast.
  int get spellsCost => spellsInEffect.total((m) => m.castingCost);

  // Mana every spell costs on top of its own cost.
  int get extraCost => armorStrain + spellsCost;

  // The Mana the cast takes, extra cost included.
  int costOf(Spell spell) => _costAt(spell, stepOf(spell));

  int _costAt(Spell spell, int step) => spell.manaCostAt(step) + extraCost;

  bool canStrengthen(Spell spell) {
    final next = stepOf(spell) + 1;
    final maxStep = spell.maxStep;

    return (maxStep == null || next <= maxStep) &&
        _costAt(spell, next) <= combat.availableMana;
  }

  // Why the spell cannot be cast now, or null.
  ActionBlock? blockOf(Spell spell) {
    if (combat.isDying) return ActionBlock.dying;

    return costOf(spell) > combat.availableMana
        ? ActionBlock.notEnoughMana
        : null;
  }

  // The Mana of the cast is already spent when its damage is rolled, so a lack
  // of it does not matter here.
  bool get canRollEffect => !combat.isDying;

  // The damage or healing counts once after a successful cast. It still can be
  // rolled, as the GM may allow it. The sheet of an NPC does not follow turns,
  // so there it is never too early.
  bool isEffectReady(Spell spell) =>
      !countsActions || effectStageOf(spell) == EffectRollStage.ready;

  EffectRollStage? effectStageOf(Spell spell) => effectStages[spell.id];

  // A spell that takes a minute or longer is cast out of combat, so it takes
  // no action of the turn.
  bool takesMajorAction(Spell spell) =>
      countsActions && spell.castingTime == SpellCastingTime.majorAction;

  // The action the spell takes is already used. The spell still can be cast, as
  // the GM may allow more.
  bool isActionUsed(Spell spell) =>
      takesMajorAction(spell) && !combat.hasMajorAction;

  int spellpower(Spell spell) =>
      SpellRollService.spellpower(spell, attributes) +
      spellsInEffect.total((m) => m.spellpower);

  // The damage or healing at the power step, or null.
  SpellRoll? effectOf(Spell spell) => spell.rollAt(stepOf(spell));

  // That damage or healing as "2d6 + 3", or null.
  String? effectText(Spell spell) {
    final effect = effectOf(spell);

    return effect == null
        ? null
        : formatDamage(
            effect.diceCount,
            SpellRollService.effectModifier(effect, attributes),
          );
  }
}
