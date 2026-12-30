//lib/controllers/spell_turn_roller.dart

import 'dart:math';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/spell_death.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/services/spell_turn_service.dart';

// Rolls for the characters of one screen what the spells on the map wait for from
// turn to turn and in their zones: the tests of their targets, the tries to break
// free, and the damage
// and the healing of their casters. What comes of a test goes to the map, so every
// device knows of it, and the damage goes the way of any other.
class SpellTurnRoller {
  final BattleMapController battleMap;
  final TargetActionResolver targets;

  // See BattleRules.resolvesAttacks.
  final bool resolvesAttacks;

  final BattleMapActor Function() by;

  // Null for a token this screen does not roll for.
  final Character? Function(BattleMapToken token) characterOf;

  // Rolls the dice for the token. Null when nothing was rolled.
  final Future<DiceRollResult?> Function(BattleMapToken token, DiceRoll roll)
  roll;

  final void Function(
    BattleMapToken token,
    void Function(CharacterCombat combat) change,
  )
  changeCombat;

  // Whether the one who made a failed test may still make it again, see
  // RollFollowUpController.canReroll.
  final bool Function(DiceRollResult result) canReroll;

  // The casts that take off the spells of others. Null where nobody rolls for them.
  final SpellCastsController? casts;

  // One of so many sides, for how long a zone holds the one who failed. The dice of
  // the screen are not thrown for it.
  final int Function(int sides) rollDie;

  // What the failed tests that may be made again end with, by the ids of their rolls.
  final Map<String, void Function({required bool hasPassed})> _open = {};
  final Map<String, void Function(DiceRollResult reroll)> _openDispels = {};

  SpellTurnRoller({
    required this.battleMap,
    required this.targets,
    required this.resolvesAttacks,
    required this.by,
    required this.characterOf,
    required this.roll,
    required this.changeCombat,
    required this.canReroll,
    this.casts,
    int Function(int sides)? rollDie,
  }) : rollDie = rollDie ?? _randomDie;

  static final _random = Random();

  static int _randomDie(int sides) => _random.nextInt(sides) + 1;

  // What is awaited of the characters of this screen, or because of them.
  List<SpellTurnStep> get steps => [
    for (final step in SpellTurnService.stepsOf(battleMap.map))
      if (rollsFor(step.target) || _rollsForCasterOf(step.source)) step,
  ];

  bool rollsFor(BattleMapToken token) => characterOf(token) != null;

  List<SpellBump> get bumps => SpellTurnService.bumpsOf(battleMap.map);

  bool _rollsForCasterOf(LastingSpell spell) {
    final caster = battleMap.map.tokenById(spell.casterId);
    return caster != null && rollsFor(caster);
  }

  // The number one has to reach in a test against [source].
  static int targetNumberOf(LastingSpell source, Spell spell) =>
      source.spellpower + (spell.test?.spellpowerModifier ?? 0);

  // The target of [effect] makes [test] to be free of it.
  Future<void> rollTest(
    SpellEffect effect,
    DiceRoll test,
    AppLocalizations l10n,
  ) async {
    final map = battleMap.map;
    final target = map.tokenById(effect.targetId);
    final spell = findSpellById(effect.spellId);
    if (target == null || spell == null) return;

    final turnId = battleMap.turnId;
    final turn = SpellTurnService.turnOfTry(map, target.id);
    final result = await _rollAgainst(effect, spell, target, test, l10n);
    if (result == null) return;

    changeCombat(target, (combat) => _pay(combat, effect));
    final hasPassed = result.isSuccess ?? false;
    if (!hasPassed && canReroll(result)) {
      _open[result.id] = ({required hasPassed}) =>
          _settle(effect, turn, turnId, hasPassed: hasPassed);
      _resist(effect, turn, turnId, hasPassed: false, canReroll: true);
    } else {
      _settle(effect, turn, turnId, hasPassed: hasPassed);
    }
  }

