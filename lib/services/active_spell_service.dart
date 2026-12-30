//lib/services/active_spell_service.dart

import 'dart:math';

import 'package:collection/collection.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/spells/spell_durations.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_modifiers.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/spell_effect_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';

export 'package:da_roller/models/spells/spell_modifiers.dart';

// A spell in effect with what it changes now.
typedef SpellInEffect = ({
  // Null for a spell somebody else has cast on the character.
  ActiveSpell? active,
  Spell spell,
  SpellModifiers modifiers,

  // Whether the player can tell if the spell is on the caster or on someone
  // else. Only for spells whose numbers the app applies, and without a token of
  // the battle map: there the cast itself tells whom it is on.
  bool hasChoiceOfTarget,

  // The same spell on the token of the character. Null when it is not there.
  TokenEffect? onToken,
});

extension SpellsInEffect on Iterable<SpellInEffect> {
  int total(int Function(SpellModifiers modifiers) value) =>
      map((inEffect) => value(inEffect.modifiers)).sum;

  // The best Defence a shield sets, or null without one.
  int? get shieldDefence =>
      map((inEffect) => inEffect.modifiers.shieldDefence).nonNulls.maxOrNull;

  bool get isImmuneToDamage => any((one) => one.modifiers.isImmuneToDamage);

  bool get blocksHealing => any((one) => one.modifiers.blocksHealing);

  bool get blocksStuntPoints => any((one) => one.modifiers.blocksStuntPoints);

  bool get isAsleep => any(
    (one) =>
        (one.onToken?.isWorking ?? false) &&
        (spellEffectRules[one.spell.id]?.turn?.isSleep ?? false),
  );

  // What a spell that does more than add to Defence changes [defence] by: one that
  // sets it, whatever has been added, or takes the [dexterity] in it away. Null when
  // there is none. With several the lowest Defence counts.
  ({Spell spell, int change})? defenceChange(
    int defence, {
    required int dexterity,
  }) {
    final setting = _lowest((m) => m.setDefence);
    if (setting != null) {
      return (spell: setting.spell, change: setting.value - defence);
    }

    final losing = firstWhereOrNull(
      (one) => one.modifiers.losesDexterityToDefence,
    );
    return losing == null || dexterity <= 0
        ? null
        : (spell: losing.spell, change: -dexterity);
  }

  // The same for [speed]. Several spells that take a part of it take the greatest
  // one, once the Dexterity is gone.
  List<({Spell spell, int change})> speedChanges(
    int speed, {
    required int dexterity,
  }) {
    final setting = _lowest((m) => m.setSpeed);
    if (setting != null) {
      return [(spell: setting.spell, change: setting.value - speed)];
    }

    final losing = dexterity <= 0
        ? null
        : firstWhereOrNull((one) => one.modifiers.losesDexterityToSpeed);
    final left = losing == null ? speed : speed - dexterity;
    final cutting = where((one) => one.modifiers.speedCutPercent > 0)
        .sorted(
          (a, b) => b.modifiers.speedCutPercent - a.modifiers.speedCutPercent,
        )
        .firstOrNull;

    return [
      if (losing != null) (spell: losing.spell, change: -dexterity),
      if (cutting != null && left > 0)
        (
          spell: cutting.spell,
          change: -(left * cutting.modifiers.speedCutPercent / 100).ceil(),
        ),
    ];
  }

  ({Spell spell, int value})? _lowest(
    int? Function(SpellModifiers modifiers) valueOf,
  ) => [
    for (final one in this)
      if (valueOf(one.modifiers) case final value?)
        (spell: one.spell, value: value),
  ].sorted((a, b) => a.value - b.value).firstOrNull;

  // The spells that forbid each part of a turn, see SpellRestriction.
  Iterable<SpellInEffect> get forbiddingRuns => _with({
    SpellRestriction.noActions,
    SpellRestriction.noMoveOrAttack,
    SpellRestriction.noMove,
    SpellRestriction.noRun,
  });

  Iterable<SpellInEffect> get forbiddingCasts =>
      where((one) => one.modifiers.blocksCasting);

  Iterable<SpellInEffect> get forbiddingAll =>
      _with({SpellRestriction.noActions});

  Iterable<SpellInEffect> get forbiddingMoves => _with({
    SpellRestriction.noActions,
    SpellRestriction.noMoveOrAttack,
    SpellRestriction.noMove,
  });

  Iterable<SpellInEffect> get forbiddingAttacks =>
      _with({SpellRestriction.noActions, SpellRestriction.noMoveOrAttack});

  Iterable<SpellInEffect> get forbiddingMajorActions =>
      _with({SpellRestriction.noActions, SpellRestriction.noMajorAction});

