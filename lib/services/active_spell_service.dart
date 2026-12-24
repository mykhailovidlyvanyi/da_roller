//lib/services/active_spell_service.dart

import 'dart:math';

import 'package:collection/collection.dart';

import 'package:da_roller/data/spells/spell_durations.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/services/spell_roll_service.dart';

// What a spell in effect changes on the sheet.
class SpellModifiers {
  final int defence;

  // Defence set to the spellpower, as Arcane Shield does. Null otherwise.
  final int? shieldDefence;
  final int armor;
  final int speed;
  final int attack;
  final int meleeDamage;

  // Extra d6 of melee damage.
  final int meleeDamageDice;

  // Damage of primal attack spells.
  final int primalDamage;
  final int spellpower;

  // Extra Mana for every spell cast.
  final int castingCost;

  // Added to the stunt points of a roll that generates them.
  final int stuntPoints;

  // How much less Pierce Armor costs with a melee weapon.
  final int pierceArmorDiscount;

  const SpellModifiers({
    this.defence = 0,
    this.shieldDefence,
    this.armor = 0,
    this.speed = 0,
    this.attack = 0,
    this.meleeDamage = 0,
    this.meleeDamageDice = 0,
    this.primalDamage = 0,
    this.spellpower = 0,
    this.castingCost = 0,
    this.stuntPoints = 0,
    this.pierceArmorDiscount = 0,
  });
}

// A spell in effect with what it changes now.
typedef SpellInEffect = ({
  ActiveSpell active,
  Spell spell,
  SpellModifiers modifiers,

  // Whether the player can tell if the spell is on the caster or on someone
  // else. Only for spells whose numbers the app applies.
  bool hasChoiceOfTarget,
});

extension SpellsInEffect on Iterable<SpellInEffect> {
  int total(int Function(SpellModifiers modifiers) value) =>
      map((inEffect) => value(inEffect.modifiers)).sum;

  // The best Defence a shield sets, or null without one.
  int? get shieldDefence =>
      map((inEffect) => inEffect.modifiers.shieldDefence).nonNulls.maxOrNull;
}

// The spells the character cast that still last.
class ActiveSpellService {
  ActiveSpellService._();

  static const Set<String> _selfOrOther = {
    'haste',
    'heroic_aura',
    'heroic_defense',
    'frost_weapons',
    'flaming_weapons',
    'telekinetic_weapons',
    'entropic_cloud',
  };

  // The spell [result] put in effect, or null when the roll is not a
  // successful cast of a spell that lasts.
  static ActiveSpell? fromCastingRoll(
    DiceRollResult result,
    Character character,
  ) {
    final subject = result.roll.subject;
    if (subject is! SpellcastingRollSubject || result.isSuccess != true) {
      return null;
    }

    final spell = findSpellById(subject.spellId);
    final duration = spellDurations[subject.spellId];
    if (spell == null || duration == null) return null;

    final magic = _magic(character);
    final rounds = switch (duration.kind) {
      SpellDurationKind.rounds => duration.rounds,
      SpellDurationKind.magicRounds => max(1, magic),
      SpellDurationKind.halfMagicRounds => max(1, magic ~/ 2),
      SpellDurationKind.dragonDieRounds => result.diceResults.last,
      SpellDurationKind.encounter || SpellDurationKind.long => null,
    };
    final paidRounds = spell.scaling?.unit == SpellScalingUnit.round
        ? subject.step
        : 0;
    final maxSteps = spell.scaling?.maxSteps;

    return ActiveSpell(
      spellId: spell.id,
      step: subject.step,
      roundsLeft: rounds == null ? null : rounds + paidRounds,
      upkeep: duration.upkeep,
      extensionsLeft: duration.upkeep == null || maxSteps == null
          ? null
          : maxSteps - paidRounds,
      endsWithEncounter: duration.kind == SpellDurationKind.encounter,
      castId: result.id,
    );
  }

  // Puts [cast] in effect. A spell cast again on the same target replaces the
  // old one; an attack may be on another enemy, so it does not.
  static void start(ActiveSpell cast, Character character) {
    final combat = character.combat;

    for (final active in combat.spells) {
      if (replaces(cast, active)) combat.removeSpell(active);
    }
    combat.addSpell(cast);
  }

  static bool replaces(ActiveSpell cast, ActiveSpell active) {
    final isAttack = findSpellById(cast.spellId)?.type == SpellType.attack;
    final isSame =
        !isAttack &&
        active.spellId == cast.spellId &&
        active.onSelf == cast.onSelf;

    return isSame || _excludes(active.spellId, cast.spellId);
  }