  // The target makes [test] against [source].
  Future<DiceRollResult?> _rollAgainst(
    LastingSpell source,
    Spell spell,
    BattleMapToken target,
    DiceRoll test,
    AppLocalizations l10n,
  ) async {
    final caster = battleMap.map.tokenById(source.casterId);
    final character = characterOf(target);
    if (character == null) return null;

    final made = ActiveSpellService.withTestEffects(
      CombatEffectService.applyTo(
        test,
        character: character,
        nameOf: (one) => getCombatEffectName(one.kind, l10n.localeName),
      ),
      character: character,
      nameOf: (one) => getSpellName(one, l10n.localeName),
      isAgainstSpellpower: true,
    );
    final result = await roll(
      target,
      made
          .withTarget(
            caster == null ? null : TargetActionResolver.targetOf(caster),
          )
          .withTargetNumber(targetNumberOf(source, spell)),
    );
    if (result != null) {
      changeCombat(target, (combat) => combat.endNextTestEffects());
    }
    return result;
  }

  // The caster of [dispel] makes [test] against [items], and takes off those whose
  // spellpower it reaches. One that fails against any of them may be made again, and
  // then takes off what it reaches too.
  Future<void> rollDispel(
    SpellDispel dispel,
    List<DispelItem> items,
    DiceRoll test,
    AppLocalizations l10n,
  ) async {
    final caster = battleMap.map.tokenById(dispel.casterId);
    final character = caster == null ? null : characterOf(caster);
    if (caster == null || character == null || items.isEmpty) return;

    final made = ActiveSpellService.withTestEffects(
      CombatEffectService.applyTo(
        test,
        character: character,
        nameOf: (one) => getCombatEffectName(one.kind, l10n.localeName),
      ),
      character: character,
      nameOf: (one) => getSpellName(one, l10n.localeName),
      // It is the caster who acts, and resists nothing.
      isAgainstSpellpower: false,
    );
    final result = await roll(
      caster,
      made.withTargetNumber(
        [for (final item in items) item.spellpower].reduce(max),
      ),
    );
    if (result == null) return;

    changeCombat(caster, (combat) => combat.endNextTestEffects());
    casts?.endDispel(dispel, items);
    void takeOff(DiceRollResult result, List<DispelItem> items) =>
        casts?.takeOff(dispel, [
          for (final item in items)
            if (result.total >= item.spellpower) item,
        ]);
    takeOff(result, items);
    if (!(result.isSuccess ?? false) && canReroll(result)) {
      final left = [
        for (final item in items)
          if (result.total < item.spellpower) item,
      ];
      _openDispels[result.id] = (reroll) => takeOff(reroll, left);
    }
  }

  // -- Zones ------------------------------------------------------------------

  // The one in a zone makes [test] against it.
  Future<void> rollZoneTest(
    SpellZoneTestStep step,
    DiceRoll test,
    AppLocalizations l10n,
  ) async {
    final turnId = battleMap.turnId;
    final result = await _rollAgainst(
      step.zone,
      step.spell,
      step.target,
      test,
      l10n,
    );
    if (result == null) return;

    final hasPassed = result.isSuccess ?? false;
    if (!hasPassed && canReroll(result)) {
      _open[result.id] = ({required hasPassed}) =>
          _settleZone(step, result.id, turnId, hasPassed: hasPassed);
      _tellZone(step, turnId, hasPassed: false, canReroll: true);
    } else {
      _settleZone(step, result.id, turnId, hasPassed: hasPassed);
    }
  }

  bool _tellZone(
    SpellZoneTestStep step,
    String? turnId, {
    required bool hasPassed,
    bool canReroll = false,
    int? rounds,
  }) => battleMap.perform(
    SettleSpellZoneTest(
      eventId: step.event.id,
      hasPassed: hasPassed,
      canReroll: canReroll,
      rounds: rounds,
    ),
    by: by(),
    turnId: () => turnId,
  );