  Iterable<SpellInEffect> _with(Set<SpellRestriction> restrictions) =>
      where((one) => restrictions.contains(one.modifiers.restriction));
}

// The spells the character cast that still last.
class ActiveSpellService {
  ActiveSpellService._();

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
      SpellDurationKind.rounds || SpellDurationKind.minutes => duration.rounds,
      SpellDurationKind.magicRounds => max(1, magic),
      SpellDurationKind.halfMagicRounds => max(1, magic ~/ 2),
      SpellDurationKind.dragonDieRounds => result.diceResults.last,
      SpellDurationKind.encounter || SpellDurationKind.long => null,
    };
    final paidRounds = switch (spell.scaling?.unit) {
      SpellScalingUnit.round => subject.step,
      SpellScalingUnit.minute => subject.step * SpellDuration.roundsPerMinute,
      _ => 0,
    };
    final maxSteps = spell.scaling?.maxSteps;

    return ActiveSpell(
      spellId: spell.id,
      step: subject.step,
      roundsLeft: rounds == null ? null : rounds + paidRounds,
      isOfMinutes: duration.kind == SpellDurationKind.minutes,
      upkeep: duration.upkeep,
      extensionsLeft: duration.upkeep == null || maxSteps == null
          ? null
          : maxSteps - paidRounds,
      endsWithEncounter: duration.kind == SpellDurationKind.encounter,
      castId: result.id,
    );
  }

  // Puts [cast] in effect. Without the battle map nobody knows its target, so a
  // spell cast again replaces the old one; an attack may be on another enemy, so it
  // does not. On the map a target on whom it works keeps the old one, see
  // BattleMap, and a cast that works on nobody is taken off the sheet, see
  // SpellEffectsController.
  static void start(ActiveSpell cast, Character character) {
    final combat = character.combat;
    final isOnMap = combat.tokenEffects != null && isPutOnTokens(cast.spellId);

    for (final active in combat.spells) {
      if (isOnMap
          ? _excludes(active.spellId, cast.spellId)
          : replaces(cast, active)) {
        combat.removeSpell(active);
      }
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

  // Whether what the spell does is kept on the battle map: on its tokens or in a zone.
  static bool isPutOnTokens(String spellId) =>
      spellEffectRules.containsKey(spellId) || isZone(spellId);

  static bool isZone(String spellId) => spellZoneRules.containsKey(spellId);

  // Whether [active] is there on the map, whatever comes of the tests of its cast.
  static bool isZoneOnMap(ActiveSpell active) =>
      active.isOnMap && isZone(active.spellId);

  // What the spells the character cast and those on their token change. A spell
  // that is in both counts once.
  static List<SpellInEffect> spellsInEffect(Character character) {
    final combat = character.combat;
    final onToken = combat.tokenEffects ?? const <TokenEffect>[];
    final own = {
      for (final one in onToken)
        if (one.isOwn || one.isFromZone) one.effect.castId: one,
    };
    final spellpowerBonus = combat.spells
        .where((active) => _countsBySheet(active, combat))
        .map((active) => _ruleOf(active)?.modifiers?.spellpower ?? 0)
        .sum;

    return [
      for (final active in combat.spells)
        if (findSpellById(active.spellId) case final spell?)
          if (_countsBySheet(active, combat))
            (
              active: active,
              spell: spell,
              modifiers: _bySheet(active, spell, character, spellpowerBonus),
              hasChoiceOfTarget: _hasChoiceOfTarget(active, combat),
              onToken: null,
            )
          else
            (
              active: active,
              spell: spell,
              modifiers: switch (own[active.castId]) {
                final one? => _onSheet(one.modifiers, one, character),
                null => const SpellModifiers(),
              },
              hasChoiceOfTarget: _hasChoiceOfTarget(active, combat),
              onToken: own[active.castId],
            ),
      for (final one in onToken)
        if (!combat.spells.any(
          (active) =>
              (one.isOwn || one.isFromZone) &&
              active.castId == one.effect.castId,
        ))
          if (findSpellById(one.effect.spellId) case final spell?)
            (
              active: null,
              spell: spell,
              modifiers: _onSheet(one.modifiers, one, character),
              hasChoiceOfTarget: false,
              onToken: one,
            ),
    ];
  }

  static SpellEffectRule? _ruleOf(ActiveSpell active) =>
      spellEffectRules[active.spellId];

  // Whether [active] works by itself, as without the battle map.
  static bool _countsBySheet(ActiveSpell active, CharacterCombat combat) =>
      active.onSelf &&
      // Until its upkeep is paid the spell does not go on.
      !active.needsUpkeep &&
      _ruleOf(active) != null &&
      findSpellById(active.spellId)?.type != SpellType.attack &&
      !(isPutOnTokens(active.spellId) &&
          (active.isOnMap || combat.tokenEffects != null));

  static bool _hasChoiceOfTarget(ActiveSpell active, CharacterCombat combat) {
    final rule = _ruleOf(active);

    return rule != null &&
        rule.canBeOnOther &&
        !(isPutOnTokens(active.spellId) &&
            (active.isOnMap || combat.tokenEffects != null));
  }

  static SpellModifiers _bySheet(
    ActiveSpell active,
    Spell spell,
    Character character,
    int spellpowerBonus,
  ) {
    final rule = _ruleOf(active)!;
    final own = rule.modifiers?.spellpower ?? 0;

    return _forArmor(
      rule,
      character,
      SpellEffectService.withPrimalBonus(
        spell.id,
        SpellEffectService.modifiersOf(
          rule,
          magic: _magic(character),
          // Its own bonus is added there.
          spellpower:
              SpellRollService.spellpower(spell, character.attributes) +
              spellpowerBonus -
              own,
        ),
        character.combat.spells
            .where((other) => _countsBySheet(other, character.combat))
            .map((other) => _ruleOf(other)?.modifiers?.primalDamage ?? 0)
            .sum,
      ),
    );
  }

  static SpellModifiers _onSheet(
    SpellModifiers modifiers,
    TokenEffect one,
    Character character,
  ) => switch (spellEffectRules[one.effect.ruleId]) {
    final rule? => _forArmor(rule, character, modifiers),
    null => modifiers,
  };

  // Rock Armor does nothing for a mage in armour.
  static SpellModifiers _forArmor(
    SpellEffectRule rule,
    Character character,
    SpellModifiers modifiers,
  ) =>
      rule.magicBonus == SpellMagicBonus.armor &&
          character.equippedArmor != null
      ? const SpellModifiers()
      : modifiers;

  // -- Attributes -------------------------------------------------------------

  // [character] with what the spells in effect add to the attributes now, in place
  // of what they added before.
  static Character withAttributeEffects(Character character) =>
      _withEffects(character, spellsInEffect(character));

  // The same without them, for what is kept longer than a spell.
  static Character withoutAttributeEffects(Character character) =>
      _withEffects(character, const []);

  static Character _withEffects(
    Character character,
    List<SpellInEffect> spells,
  ) {
    final attributes = [
      for (final attribute in character.attributes)
        attribute.copyWith(
          effects: [
            for (final (
                  :spell,
                  :modifiers,
                  active: _,
                  hasChoiceOfTarget: _,
                  onToken: _,
                )
                in spells)
              if (modifiers.attribute(attribute.name) case final value
                  when value != 0)
                (spellId: spell.id, value: value),
          ],
        ),
    ];

    return const ListEquality<CharacterAttribute>().equals(
          character.attributes,
          attributes,
        )
        ? character
        : character.copyWith(attributes: attributes);
  }

  // -- Rolls ------------------------------------------------------------------

  // [roll] with what the spells add to tests, to melee damage and to the damage of
  // primal attack spells.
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

    for (final (:spell, :modifiers, active: _, hasChoiceOfTarget: _, onToken: _)
        in spellsInEffect(character)) {
      void add(int bonus, {int extraDice = 0, bool isPenetrating = false}) {
        if (bonus == 0 && extraDice == 0) return;
        effects.add((
          name: nameOf(spell),
          bonus: bonus,
          extraDice: extraDice,
          isPenetrating: isPenetrating,
        ));
      }

      if (CombatEffectService.isTest(roll)) {
        add(
          modifiers.tests +
              switch (roll.type) {
                DiceRollType.attack =>
                  modifiers.attack +
                      (_isMelee(subject)
                          ? modifiers.meleeAttack
                          : modifiers.rangedAttack),
                DiceRollType.spellcasting => modifiers.spellcasting,
                _ => _isOfWillpower(subject) ? modifiers.willpowerTests : 0,
              },
        );
      } else if (subject is DamageRollSubject) {
        add(modifiers.damage);
        if (subject.weapon is! MeleeWeapon) continue;

        // Weapon spells need a weapon; Aura of Might works with fists too.
        final isUnarmed = subject.weapon!.id == character.unarmedWeapon.id;
        final worksUnarmed = spellEffectRules[spell.id]?.worksUnarmed ?? false;
        if (isUnarmed && !worksUnarmed) continue;

        add(modifiers.meleeDamage, extraDice: modifiers.meleeDamageDice);
        add(modifiers.penetratingMeleeDamage, isPenetrating: true);
      } else if (subject is SpellEffectRollSubject &&
          !subject.isHealing &&
          !subject.isMana) {
        final rolled = findSpellById(subject.spellId);

        if (rolled?.school == SpellSchool.primal &&
            rolled?.type == SpellType.attack) {
          add(modifiers.primalDamage);
        }
      }
    }

    return effects;
  }

  // Whether the damage [roll] of [character] is of a weapon that hurts those only magic
  // does: a melee one a spell has enchanted, or the Arcane Lance.
  static bool isOfMagicWeapon(DiceRoll roll, Character character) {
    final subject = roll.subject;

    if (subject is! DamageRollSubject) return false;
    if (subject.weapon?.id == EquipmentCatalog.arcaneLance.id) return true;

    return subject.weapon is MeleeWeapon &&
        subject.weapon!.id != character.unarmedWeapon.id &&
        spellsInEffect(character).any(
          (one) =>
              (spellEffectRules[one.spell.id]?.enchantsWeapons ?? false) &&
              one.active?.needsUpkeep != true &&
              (one.onToken?.isWorking ?? true),
        );
  }

  // An attack of a weapon nobody told of is one at close range.
  static bool _isMelee(DiceRollSubject? subject) => switch (subject) {
    AttackRollSubject(:final weapon?) => weapon is MeleeWeapon,
    _ => true,
  };

  static bool _isOfWillpower(DiceRollSubject? subject) => switch (subject) {
    AttributeRollSubject(:final attributeName) ||
    FocusRollSubject(:final attributeName) => attributeName == 'WILLPOWER',
    _ => false,
  };

  // [roll], a test made apart from the sheet, with what the spells add to it.
  static DiceRoll withTestEffects(
    DiceRoll roll, {
    required Character character,
    required String Function(Spell spell) nameOf,
    required bool isAgainstSpellpower,
    String? castSpellId,
  }) {
    final made = applyTo(roll, character: character, nameOf: nameOf);
    return isAgainstSpellpower
        ? againstSpellpower(
            made,
            character: character,
            nameOf: nameOf,
            castSpellId: castSpellId,
          )
        : made;
  }

  // [roll], a test against the spellpower of somebody's spell, with what the spells
  // add to such tests only. [castSpellId] is the spell when it has just been cast, for
  // the penalty of those who sleep, see SpellEffectRule.sleeperTest.
  static DiceRoll againstSpellpower(
    DiceRoll roll, {
    required Character character,
    required String Function(Spell spell) nameOf,
    String? castSpellId,
  }) => roll.withEffects([
    if (spellEffectRules[castSpellId]?.sleeperTest case final bonus?
        when bonus != 0 && spellsInEffect(character).isAsleep)
      (
        name: nameOf(findSpellById(castSpellId!)!),
        bonus: bonus,
        extraDice: 0,
        isPenetrating: false,
      ),
    for (final one in spellsInEffect(character))
      if (one.modifiers.testsAgainstSpellpower case final bonus when bonus != 0)
        (
          name: nameOf(one.spell),
          bonus: bonus,
          extraDice: 0,
          isPenetrating: false,
        ),
  ]);

  // What the spells on the target of [roll], [onTarget], add to it: to an attack
  // against them, or to its damage.
  static List<RollEffect> effectsAgainst(
    DiceRoll roll,
    Iterable<TokenEffect> onTarget, {
    required String Function(Spell spell) nameOf,
  }) => [
    for (final one in onTarget)
      if (findSpellById(one.effect.spellId) case final spell?)
        if (_bonusAgainst(roll, one.modifiers) case final bonus when bonus != 0)
          (
            name: nameOf(spell),
            bonus: bonus,
            extraDice: 0,
            isPenetrating: false,
          ),
  ];

  static int _bonusAgainst(DiceRoll roll, SpellModifiers modifiers) =>
      roll.type == DiceRollType.attack
      ? modifiers.attackAgainst
      : roll.subject is DamageRollSubject
      ? modifiers.damageAgainst
      : 0;

  // The stunt points an attack on that target gives once it hits, without doubles too.
  static List<StuntPointBonus> stuntPointsAgainst(
    DiceRoll roll,
    Iterable<TokenEffect> onTarget, {
    required String Function(Spell spell) nameOf,
  }) => [
    if (roll.type == DiceRollType.attack)
      for (final one in onTarget)
        if (findSpellById(one.effect.spellId) case final spell?
            when one.modifiers.stuntPointsAgainst != 0)
          (name: nameOf(spell), bonus: one.modifiers.stuntPointsAgainst),
  ];

  static int _magic(Character character) => SpellRollService.attributeValue(
    character.attributes,
    SpellRollService.magicAttribute,
  );
}