  // Death Magic and Death Syphon cancel each other.
  static bool _excludes(String a, String b) =>
      a != b && const {'death_magic', 'death_syphon'}.containsAll({a, b});

  static List<SpellInEffect> spellsInEffect(Character character) {
    final actives = character.combat.spells;
    final spellpowerBonus = actives
        .map((active) => _spellpowerBonus(active))
        .sum;

    return [
      for (final active in actives)
        if (findSpellById(active.spellId) case final spell?)
          (
            active: active,
            spell: spell,
            modifiers: _modifiers(active, spell, character, spellpowerBonus),
            hasChoiceOfTarget: _selfOrOther.contains(spell.id),
          ),
    ];
  }

  static int _spellpowerBonus(ActiveSpell active) => switch (active.spellId) {
    _ when active.needsUpkeep => 0,
    'fade_shield' || 'spell_might' => 2,
    'spell_wisp' => 1,
    _ => 0,
  };

  static SpellModifiers _modifiers(
    ActiveSpell active,
    Spell spell,
    Character character,
    int spellpowerBonus,
  ) {
    // Until its upkeep is paid the spell does not go on.
    if (!active.onSelf || active.needsUpkeep) return const SpellModifiers();

    final magic = _magic(character);
    int shield() =>
        SpellRollService.spellpower(spell, character.attributes) +
        spellpowerBonus;

    return switch (active.spellId) {
      'haste' => const SpellModifiers(speed: 10),
      // Does nothing for a mage in armour.
      'rock_armor' => SpellModifiers(
        armor: character.equippedArmor == null ? max(0, magic) : 0,
      ),
      'heroic_aura' => const SpellModifiers(defence: 2),
      'heroic_defense' => const SpellModifiers(defence: 5, armor: 2),
      'arcane_shield' => SpellModifiers(shieldDefence: shield()),
      'fade_shield' => SpellModifiers(
        shieldDefence: shield(),
        spellpower: _spellpowerBonus(active),
      ),
      'spell_wisp' => SpellModifiers(spellpower: _spellpowerBonus(active)),
      'spell_might' => SpellModifiers(
        spellpower: _spellpowerBonus(active),
        castingCost: 2,
        stuntPoints: 2,
      ),
      'aura_of_might' ||
      'frost_weapons' => const SpellModifiers(meleeDamage: 2),
      'flaming_weapons' => const SpellModifiers(meleeDamageDice: 1),
      'telekinetic_weapons' => SpellModifiers(
        meleeDamage: max(0, magic),
        pierceArmorDiscount: 1,
      ),
      'elemental_mastery' => const SpellModifiers(primalDamage: 2),
      'entropic_cloud' => const SpellModifiers(attack: 2, stuntPoints: 1),
      _ => const SpellModifiers(),
    };
  }

  // [roll] with what the spells add to attacks, to melee damage and to the
  // damage of primal attack spells.
  static DiceRoll applyTo(
    DiceRoll roll, {
    required Character character,
    required String Function(Spell spell) nameOf,
  }) =>
      roll.withEffects(rollEffects(roll, character: character, nameOf: nameOf));

  // What every spell adds to [roll], without those that add nothing.
  static List<RollEffect> rollEffects(
    DiceRoll roll, {
    required Character character,
    required String Function(Spell spell) nameOf,
  }) {
    final subject = roll.subject;
    final effects = <RollEffect>[];

    for (final (:active, :spell, :modifiers, hasChoiceOfTarget: _)
        in spellsInEffect(character)) {
      void add(int bonus, {int extraDice = 0}) {
        if (bonus == 0 && extraDice == 0) return;
        effects.add((name: nameOf(spell), bonus: bonus, extraDice: extraDice));
      }

      if (roll.type == DiceRollType.attack) {
        add(modifiers.attack);
      } else if (subject is DamageRollSubject &&
          subject.weapon is MeleeWeapon) {
        // Weapon spells need a weapon; Aura of Might works with fists too.
        final isUnarmed = subject.weapon!.id == character.unarmedWeapon.id;
        if (isUnarmed && active.spellId != 'aura_of_might') continue;

        add(modifiers.meleeDamage, extraDice: modifiers.meleeDamageDice);
      } else if (subject is SpellEffectRollSubject && !subject.isHealing) {
        final rolled = findSpellById(subject.spellId);

        if (rolled?.school == SpellSchool.primal &&
            rolled?.type == SpellType.attack) {
          add(modifiers.primalDamage);
        }
      }
    }

    return effects;
  }

  static int _magic(Character character) => SpellRollService.attributeValue(
    character.attributes,
    SpellRollService.magicAttribute,
  );
}