  // The test is over for good: the target falls or takes the damage that needs no
  // roll. A turn that is over or was taken back loses nothing.
  void _settleZone(
    SpellZoneTestStep step,
    String rollId,
    String? turnId, {
    required bool hasPassed,
  }) {
    final zone = step.zone;
    final dieSides = spellEffectRules[zone.spellId]?.roundsDie;
    final isCounted = _tellZone(
      step,
      turnId,
      hasPassed: hasPassed,
      rounds: hasPassed || dieSides == null ? null : rollDie(dieSides),
    );
    final rule = spellZoneRules[zone.spellId]?.eventOf(
      zone,
      step.event.trigger,
    );
    if (!isCounted || rule == null) return;

    if (hasPassed ? rule.knocksDownPassed : rule.knocksDownFailed) {
      changeCombat(step.target, (combat) => combat.fall());
    }
    if (!hasPassed && rule.dealsHalfMagic && resolvesAttacks) {
      targets.dealFixed(
        step.target,
        SpellRollService.halfMagic(zone.magic),
        isPenetrating: true,
        damageId: 'zone $rollId',
      );
    }
  }

  // The one caught by a blast makes [test] not to be held by its spell.
  Future<void> rollHoldTest(
    SpellHoldTest step,
    DiceRoll test,
    AppLocalizations l10n,
  ) async {
    final effect = step.effect;
    final turnId = battleMap.turnId;
    final result = await _rollAgainst(
      effect,
      step.spell,
      step.target,
      test,
      l10n,
    );
    if (result == null) return;

    final hasPassed = result.isSuccess ?? false;
    if (!hasPassed && canReroll(result)) {
      _open[result.id] = ({required hasPassed}) =>
          _resist(effect, null, turnId, hasPassed: hasPassed);
      _resist(effect, null, turnId, hasPassed: false, canReroll: true);
    } else {
      _resist(effect, null, turnId, hasPassed: hasPassed);
    }
  }

  // -- Losses of Health and deaths --------------------------------------------

  // The caster rolls the healing of a spell that has waited for the loss of Health.
  Future<void> rollWard(SpellWardStep step, AppLocalizations l10n) async {
    if (!rollsFor(step.caster)) return;

    final turnId = battleMap.turnId;
    final result = await roll(step.caster, wardRollOf(step, l10n));
    if (result == null) return;

    final isCounted = battleMap.perform(
      UseSpellWard(step.effect.castId, targetId: step.effect.targetId),
      by: by(),
      turnId: () => turnId,
    );
    if (isCounted && resolvesAttacks) targets.healTarget(result);
  }

  DiceRoll wardRollOf(SpellWardStep step, AppLocalizations l10n) => _rollBy(
    step.effect,
    step.spell,
    step.caster,
    step.roll,
    step.target,
    l10n,
  );

  // The caster rolls the damage of a blast. It pierces no armour, and is not that of the
  // spell itself for those that answer only to theirs.
  Future<void> rollBlast(SpellBlastStep step, AppLocalizations l10n) async {
    if (!rollsFor(step.caster)) return;

    final turnId = battleMap.turnId;
    final result = await roll(step.caster, blastRollOf(step, l10n));
    if (result == null) return;

    final isCounted = _useReaction(step.death, step.effect, turnId: turnId);
    if (!isCounted || !resolvesAttacks) return;

    targets.hitTargets(
      result,
      [
        for (final target in step.targets)
          (
            target: TargetActionResolver.targetOf(target),
            share: (dice: result.diceResults.length, bonus: 0),
          ),
      ],
      isPenetrating: step.roll.isPenetrating,
      isBlast: true,
    );
  }

  DiceRoll blastRollOf(SpellBlastStep step, AppLocalizations l10n) =>
      _rollBy(step.effect, step.spell, step.caster, step.roll, null, l10n);

  // The spell goes on to [next].
  void moveOn(SpellMoveStep step, BattleMapToken next) =>
      _useReaction(step.death, step.effect, nextTargetId: next.id);

  // Nothing comes of what the spell of [step] still has to do because of a death.
  void drop(SpellTurnStep step) {
    if (step
        case SpellBlastStep(:final death, :final effect) ||
            SpellMoveStep(:final death, :final effect)) {
      _useReaction(death, effect, isDropped: true);
    }
  }

  bool _useReaction(
    SpellDeath death,
    SpellEffect effect, {
    String? nextTargetId,
    bool isDropped = false,
    String? turnId,
  }) => battleMap.perform(
    UseDeathReaction(
      death.id,
      castId: effect.castId,
      nextTargetId: nextTargetId,
      isDropped: isDropped,
    ),
    by: by(),
    turnId: () => turnId ?? battleMap.turnId,
  );

  // The caster rolls the damage of a zone. Magic is that of the cast.
  //
  // TODO: Think over how to deal it only once. When the connection is lost for long
  // while the dice roll, the map takes [UseSpellZoneRoll] back and the button is there
  // again, but the damage of the first roll still comes, so a second roll deals it
  // twice. The same goes for [rollEffect] and for the Mana. An id made of the event
  // and the turn would tell a repeat, but a turn taken back has to deal it anew, and
  // TargetActionResolver._hit does not check the ids on its own device.
  Future<void> rollZone(SpellZoneRollStep step, AppLocalizations l10n) async {
    if (!rollsFor(step.caster) || !step.isReady) return;

    final turnId = battleMap.turnId;
    final result = await roll(step.caster, zoneRollOf(step, l10n));
    if (result == null) return;

    final isCounted = battleMap.perform(
      UseSpellZoneRoll([for (final event in step.events) event.id]),
      by: by(),
      turnId: () => turnId,
    );
    if (!isCounted || !resolvesAttacks) return;

    if (step.roll.kind.isMana) {
      targets.changeMana(result, [
        for (final target in step.targets)
          TargetActionResolver.targetOf(target),
      ], isLoss: step.roll.kind == SpellRollKind.manaLoss);
      return;
    }

    final isPenetrating = step.roll.isPenetrating;
    if (step.targets.length == 1) {
      targets.hitTarget(result, isPenetrating: isPenetrating);
      return;
    }
    targets.hitTargets(result, [
      for (final target in step.targets)
        (
          target: TargetActionResolver.targetOf(target),
          share: (dice: result.diceResults.length, bonus: 0),
        ),
    ], isPenetrating: isPenetrating);
  }

  DiceRoll zoneRollOf(SpellZoneRollStep step, AppLocalizations l10n) => _rollBy(
    step.zone,
    step.spell,
    step.caster,
    step.roll,
    step.targets.length == 1 ? step.target : null,
    l10n,
  );

  void dismiss(SpellZoneEvent event) =>
      battleMap.perform(DismissSpellZoneEvent(event.id), by: by());

  // -- Turns ------------------------------------------------------------------

  bool _resist(
    SpellEffect effect,
    int? turn,
    String? turnId, {
    required bool hasPassed,
    bool canReroll = false,
  }) => battleMap.perform(
    ResistSpellEffect(
      castId: effect.castId,
      targetId: effect.targetId,
      turn: turn,
      hasPassed: hasPassed,
      staysResisted: _ruleOf(effect)?.staysResisted ?? false,
      canReroll: canReroll,
    ),
    by: by(),
    turnId: () => turnId,
  );

  // The test is over for good. A turn that is over or was taken back loses nothing.
  void _settle(
    SpellEffect effect,
    int? turn,
    String? turnId, {
    required bool hasPassed,
  }) {
    final isCounted = _resist(effect, turn, turnId, hasPassed: hasPassed);
    if (hasPassed || !isCounted) return;
    if (!(_ruleOf(effect)?.escape.losesTurnOnFailure ?? false)) return;

    if (battleMap.map.tokenById(effect.targetId) case final target?) {
      changeCombat(target, (combat) => combat.endTurn());
    }
  }

  // The target gets rid of the spell without a test.
  void leave(SpellEffect effect) {
    final map = battleMap.map;
    final target = map.tokenById(effect.targetId);
    if (target == null || characterOf(target) == null) return;

    final isFree = battleMap.perform(
      ResistSpellEffect(
        castId: effect.castId,
        targetId: effect.targetId,
        turn: SpellTurnService.turnOfTry(map, target.id),
        hasPassed: true,
      ),
      by: by(),
    );
    if (isFree) changeCombat(target, (combat) => _pay(combat, effect));
  }

  static SpellTurnRule? _ruleOf(SpellEffect effect) =>
      spellEffectRules[effect.ruleId]?.turn;

  static void _pay(CharacterCombat combat, SpellEffect effect) {
    final cost = _ruleOf(effect)?.escape.cost ?? ActionCost.free;
    if (cost != ActionCost.free) combat.useAction(cost);
  }

  // The caster rolls what the spell does this turn. Magic is that of the cast.
  Future<void> rollEffect(SpellTurnRoll step, AppLocalizations l10n) async {
    final caster = characterOf(step.caster);
    if (caster == null || !step.isReady) return;

    final turnId = battleMap.turnId;
    final made = rollOf(step, l10n);
    final result = await roll(step.caster, made);
    if (result == null) return;

    final isCounted = battleMap.perform(
      UseSpellEffectRoll(
        castId: step.effect.castId,
        targetId: step.effect.targetId,
        turn: step.turn,
      ),
      by: by(),
      turnId: () => turnId,
    );
    if (!isCounted || !resolvesAttacks) return;

    if (step.roll.kind == SpellRollKind.healing) {
      targets.healTarget(result);
    } else {
      targets.hitTarget(result, isPenetrating: step.roll.isPenetrating);
    }
  }

  DiceRoll rollOf(SpellTurnRoll step, AppLocalizations l10n) => _rollBy(
    step.effect,
    step.spell,
    step.caster,
    step.roll,
    step.target,
    l10n,
  );

  // What [casterToken] rolls for [source]. Magic is that of the cast.
  DiceRoll _rollBy(
    LastingSpell source,
    Spell spell,
    BattleMapToken casterToken,
    SpellRoll spellRoll,
    BattleMapToken? target,
    AppLocalizations l10n,
  ) {
    final caster = characterOf(casterToken);
    final made =
        SpellRollService.createEffectRoll(
          spell: spell,
          step: source.step,
          attributes: [
            CharacterAttribute(
              name: SpellRollService.magicAttribute,
              baseValue: source.magic,
            ),
            if (source is SpellEffect)
              CharacterAttribute(
                name: SpellRollService.willpowerAttribute,
                baseValue: source.willpower,
              ),
          ],
          attributeLabel: l10n.attribute,
          bonusLabel: l10n.spellBonus,
          roll: spellRoll,
        )!.withTarget(
          target == null ? null : TargetActionResolver.targetOf(target),
        );

    return caster == null
        ? made
        : ActiveSpellService.applyTo(
            made,
            character: caster,
            nameOf: (one) => getSpellName(one, l10n.localeName),
          );
  }

  // The roll [first] was made again as [reroll], or stands as it is. Does nothing for
  // any roll but a failed test of [rollTest], [rollZoneTest] or [rollDispel].
  void settleRoll(DiceRollResult first, {DiceRollResult? reroll}) {
    _open.remove(first.id)?.call(hasPassed: reroll?.isSuccess ?? false);
    final takeOff = _openDispels.remove(first.id);
    if (reroll != null) takeOff?.call(reroll);
  }

  // How the one with the effect [one] on them may break free of it by a try of their
  // own choice. Null when they may not, or it is not for this screen to roll.
  ({SpellTurnRule rule, SpellEscapeState state})? escapeOf(TokenEffect one) {
    final map = battleMap.map;
    final target = map.tokenById(one.effect.targetId);
    final rule = SpellTurnService.escapeRuleOf(map, one);
    if (target == null || rule == null || !rollsFor(target)) return null;

    return (
      rule: rule,
      state: SpellTurnService.escapeStateOf(map, one.effect, rule),
    );
  }
}
