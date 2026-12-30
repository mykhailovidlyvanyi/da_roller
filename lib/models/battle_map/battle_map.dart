//lib/models/battle_map/battle_map.dart

import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';

import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spell_mana.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_death.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/spells/spell_area.dart';

// A field of hexagons with tokens on it, at most one on each hexagon. It
// never changes: every action gives a new map.
class BattleMap {
  static const int columns = 30;
  static const int rows = 20;

  // Metres from the middle of one hexagon to the next. English shows the
  // same numbers as yards.
  static const int metersPerCell = 2;

  // Heroes appear in columns near the left edge, NPCs in the last ones.
  static const int spawnZoneColumns = 3;

  // The first column of the zone of the heroes. The columns before it lie
  // under the status and the attributes of the hero on the screen of the map.
  static const int heroZoneFirstColumn = 3;

  final List<BattleMapToken> tokens;

  // The fight that goes on, null while there is none. A map with no tokens has
  // none.
  final Encounter? encounter;

  // The spells that last on the tokens. A token that leaves the map loses its own.
  final List<SpellEffect> effects;

  // The spells that last in places of the map, or around their casters.
  final List<SpellZone> zones;

  // What the zones wait for now, and the tokens a spell pushed into something.
  final List<SpellZoneEvent> zoneEvents;

  // The deaths some spells answer to.
  final List<SpellDeath> deaths;

  const BattleMap()
    : tokens = const [],
      encounter = null,
      effects = const [],
      zones = const [],
      zoneEvents = const [],
      deaths = const [];

  factory BattleMap._(
    Iterable<BattleMapToken> tokens,
    Encounter? encounter,
    Iterable<SpellEffect> effects,
    Iterable<SpellZone> zones,
    Iterable<SpellZoneEvent> zoneEvents,
    Iterable<SpellDeath> deaths,
  ) {
    final ids = {for (final token in tokens) token.id};
    // A zone around the caster goes with their token.
    final left = [
      for (final zone in zones)
        if (zone.center != null || ids.contains(zone.casterId)) zone,
    ];
    final castIds = {for (final zone in left) zone.castId};

    return BattleMap._raw(
      List.unmodifiable(tokens),
      ids.isEmpty ? null : encounter,
      List.unmodifiable(
        effects.where((effect) => ids.contains(effect.targetId)),
      ),
      // Nobody is left to see them.
      List.unmodifiable(ids.isEmpty ? const [] : left),
      List.unmodifiable(
        zoneEvents.where(
          (event) =>
              ids.contains(event.targetId) &&
              (event.trigger == SpellZoneTrigger.bumped ||
                  castIds.contains(event.castId)),
        ),
      ),
      List.unmodifiable(deaths.where((death) => ids.contains(death.tokenId))),
    );
  }

  const BattleMap._raw(
    this.tokens,
    this.encounter,
    this.effects,
    this.zones,
    this.zoneEvents,
    this.deaths,
  );

  BattleMap _copy({
    Iterable<BattleMapToken>? tokens,
    Encounter? Function()? encounter,
    Iterable<SpellEffect>? effects,
    Iterable<SpellZone>? zones,
    Iterable<SpellZoneEvent>? zoneEvents,
    Iterable<SpellDeath>? deaths,
  }) => BattleMap._(
    tokens ?? this.tokens,
    encounter == null ? this.encounter : encounter(),
    effects ?? this.effects,
    zones ?? this.zones,
    zoneEvents ?? this.zoneEvents,
    deaths ?? this.deaths,
  );

  // This map with other tokens, and the fight that goes on with them.
  BattleMap _withTokens(Iterable<BattleMapToken> tokens) =>
      _copy(tokens: tokens)._settled();

  BattleMap withEncounter(Encounter? encounter) =>
      _copy(encounter: () => encounter)._settled();

  // The turn never stays with a token that has left the map, and no spell stays
  // when its rounds are over.
  BattleMap _settled() {
    final settled = encounter?.settled(isPresent: _isPresent, canAct: _canAct);
    final map = identical(settled, encounter)
        ? this
        : _copy(encounter: () => settled);

    final left = map._withoutEnded()._withoutSpirits();
    return left.tokens.length == tokens.length ? left : left._settled();
  }

  // A spirit stays only as long as the spell that keeps it.
  BattleMap _withoutSpirits() {
    if (!tokens.any((token) => token.isSpirit)) return this;

    final kept = {
      for (final effect in effects)
        if (effect.part == SpellEffectPart.spirit) effect.targetId,
    };
    return tokens.every((token) => !token.isSpirit || kept.contains(token.id))
        ? this
        : _copy(
            tokens: tokens.where(
              (token) => !token.isSpirit || kept.contains(token.id),
            ),
          );
  }

  // -- Spell effects ----------------------------------------------------------

  // The spells on the token [tokenId], those that wait for their upkeep too.
  List<SpellEffect> effectsOn(String tokenId) => [
    for (final effect in effects)
      if (effect.targetId == tokenId) effect,
  ];

  // The rounds [spell] still has, the current one included: 0 when it waits for
  // its upkeep. Null for one that is not counted in rounds now.
  int? roundsLeftOf(LastingSpell spell) {
    if (_ownTurnsLeftOf(spell) case final left?) return left > 0 ? left : null;
    if (spell
        case SpellEffect(
          span: SpellEffectSpan.targetTurn,
          :final targetId,
          :final part,
          :final putAt,
          :final rounds?,
        )
        when part != SpellEffectPart.spirit || spell.endRound == null) {
      final isTheirTurn = encounter?.currentId == targetId;
      return max(1, putAt + rounds - turnsOf(targetId) + (isTheirTurn ? 1 : 0));
    }
    if (spell.endRound case final endRound?) {
      return max(0, endRound - _roundOf(spell.casterId));
    }
    return spell.span == SpellEffectSpan.minutes ? null : spell.rounds;
  }

  // TODO: Count right after StepTurnBack goes back to the round before. It lowers the
  // round, but Combatant.startedRound and turns stay as in the turn that was undone. So
  // what counts the turns of the target (both glyphs, Miasma) or the rounds of the
  // caster lasts a turn longer. And a spell put in the turn gone back to on one who had
  // started the next round asks for nothing at the start of their turn (Winter's Grasp,
  // Horror, Sleep, Paralyze, Mass Paralysis, Waking Nightmare, Curse of Mortality,
  // Rejuvenate, Mass Rejuvenation), see SpellTurnService. The idea: take the lesser of
  // startedRound and round here, and a putAt lower by 1 in [_putEffects] when the
  // startedRound of the target is past the round.
  //
  // The round as [tokenId] counts it: a new one comes with their turn. For one who
  // has no turns any more it comes with the round itself, or their effects would
  // never end.
  int _roundOf(String tokenId) {
    final fight = encounter;
    if (fight == null) return 0;

    final started = _hasTurns(tokenId)
        ? fight.combatantOf(tokenId)!.startedRound
        : 0;
    return started > 0 ? started : max(1, fight.round);
  }

  bool _hasTurns(String tokenId) =>
      _canAct(tokenId) && encounter?.combatantOf(tokenId) != null;

  // The turns a spirit still has, the one that goes on included: its spell lasts for so
  // many of its own. After the last of them it stays until its next one would start.
  // Null for any other spell, and for a spirit that has no turns: without initiative or
  // defeated. The rounds of the caster count for that one, or it would never leave.
  int? _ownTurnsLeftOf(LastingSpell spell) {
    if (spell is! SpellEffect ||
        spell.part != SpellEffectPart.spirit ||
        !_hasTurns(spell.targetId)) {
      return null;
    }

    final fight = encounter!;
    final one = fight.combatantOf(spell.targetId)!;
    // The one that goes on, or has started but was stepped back from.
    final isOpen =
        one.startedRound > fight.round ||
        one.startedRound == fight.round &&
            one.turns > 0 &&
            !fight.endedIds.contains(one.tokenId);
    return (spell.rounds ?? 0) - one.turns + (isOpen ? 1 : 0);
  }

  BattleMap _withoutEnded() {
    if (effects.isEmpty && zones.isEmpty && deaths.isEmpty ||
        encounter?.hasBegun != true) {
      return this;
    }

    final leftEffects = [
      for (final effect in effects)
        if (_endRoundOf(effect) case final endRound
            when !_hasEnded(effect, endRound))
          endRound == effect.endRound
              ? effect
              : effect.copyWith(endRound: () => endRound),
    ];
    final leftZones = [
      for (final zone in zones)
        if (_endRoundOf(zone) case final endRound
            when !_hasEnded(zone, endRound))
          endRound == zone.endRound
              ? zone
              : zone.copyWith(endRound: () => endRound),
    ];
    // The rounds of a spell that has still to go on to somebody run too.
    final leftDeaths = _deathsWith((reaction) {
      final effect = reaction.effect;
      return _deathRuleOf(effect)?.result != SpellDeathResult.move ||
          !_hasEnded(effect, _endRoundOf(effect));
    });
    return const ListEquality<SpellEffect>().equals(leftEffects, effects) &&
            const ListEquality<SpellZone>().equals(leftZones, zones) &&
            const ListEquality<SpellDeath>().equals(leftDeaths, deaths)
        ? this
        : _copy(effects: leftEffects, zones: leftZones, deaths: leftDeaths);
  }

  // The last round of [spell], once a fight counts them.
  int? _endRoundOf(LastingSpell spell) {
    // When a spirit leaves should it be defeated now. One round at least, as a reroll
    // may still let it live.
    if (_ownTurnsLeftOf(spell) case final left?) {
      return _roundOf(spell.casterId) + max(1, left);
    }

    final rounds = spell.rounds;
    final countsRounds =
        spell.countsRounds ||
        spell is SpellEffect && spell.part == SpellEffectPart.spirit;
    return rounds == null || !countsRounds || spell.endRound != null
        ? spell.endRound
        : _roundOf(spell.casterId) + rounds;
  }

  bool _hasEnded(LastingSpell spell, int? endRound) {
    if (spell is SpellEffect &&
        spell.span == SpellEffectSpan.targetTurn &&
        (spell.part != SpellEffectPart.spirit || _hasTurns(spell.targetId))) {
      return turnsOf(spell.targetId) > spell.putAt + (spell.rounds ?? 0);
    }
    if (endRound == null) return false;

    final left = endRound - _roundOf(spell.casterId);
    return left < 0 ||
        left == 0 && !(spell.hasUpkeep && _hasTurns(spell.casterId));
  }

  // What is left of [effect] when the fight is over, or null.
  // A new fight counts on the rounds that a spell of minutes has not used up.
  SpellEffect? _afterFight(SpellEffect effect) => switch (effect.span) {
    SpellEffectSpan.rounds ||
    SpellEffectSpan.encounter ||
    SpellEffectSpan.targetTurn => null,
    SpellEffectSpan.minutes => effect.copyWith(
      rounds: max(1, roundsLeftOf(effect) ?? effect.rounds ?? 1),
      endRound: () => null,
      putAt: 0,
      triedAt: 0,
      rolledAt: 0,
      rerollAt: 0,
    ),
    SpellEffectSpan.untilRemoved => effect.copyWith(
      putAt: 0,
      triedAt: 0,
      rolledAt: 0,
      rerollAt: 0,
    ),
  };

  // A hero ends and extends only their own spells, whoever is under them.
  bool _controlsCaster(LastingSpell spell, BattleMapActor by) =>
      _controls(spell.casterId, by);

  bool _controls(String casterId, BattleMapActor by) {
    final caster = tokenById(casterId);

    return by.isGameMaster || caster != null && by.controls(caster);
  }

  BattleMap? _withEffects(
    Iterable<SpellEffect> effects, {
    Iterable<SpellZone>? zones,
    Iterable<SpellZoneEvent>? zoneEvents,
    Iterable<SpellDeath>? deaths,
  }) {
    final next = _copy(
      effects: effects,
      zones: zones,
      zoneEvents: zoneEvents,
      deaths: deaths,
    )._settled();
    return next == this ? null : next;
  }

  // A target on whom the spell works already keeps the old effect as it is, whoever
  // has cast it and however strong the new one is. One that only waits for its
  // upkeep does nothing, and gives way to the new one.
  BattleMap? _putEffects(PutSpellEffects action, BattleMapActor by) {
    var all = effects;
    for (final effect in action.effects) {
      if (_isPresent(effect.casterId) &&
          _isPresent(effect.targetId) &&
          _controlsCaster(effect, by) &&
          !all.any(
            (old) => effect.isSameOnTarget(old) && roundsLeftOf(old) != 0,
          )) {
        all = [
          for (final old in all)
            if (!effect.isSameOnTarget(old)) old,
          effect.copyWith(
            endRound: () => null,
            putAt: turnsOf(effect.targetId),
            triedAt: 0,
            rolledAt: 0,
            rerollAt: 0,
            failures: 0,
          ),
        ];
      }
    }
    return _withEffects(all);
  }

  BattleMap? _setEffectRounds(SetSpellEffectRounds action, BattleMapActor by) =>
      _withEffects(
        [
          for (final effect in effects)
            if (effect.castId == action.castId &&
                effect.countsRounds &&
                _controlsCaster(effect, by))
              effect.copyWith(
                rounds: action.rounds,
                endRound: () => null,
                hasUpkeep: action.hasUpkeep,
              )
            else
              effect,
        ],
        zones: [
          for (final zone in zones)
            if (zone.castId == action.castId &&
                zone.countsRounds &&
                !zone.isBurning &&
                _controlsCaster(zone, by))
              zone.copyWith(
                rounds: action.rounds,
                endRound: () => null,
                hasUpkeep: action.hasUpkeep,
              )
            else
              zone,
        ],
      );

  BattleMap? _removeEffects(RemoveSpellEffects action, BattleMapActor by) =>
      _withEffects(
        [
          for (final effect in effects)
            if (effect.castId != action.castId ||
                (action.targetId ?? effect.targetId) != effect.targetId ||
                !_controlsCaster(effect, by))
              effect,
        ],
        zones: [
          for (final zone in zones)
            if (zone.castId != action.castId ||
                action.targetId != null ||
                !_controlsCaster(zone, by))
              zone,
        ],
        deaths: _deathsWith(
          (reaction) =>
              action.isOverByItself ||
              reaction.effect.castId != action.castId ||
              (action.targetId ?? reaction.effect.targetId) !=
                  reaction.effect.targetId ||
              !_controlsCaster(reaction.effect, by),
        ),
      );

  BattleMap? _dispel(DispelSpells action, BattleMapActor by) {
    if (!_controls(action.casterId, by)) return null;

    final gone = {...action.spells};
    return _withEffects(
      [
        for (final effect in effects)
          if (!gone.contains((
            castId: effect.castId,
            targetId: effect.targetId,
          )))
            effect,
      ],
      zones: [
        for (final zone in zones)
          if (!gone.contains((castId: zone.castId, targetId: null))) zone,
      ],
      deaths: _deathsWith(
        (reaction) => !gone.contains((
          castId: reaction.effect.castId,
          targetId: reaction.effect.targetId,
        )),
      ),
    );
  }

  // The turns the token has started in the fight that goes on, 0 without one.
  int turnsOf(String tokenId) => encounter?.hasBegun ?? false
      ? encounter!.combatantOf(tokenId)?.turns ?? 0
      : 0;

  // Whether the turn [turn] of the token goes on, by Combatant.turns.
  bool isTurnOf(String tokenId, int turn) =>
      turn > 0 && encounter?.currentId == tokenId && turnsOf(tokenId) == turn;

  BattleMap? _resistEffect(ResistSpellEffect action, BattleMapActor by) {
    final target = tokenById(action.targetId);
    final turn = action.turn;
    if (target == null || !by.controls(target)) return null;
    if (turn != null && !isTurnOf(target.id, turn)) return null;

    return _withEffects([
      for (final effect in effects)
        if (effect.castId != action.castId || effect.targetId != target.id)
          effect
        // The test that decides whether it works at all.
        else if (turn == null && effect.test != SpellEffectTest.none) ...[
          if (!action.hasPassed)
            effect.copyWith(
              test: action.canReroll
                  ? SpellEffectTest.rerollable
                  : SpellEffectTest.none,
              putAt: turnsOf(target.id),
            ),
        ] else if (action.hasPassed) ...[
          if (spellEffectRules[effect.ruleId]?.turn?.goesOnWhenPassed ?? false)
            effect.copyWith(triedAt: turn, rerollAt: 0, failures: 0)
          else if (action.staysResisted)
            effect.copyWith(
              isResisted: true,
              triedAt: turn,
              rerollAt: 0,
              failures: 0,
            ),
        ] else if (turn == null)
          effect
        else if (action.canReroll)
          effect.copyWith(rerollAt: turn)
        else
          // One failure a turn, whatever the number of the tries.
          effect.copyWith(
            triedAt: turn,
            rerollAt: 0,
            failures: effect.failures + (effect.triedAt == turn ? 0 : 1),
          ),
    ]);
  }

  BattleMap? _useEffectRoll(UseSpellEffectRoll action, BattleMapActor by) =>
      isTurnOf(action.targetId, action.turn)
      ? _withEffects([
          for (final effect in effects)
            if (effect.castId == action.castId &&
                effect.targetId == action.targetId &&
                _controlsCaster(effect, by))
              effect.copyWith(rolledAt: action.turn)
            else
              effect,
        ])
      : null;

  // -- Losses of Health and deaths --------------------------------------------

  // Whether [effect] does what it does now.
  bool isWorking(SpellEffect effect) =>
      effect.test == SpellEffectTest.none &&
      !effect.isResisted &&
      roundsLeftOf(effect) != 0;

  // The effects of the token with those that wait for its Health to fall below their
  // threshold set off by [health], or no longer when it is above that again.
  List<SpellEffect> _wardsAt(
    String tokenId,
    int health, {
    required bool isHurt,
  }) => [
    for (final effect in effects)
      if (spellEffectRules[effect.ruleId]?.ward case final ward?
          when effect.targetId == tokenId)
        health >= ward.below
            ? effect.copyWith(isFired: false)
            : isHurt && isWorking(effect)
            ? effect.copyWith(isFired: true)
            : effect
      else
        effect,
  ];

  BattleMap? _fireWard(FireSpellWard action, BattleMapActor by) {
    final target = tokenById(action.targetId);
    if (target == null || !by.controls(target)) return null;

    return _withEffects([
      for (final effect in effects)
        effect.castId == action.castId &&
                effect.targetId == target.id &&
                spellEffectRules[effect.ruleId]?.ward != null &&
                (!action.isFired || isWorking(effect))
            ? effect.copyWith(isFired: action.isFired)
            : effect,
    ]);
  }

  BattleMap? _useWard(UseSpellWard action, BattleMapActor by) => _withEffects([
    for (final effect in effects)
      if (effect.castId != action.castId ||
          effect.targetId != action.targetId ||
          !effect.isFired ||
          !_controlsCaster(effect, by))
        effect,
  ]);

  static SpellDeathRule? _deathRuleOf(SpellEffect effect) =>
      spellEffectRules[effect.ruleId]?.death;

  SpellDeath? deathById(String id) =>
      deaths.firstWhereOrNull((death) => death.id == id);

  // The deaths with only those of their reactions [isLeft] tells of. There is nothing to
  // ask about one that is left with none.
  List<SpellDeath> _deathsWith(bool Function(DeathReaction) isLeft) => [
    for (final death in deaths)
      if (death.reactions.every(isLeft))
        death
      else if (!death.isAwaited || death.reactions.any(isLeft))
        death.copyWith(reactions: death.reactions.where(isLeft)),
  ];

  // The spells that answer to the death of [dead], the same order on every device. With
  // [spellId] it was the damage of that spell. [isDying] is for a hero who has only
  // fallen to 0 Health.
  List<SpellEffect> _answersTo(
    BattleMapToken dead, {
    String? spellId,
    bool isDying = false,
  }) {
    final answers = <SpellEffect>[];
    for (final effect in effects) {
      final rule = _deathRuleOf(effect);
      final target = tokenById(effect.targetId);
      if (rule == null || target == null || !isWorking(effect)) continue;
      if (isDying && !rule.isOfOwnDamage) continue;
      if (rule.isOfOwnDamage && effect.spellId != spellId) continue;

      final isAnswer = switch (rule.result) {
        SpellDeathResult.blast => target.id == dead.id,
        SpellDeathResult.move =>
          target.id == dead.id && nextTargetsOf(dead.id, effect).isNotEmpty,
        SpellDeathResult.spirit =>
          target.id == dead.id &&
              dead.kind == BattleMapTokenKind.npc &&
              !dead.isSpirit,
        SpellDeathResult.health || SpellDeathResult.mana =>
          target.id != dead.id &&
              !dead.isSpirit &&
              !target.isDefeated &&
              metersBetween(target.cell, dead.cell) <= rule.meters,
      };
      if (isAnswer) answers.add(effect);
    }
    answers.sort((a, b) => a.id.compareTo(b.id));

    // Only one spirit rises from a body: the one that stays longer.
    int spiritRoundsOf(SpellEffect effect) =>
        _deathRuleOf(effect)!.result == SpellDeathResult.spirit
        ? spiritRounds(effect)
        : 0;
    final best = answers.fold<SpellEffect?>(
      null,
      (best, effect) =>
          spiritRoundsOf(effect) > (best == null ? 0 : spiritRoundsOf(best))
          ? effect
          : best,
    );
    return [
      for (final effect in answers)
        if (spiritRoundsOf(effect) == 0 || effect == best) effect,
    ];
  }

  // How many turns the spirit [effect] raises has.
  static int spiritRounds(SpellEffect effect) =>
      max(1, effect.willpower) *
      (_deathRuleOf(effect)?.roundsPerWillpower ?? 0);

  // The enemies of the caster [effect] may go on to from the dead [tokenId].
  List<BattleMapToken> nextTargetsOf(String tokenId, SpellEffect effect) {
    final dead = tokenById(tokenId);
    final caster = tokenById(effect.casterId);
    final meters = _deathRuleOf(effect)?.meters ?? 0;

    return [
      if (dead != null && caster != null)
        for (final token in tokens)
          if (token.id != dead.id &&
              !token.isDefeated &&
              token.side != caster.side &&
              metersBetween(token.cell, dead.cell) <= meters &&
              !effects.any(
                (old) =>
                    old.spellId == effect.spellId && old.targetId == token.id,
              ))
            token,
    ];
  }

  // Those the blast of [effect] on the dead [tokenId] hits.
  List<BattleMapToken> blastTargetsOf(String tokenId, SpellEffect effect) {
    final dead = tokenById(tokenId);
    final meters = _deathRuleOf(effect)?.meters ?? 0;

    return [
      if (dead != null)
        for (final token in tokens)
          if (token.id != dead.id &&
              !token.isDefeated &&
              metersBetween(token.cell, dead.cell) <= meters)
            token,
    ]..sort((a, b) => a.id.compareTo(b.id));
  }

  // Whether some spell would answer to the death of the hero [tokenId], which nobody has
  // told of yet.
  bool canMarkDead(String tokenId) {
    final token = tokenById(tokenId);
    return token != null &&
        token.kind == BattleMapTokenKind.hero &&
        deathById(token.id) == null &&
        _answersTo(token).isNotEmpty;
  }

  BattleMap? _markDead(MarkHeroDead action, BattleMapActor by) =>
      by.isGameMaster && canMarkDead(action.tokenId)
      ? _withDeathOf(tokenById(action.tokenId)!)
      : null;

  BattleMap? _tellRisen(TellHeroRisen action, BattleMapActor by) {
    final token = tokenById(action.tokenId);
    final death = deathById(action.tokenId);
    if (token == null ||
        token.kind != BattleMapTokenKind.hero ||
        !by.controls(token) ||
        death == null ||
        death.hasRisen) {
      return null;
    }

    return _copy(
      deaths: [
        for (final other in deaths)
          other.id == death.id ? death.copyWith(hasRisen: true) : other,
      ],
    );
  }

  // The same map when nothing answers to it, or it is known already.
  BattleMap _withDeathOf(
    BattleMapToken dead, {
    String? spellId,
    bool isDying = false,
  }) {
    if (deathById(SpellDeath.idOf(dead.id, isDying: isDying)) != null) {
      return this;
    }
    final answers = _answersTo(dead, spellId: spellId, isDying: isDying);
    return answers.isEmpty
        ? this
        : _copy(
            deaths: [
              ...deaths,
              SpellDeath(
                tokenId: dead.id,
                isDying: isDying,
                turn: _turnNumber,
                reactions: answers.map(DeathReaction.new),
              ),
            ],
          );
  }

  BattleMap? _tellDying(TellHeroDying action, BattleMapActor by) {
    final token = tokenById(action.tokenId);
    if (token == null ||
        token.kind != BattleMapTokenKind.hero ||
        !by.controls(token)) {
      return null;
    }

    if (action.spellId case final spellId?) {
      final next = _withDeathOf(token, spellId: spellId, isDying: true);
      return identical(next, this) ? null : next;
    }
    final id = SpellDeath.idOf(token.id, isDying: true);
    return deathById(id)?.isAwaited ?? false
        ? _copy(deaths: deaths.where((death) => death.id != id))
        : null;
  }

  // The deaths this action has brought, and without those that are over.
  BattleMap _withDeathsSince(BattleMap before, {String? spellId}) {
    var map = this;
    final isNewTurn = _turnNumber != before._turnNumber;

    if (deaths.isNotEmpty) {
      map = map._copy(
        deaths: deaths.where((death) {
          final token = tokenById(death.tokenId);
          final isAlive = token != null && !token.isDefeated;

          return switch (death.stage) {
            SpellDeathStage.awaited =>
              !isAlive || token.kind == BattleMapTokenKind.hero,
            _ when !death.isOver => true,
            _ when token?.kind == BattleMapTokenKind.hero && !death.isDying =>
              !death.hasRisen,
            _ => _turnNumber == 0 ? !isAlive : !isNewTurn,
          };
        }),
      );
    }
    // A test nobody has made in its turn gives nothing.
    if (isNewTurn &&
        effects.any((effect) => effect.test != SpellEffectTest.none)) {
      map = map._copy(
        effects: map.effects.where(
          (effect) => effect.test == SpellEffectTest.none,
        ),
      );
    }

    for (final token in tokens) {
      final was = before.tokenById(token.id);
      if (token.isDefeated && was != null && !was.isDefeated) {
        map = map._withDeathOf(token, spellId: spellId);
      }
    }
    return map;
  }

  BattleMap? _settleDeath(SettleSpellDeath action, BattleMapActor by) {
    final death = deathById(action.deathId);
    if (!by.isGameMaster || death == null || !death.isAwaited) return null;

    List<SpellDeath> deathsWith(SpellDeath changed) => [
      for (final other in deaths) other.id == changed.id ? changed : other,
    ];
    if (!action.isConfirmed) {
      return _copy(
        deaths: deathsWith(
          death.copyWith(stage: SpellDeathStage.declined, reactions: const []),
        ),
      );
    }

    final reactions = <DeathReaction>[];
    SpellEffect? raising;
    for (final reaction in death.reactions) {
      final effect = reaction.effect;
      switch (_deathRuleOf(effect)?.result) {
        case SpellDeathResult.blast:
          final targets = blastTargetsOf(death.tokenId, effect);
          if (targets.isNotEmpty) {
            reactions.add(
              DeathReaction(
                effect,
                targetIds: targets.map((target) => target.id),
              ),
            );
          }
        case SpellDeathResult.move:
          if (nextTargetsOf(death.tokenId, effect).isNotEmpty) {
            reactions.add(reaction);
          }
        case SpellDeathResult.spirit:
          raising = effect;
        case SpellDeathResult.health || SpellDeathResult.mana:
          reactions.add(reaction);
        case null:
      }
    }

    // What was on the dead one has done its work.
    final used = {
      for (final reaction in death.reactions)
        if (reaction.effect.targetId == death.tokenId) reaction.effect.id,
    };
    final next = _copy(
      deaths: deathsWith(
        death.copyWith(stage: SpellDeathStage.confirmed, reactions: reactions),
      ),
      effects: effects.where((effect) => !used.contains(effect.id)),
    );
    final spirit = action.spirit;
    return (raising == null || spirit == null
            ? next
            : next._withSpirit(death.tokenId, raising, spirit))
        ._settled();
  }

  // The spirit of the dead one stands on the free hexagon closest to them.
  BattleMap _withSpirit(
    String deadId,
    SpellEffect effect,
    ({String tokenId, String name}) spirit,
  ) {
    final dead = tokenById(deadId)!;
    final maxHealth = dead.maxHealth;
    final caster = tokenById(effect.casterId);
    if (tokenById(spirit.tokenId) != null ||
        maxHealth == null ||
        caster == null) {
      return this;
    }

    final free = [
      for (var row = 0; row < rows; row++)
        for (var column = 0; column < columns; column++)
          if (HexCell(column, row) case final cell
              when tokenAt(cell) == null &&
                  zonesClosing(cell, spirit.tokenId).isEmpty)
            cell,
    ];
    if (free.isEmpty) return this;

    // The first of those equally near, as they go from row to row.
    final cell = free.reduce(
      (best, cell) =>
          cell.distanceTo(dead.cell) < best.distanceTo(dead.cell) ? cell : best,
    );
    return _copy(
      tokens: [
        ...tokens,
        BattleMapToken(
          id: spirit.tokenId,
          kind: BattleMapTokenKind.npc,
          sourceId: dead.sourceId,
          name: spirit.name,
          number: _nextNpcNumber(spirit.name),
          cell: cell,
          health: maxHealth,
          maxHealth: maxHealth,
          hasMana: dead.hasMana,
          isSpirit: true,
        ).onSide(caster.side),
      ],
      effects: [
        ...effects,
        effect.copyWith(
          castId: '${effect.castId} ${SpellEffectPart.spirit.name}',
          targetId: spirit.tokenId,
          part: SpellEffectPart.spirit,
          span: SpellEffectSpan.targetTurn,
          rounds: spiritRounds(effect),
          endRound: () => null,
          putAt: 0,
          triedAt: 0,
          rolledAt: 0,
          rerollAt: 0,
          failures: 0,
        ),
      ],
    );
  }

  BattleMap? _useReaction(UseDeathReaction action, BattleMapActor by) {
    final death = deathById(action.deathId);
    final reaction = death?.reactionOf(action.castId);
    final dead = death == null ? null : tokenById(death.tokenId);
    if (death == null ||
        reaction == null ||
        dead == null ||
        death.stage != SpellDeathStage.confirmed) {
      return null;
    }

    final effect = reaction.effect;
    final rule = _deathRuleOf(effect)!;
    if (!_controlsCaster(effect, by) &&
        !(rule.result.isGain && by.controls(dead))) {
      return null;
    }

    final passedOn = <SpellEffect>[];
    if (!action.isDropped) {
      if (rule.result == SpellDeathResult.move) {
        final next = nextTargetsOf(
          dead.id,
          effect,
        ).firstWhereOrNull((token) => token.id == action.nextTargetId);
        if (next == null) return null;

        passedOn.add(_passedOn(effect, next.id));
      } else if (rule.spreads) {
        for (final id in reaction.targetIds) {
          final target = tokenById(id);
          if (target == null || target.isDefeated) continue;

          final spread = _passedOn(effect, id).copyWith(
            part: SpellEffectPart.spread,
            spellpower: effect.spellpower + rule.spreadSpellpower,
            test: SpellEffectTest.awaited,
          );
          if (!effects.any(spread.isSameOnTarget)) passedOn.add(spread);
        }
      }
    }

    return _copy(
      effects: [...effects, ...passedOn],
      deaths: [
        for (final other in deaths)
          other.id == death.id
              ? death.copyWith(
                  reactions: death.reactions.where((one) => one != reaction),
                )
              : other,
      ],
    )._settled();
  }

  // [effect] with the rounds it has left, on somebody it has not worked on yet.
  SpellEffect _passedOn(SpellEffect effect, String targetId) => effect.copyWith(
    targetId: targetId,
    putAt: turnsOf(targetId),
    triedAt: 0,
    rolledAt: 0,
    rerollAt: 0,
    failures: 0,
  );

  // -- Zones ------------------------------------------------------------------

  // The middle of [zone] now.
  HexCell? centerOf(SpellZone zone) =>
      zone.center ?? tokenById(zone.casterId)?.cell;

  bool isInZone(SpellZone zone, HexCell cell) => switch (centerOf(zone)) {
    final center? => metersBetween(center, cell) <= zone.radius,
    null => false,
  };

  // Whether one who stands on [cell] sets [zone] off.
  bool _isSetOffAt(SpellZone zone, HexCell cell) =>
      switch ((spellZoneRules[zone.spellId]?.triggerMeters, centerOf(zone))) {
        (final meters?, final center?) => metersBetween(center, cell) <= meters,
        _ => isInZone(zone, cell),
      };

  SpellZone? zoneOf(String castId) =>
      zones.firstWhereOrNull((zone) => zone.castId == castId);

  // The cast id of the Spell Shield that works on the token. Null for none.
  String? shieldOn(String tokenId) => effects
      .firstWhereOrNull(
        (effect) =>
            effect.spellId == spellShieldId &&
            effect.targetId == tokenId &&
            roundsLeftOf(effect) != 0,
      )
      ?.castId;

  // Whether the Spell Shield of the token has paid for [zone], which then does nothing
  // to them while that shield lasts.
  bool isShieldedFrom(SpellZone zone, String tokenId) {
    if (zone.paidShields.isEmpty) return false;

    final shield = shieldOn(tokenId);
    return shield != null &&
        zone.paidShields.contains((tokenId: tokenId, castId: shield));
  }

  // The zones that keep the token [tokenId] from being put on [cell]. Only until a
  // fight begins, see SpellZoneRule.keepsAwayMeters.
  List<SpellZone> zonesClosing(HexCell cell, String tokenId) => [
    if (encounter?.hasBegun != true)
      for (final zone in zones)
        if ((spellZoneRules[zone.spellId]?.keepsAwayMeters, centerOf(zone))
            case (final meters?, final center?)
            when zone.casterId != tokenId &&
                metersBetween(center, cell) <= meters)
          zone,
  ];

  static bool _isOnSide(SpellZone zone, AreaSide side, BattleMapToken token) =>
      switch (side) {
        AreaSide.everyone => true,
        AreaSide.enemies => token.side != zone.casterSide,
        AreaSide.allies => token.side == zone.casterSide,
      };

  // Whether the token stays in [zone] as one of those it tests, see
  // SpellZoneRule.testsStay.
  bool _isTestedIn(SpellZone zone, BattleMapToken token) =>
      isInZone(zone, token.cell) &&
      _isOnSide(zone, spellZoneRules[zone.spellId]!.affects, token) &&
      !isShieldedFrom(zone, token.id);

  // One around the caster works once at a time: the old one stays, unless it only waits
  // for its upkeep. Of those a caster may keep only so many, the oldest goes.
  BattleMap? _putZone(PutSpellZone action, BattleMapActor by) {
    final zone = action.zone;
    final rule = spellZoneRules[zone.spellId];
    final center = zone.center;
    if (rule == null ||
        !_isPresent(zone.casterId) ||
        !_controlsCaster(zone, by) ||
        center != null && !contains(center) ||
        zoneOf(zone.castId) != null) {
      return null;
    }

    final own = [
      for (final old in zones)
        if (old.spellId == zone.spellId && old.casterId == zone.casterId) old,
    ];
    final gone = <SpellZone>{};
    if (center == null) {
      if (own.any((old) => roundsLeftOf(old) != 0)) return null;
      gone.addAll(own);
    } else if (rule.limit == SpellZoneLimit.magic) {
      gone.addAll(own.take(max(0, own.length + 1 - max(1, zone.magic))));
    }

    return _copy(
      zones: [
        for (final old in zones)
          if (!gone.contains(old)) old,
        // The caster may have changed sides since they cast it.
        zone.copyWith(
          casterSide: tokenById(zone.casterId)!.side,
          endRound: () => null,
          eventCount: 0,
        ),
      ],
    )._settled();
  }

  BattleMap? _changeZone(
    String castId,
    BattleMapActor by,
    SpellZone? Function(SpellZone zone) change,
  ) {
    final zone = zoneOf(castId);
    final changed = zone == null || !_controlsCaster(zone, by)
        ? null
        : change(zone);
    return changed == null
        ? null
        : _copy(
            zones: [
              for (final other in zones)
                other.castId == castId ? changed : other,
            ],
          )._settled();
  }

  // The fire takes hold of all inside at once, and burns for Magic rounds.
  BattleMap? _ignite(IgniteSpellZone action, BattleMapActor by) {
    final lit = _changeZone(
      action.castId,
      by,
      (zone) => spellZoneRules[zone.spellId]?.fire == null || zone.isBurning
          ? null
          : zone.copyWith(
              isBurning: true,
              span: SpellEffectSpan.rounds,
              rounds: max(1, zone.magic),
              endRound: () => null,
              hasUpkeep: false,
            ),
    );
    if (lit == null) return null;

    final events = _ZoneEvents(lit);
    for (final token in lit.tokens) {
      if (lit.isInZone(lit.zoneOf(action.castId)!, token.cell)) {
        events.add(action.castId, token, SpellZoneTrigger.ignited);
      }
    }
    return events.map;
  }

  // What the zone has still to do to the token comes to nothing too. A shield never
  // keeps off the zones of its own mage.
  BattleMap? _shieldFromZone(ShieldFromSpellZone action, BattleMapActor by) {
    final zone = zoneOf(action.castId);
    final target = tokenById(action.targetId);
    final shield = shieldOn(action.targetId);
    if (zone == null ||
        target == null ||
        shield == null ||
        zone.casterId == target.id ||
        !by.controls(target)) {
      return null;
    }

    final paid = (tokenId: target.id, castId: shield);
    final shielded = _copy(
      zones: [
        for (final other in zones)
          if (other.castId != zone.castId || zone.paidShields.contains(paid))
            other
          else
            zone.copyWith(paidShields: [...zone.paidShields, paid]),
      ],
    );
    final left = [
      for (final event in zoneEvents)
        if (!event.isOfZone(zone, target.id)) event,
    ];
    final next = shielded._copy(
      zones: shielded._zonesWith(left),
      zoneEvents: left,
    );
    return next == this ? null : next;
  }

  SpellZoneEvent? _eventOf(String id) =>
      zoneEvents.firstWhereOrNull((event) => event.id == id);

  // What the event waits for from the caster, once the test of the target is over.
  static bool _awaitsRoll(SpellZoneEvent event, SpellZoneEventRule rule) =>
      !event.isRolled &&
      (event.test == SpellZoneTest.passed ? rule.passedDamage : rule.damage) !=
          null;

  // The event with a change, or none once nobody has to roll for it any more.
  List<SpellZoneEvent> _eventsWith(SpellZoneEvent changed) {
    final zone = zoneOf(changed.castId);
    final rule = zone == null
        ? null
        : spellZoneRules[zone.spellId]?.eventOf(zone, changed.trigger);
    final isOver =
        rule == null ||
        changed.test != SpellZoneTest.awaited &&
            changed.test != SpellZoneTest.rerollable &&
            !_awaitsRoll(changed, rule);

    return [
      for (final event in zoneEvents)
        if (event.id != changed.id) event else if (!isOver) changed,
    ];
  }

  BattleMap? _settleZoneTest(SettleSpellZoneTest action, BattleMapActor by) {
    final event = _eventOf(action.eventId);
    final target = event == null ? null : tokenById(event.targetId);
    final zone = event == null ? null : zoneOf(event.castId);
    if (event == null || target == null || zone == null) return null;
    if (!by.controls(target) ||
        event.test == SpellZoneTest.none ||
        event.test.isOver) {
      return null;
    }

    final test = action.hasPassed
        ? SpellZoneTest.passed
        : action.canReroll
        ? SpellZoneTest.rerollable
        : SpellZoneTest.failed;
    if (test == event.test) return null;

    final events = _eventsWith(event.copyWith(test: test));
    final rule = spellZoneRules[zone.spellId];
    final isLeft =
        test == SpellZoneTest.failed &&
        (rule?.eventOf(zone, event.trigger)?.leavesEffect ?? false);
    return _withEffects(
      isLeft
          ? _effectsWith(_leftBy(zone, target.id, rounds: action.rounds))
          : effects,
      zones: [
        for (final one in _zonesWith(events))
          one.castId == zone.castId && test.isOver && (rule?.testsStay ?? false)
              ? one.withTested(target.id, hasPassed: action.hasPassed)
              : one,
      ],
      zoneEvents: events,
    );
  }

  // A zone that works once is over when nobody has to roll for it any more.
  List<SpellZone> _zonesWith(List<SpellZoneEvent> events) => [
    for (final zone in zones)
      if (!zone.isUsed || events.any((event) => event.castId == zone.castId))
        zone,
  ];

  // What [zone] leaves on the token, see SpellEffectRule.isLeftByZone.
  SpellEffect _leftBy(SpellZone zone, String targetId, {int? rounds}) {
    final rule = spellEffectRules[zone.spellId];
    final dieSides = rule?.roundsDie;
    final turns = turnsOf(targetId);

    return SpellEffect(
      castId: zone.leftCastId,
      spellId: zone.spellId,
      step: zone.step,
      casterId: zone.casterId,
      targetId: targetId,
      magic: zone.magic,
      spellpower: zone.spellpower,
      span: dieSides != null || (rule?.lastsUntilNextTurn ?? false)
          ? SpellEffectSpan.targetTurn
          : SpellEffectSpan.untilRemoved,
      rounds: dieSides == null ? null : (rounds ?? 1).clamp(1, dieSides),
      // The turn that goes on is the first of those it lasts.
      putAt: dieSides != null && isTurnOf(targetId, turns) ? turns - 1 : turns,
    );
  }

  // The old one stays, as in [_putEffects].
  List<SpellEffect> _effectsWith(SpellEffect effect) => [
    ...effects,
    if (!effects.any(effect.isSameOnTarget)) effect,
  ];

  BattleMap? _useZoneRoll(UseSpellZoneRoll action, BattleMapActor by) {
    var map = this;
    for (final id in action.eventIds) {
      final event = map._eventOf(id);
      final zone = event == null ? null : map.zoneOf(event.castId);
      final rule = zone == null || !_controlsCaster(zone, by)
          ? null
          : spellZoneRules[zone.spellId]?.eventOf(zone, event!.trigger);
      if (event == null ||
          rule == null ||
          !_awaitsRoll(event, rule) ||
          !rule.isRollFree && !event.test.isOver) {
        continue;
      }
      final events = map._eventsWith(event.copyWith(isRolled: true));
      map = map._copy(zones: map._zonesWith(events), zoneEvents: events);
    }
    return identical(map, this) ? null : map;
  }

  BattleMap? _dismissEvent(DismissSpellZoneEvent action, BattleMapActor by) {
    final event = _eventOf(action.eventId);
    if (event == null || !by.isGameMaster) return null;

    return _copy(
      zoneEvents: zoneEvents.where((other) => other.id != event.id),
      zones: zones.where((zone) => zone.castId != event.castId || !zone.isUsed),
    );
  }

  // -- Moves by spells --------------------------------------------------------

  // The farthest from the middle go first when they are pushed, and the nearest when
  // they are pulled, so that they do not stand in the way of each other.
  BattleMap? _moveBySpell(MoveTokensBySpell action, BattleMapActor by) {
    if (!_controls(action.casterId, by) || !contains(action.center)) {
      return null;
    }

    final center = action.center;
    final isPull = action.move == SpellMove.toMiddle;
    int rankOf(BattleMapToken token) =>
        center.distanceTo(token.cell) * (isPull ? 1 : -1);
    final moving =
        [
          for (final id in {...action.targetIds}) ?tokenById(id),
        ]..sort(
          (a, b) => _firstOf([
            rankOf(a).compareTo(rankOf(b)),
            a.cell.row.compareTo(b.cell.row),
            a.cell.column.compareTo(b.cell.column),
          ]),
        );

    final cells = {for (final token in tokens) token.id: token.cell};
    final bumped = <String>[];
    for (final token in moving) {
      final from = token.cell;
      cells.remove(token.id);
      final taken = cells.values.toSet();
      final steps = switch (action.move) {
        SpellMove.away => action.meters ~/ metersPerCell,
        SpellMove.toEdge =>
          action.meters ~/ metersPerCell - center.distanceTo(from),
        SpellMove.toMiddle => center.distanceTo(from),
      };
      bool isClosed(HexCell cell) => zonesClosing(cell, token.id).isNotEmpty;
      final (:way, :isBlocked) = isPull || from != center
          ? _wayOf(from, center, steps, taken, isClosed, isPull: isPull)
          : _wayOutOf(center, steps, taken, isClosed);

      cells[token.id] = way.lastOrNull ?? from;
      if (!isPull && isBlocked) bumped.add(token.id);
    }

    final next = _withTokens([
      for (final token in tokens)
        cells[token.id] == token.cell ? token : token.movedTo(cells[token.id]!),
    ]);
    final known = {for (final event in zoneEvents) event.id};
    final bumps = [
      for (final id in bumped)
        SpellZoneEvent(
          castId: action.castId,
          spellId: action.spellId,
          targetId: id,
          trigger: SpellZoneTrigger.bumped,
          turn: _turnNumber,
          serial: 0,
        ),
    ].where((bump) => !known.contains(bump.id));
    final moved = next._copy(zoneEvents: [...next.zoneEvents, ...bumps]);
    return moved == this ? null : moved;
  }

  static int _firstOf(List<int> ranks) =>
      ranks.firstWhere((rank) => rank != 0, orElse: () => 0);

  // The hexagons a token goes through on the straight line through [from] and
  // [center], up to [steps] of them, until something is in the way. It also stops
  // before a closed hexagon, with nothing hit there: one who stood on such may go
  // through them, but only all the way out.
  static ({List<HexCell> way, bool isBlocked}) _wayOf(
    HexCell from,
    HexCell center,
    int steps,
    Set<HexCell> taken,
    bool Function(HexCell cell) isClosed, {
    required bool isPull,
    HexCell? through,
  }) {
    final lineEnd = through ?? from;
    bool isOpen(HexCell cell) => contains(cell) && !taken.contains(cell);

    final way = <HexCell>[];
    var cell = from;
    var isLeaving = isClosed(from);
    var isBlocked = false;
    bool isFree(HexCell cell) => isOpen(cell) && (isLeaving || !isClosed(cell));

    while (way.length < steps) {
      final distance = center.distanceTo(cell) + (isPull ? -1 : 1);
      // Of two right beside the line the free one, or else the first.
      final next = cell.neighbours
          .where((next) => center.distanceTo(next) == distance)
          .reduce((best, next) {
            final off = HexCell.offLine(next, center, lineEnd);
            final bestOff = HexCell.offLine(best, center, lineEnd);
            return off < bestOff ||
                    off == bestOff && !isFree(best) && isFree(next)
                ? next
                : best;
          });
      if (!isFree(next)) {
        isBlocked = !isOpen(next);
        break;
      }

      way.add(next);
      cell = next;
      isLeaving = isLeaving && isClosed(next);
    }
    return (way: isLeaving ? const [] : way, isBlocked: isBlocked);
  }

  // One in the very middle has no direction of its own: it goes where the way is the
  // longest.
  static ({List<HexCell> way, bool isBlocked}) _wayOutOf(
    HexCell center,
    int steps,
    Set<HexCell> taken,
    bool Function(HexCell cell) isClosed,
  ) => [
    for (final through in center.neighbours)
      _wayOf(
        center,
        center,
        steps,
        taken,
        isClosed,
        isPull: false,
        through: through,
      ),
  ].reduce((best, one) => one.way.length > best.way.length ? one : best);

  // -- What happens in the zones ----------------------------------------------

  // Encounter.turn, or 0 while no turn goes on.
  int get _turnNumber => encounter?.hasBegun ?? false ? encounter!.turn : 0;

  // Whether the token of [event] is still one of those its zone works on: they or the
  // caster may have changed sides. What has gone off already does not ask about it.
  bool _concerns(SpellZoneEvent event) {
    final zone = zoneOf(event.castId);
    final token = tokenById(event.targetId);
    final rule = zone == null ? null : spellZoneRules[zone.spellId];

    return event.trigger == SpellZoneTrigger.bumped ||
        zone == null ||
        token == null ||
        rule == null ||
        rule.isSingleUse ||
        _isOnSide(zone, rule.affects, token);
  }

  // What the zones do because of the change from [before] to this map: the tokens that
  // have moved or changed sides, and the turn that has started.
  BattleMap _withZonesSince(BattleMap before) {
    if (zones.isEmpty && zoneEvents.isEmpty) return this;

    // The first roll of initiative makes a fight, but only its begin takes away what
    // is left to do, as with the attacks.
    final isSameTurn = _turnNumber == before._turnNumber;
    final events = _ZoneEvents(
      isSameTurn
          ? _copy(zoneEvents: zoneEvents.where(_concerns))
          : _copy(
              zones: zones.where((zone) => !zone.isUsed),
              zoneEvents: zoneEvents.where(
                (event) => event.trigger == SpellZoneTrigger.bumped,
              ),
            ),
    );

    // The same order on every device.
    final castIds = <String>[];
    final stayIds = <String>[];
    for (final zone in events.map.zones) {
      final testsStay = spellZoneRules[zone.spellId]?.testsStay ?? false;
      (testsStay ? stayIds : castIds).add(zone.castId);
    }
    castIds.sort();
    stayIds.sort();
    for (final token in tokens) {
      final from = before.tokenById(token.id)?.cell;
      if (from == null || from == token.cell) continue;

      for (final castId in castIds) {
        final old = before.zoneOf(castId);
        final zone = events.map.zoneOf(castId);
        // Whom the caster has come to has not entered.
        if (old == null ||
            zone == null ||
            before.centerOf(old) != centerOf(zone)) {
          continue;
        }

        final wasInside = before._isSetOffAt(old, from);
        final isInside = _isSetOffAt(zone, token.cell);
        if (!wasInside && !isInside) continue;

        events.add(
          castId,
          token,
          isInside
              ? wasInside
                    ? SpellZoneTrigger.moved
                    : SpellZoneTrigger.entered
              : SpellZoneTrigger.left,
        );
      }
    }

    final current = currentToken;
    final hasTurnStarted =
        current != null && turnsOf(current.id) > before.turnsOf(current.id);
    for (final castId in stayIds) {
      events.followStays(
        castId,
        before,
        startedId: hasTurnStarted ? current.id : null,
      );
    }
    if (hasTurnStarted) {
      for (final castId in castIds) {
        final zone = events.map.zoneOf(castId);
        if (zone != null && _isSetOffAt(zone, current.cell)) {
          events.add(castId, current, SpellZoneTrigger.turnStarted);
        }
      }
    }
    return events.map;
  }

  bool _isPresent(String tokenId) => tokenById(tokenId) != null;

  bool _canAct(String tokenId) => tokenById(tokenId)?.isDefeated == false;

  // The map another device sent. Null when no map can be like that: with two
  // tokens of one id, of one hero or on one hexagon, a token off the map, or an
  // effect or a zone twice or on nobody.
  static BattleMap? ofTokens(
    List<BattleMapToken> tokens, {
    Encounter? encounter,
    List<SpellEffect> effects = const [],
    List<SpellZone> zones = const [],
    List<SpellZoneEvent> zoneEvents = const [],
    List<SpellDeath> deaths = const [],
  }) {
    final castIds = {for (final zone in zones) zone.castId};
    final ids = {for (final token in tokens) token.id};
    final heroIds = [
      for (final token in tokens)
        if (token.kind == BattleMapTokenKind.hero) token.sourceId,
    ];
    final isValid =
        heroIds.toSet().length == heroIds.length &&
        tokens.every((token) => contains(token.cell)) &&
        ids.length == tokens.length &&
        tokens.map((token) => token.cell).toSet().length == tokens.length &&
        effects.every((effect) => ids.contains(effect.targetId)) &&
        {for (final effect in effects) effect.id}.length == effects.length &&
        castIds.length == zones.length &&
        zones.every(
          (zone) => switch (zone.center) {
            final center? => contains(center),
            null => ids.contains(zone.casterId),
          },
        ) &&
        zoneEvents.every(
          (event) =>
              ids.contains(event.targetId) &&
              (event.trigger == SpellZoneTrigger.bumped ||
                  castIds.contains(event.castId)),
        ) &&
        {for (final event in zoneEvents) event.id}.length ==
            zoneEvents.length &&
        deaths.every((death) => ids.contains(death.tokenId)) &&
        {for (final death in deaths) death.id}.length == deaths.length;

    return isValid
        ? BattleMap._(tokens, encounter, effects, zones, zoneEvents, deaths)
        : null;
  }

  // The same on every device for the same tokens and effects in any order and the
  // same fight, so two devices
  // can tell that their maps have come apart. FNV-1a of 32 bits, as hashCode differs
  // from run to run. A sum of the bytes would miss two tokens that swapped
  // their hexagons.
  int get checksum {
    final lines = [
      for (final token in tokens)
        jsonEncode([
          token.id,
          token.kind.name,
          token.sourceId,
          token.name,
          token.number,
          token.cell.column,
          token.cell.row,
          token.health,
          token.maxHealth,
          if (token.hasMana) true,
          if (token.isOnOtherSide) token.side.name,
          if (token.isSpirit) 'spirit',
        ]),
    ]..sort();
    if (encounter case final encounter?) {
      lines.add(jsonEncode(encounter.signature));
    }
    lines.addAll(
      [for (final effect in effects) jsonEncode(effect.signature)]..sort(),
    );
    lines.addAll(
      [for (final zone in zones) jsonEncode(zone.signature)]..sort(),
    );
    lines.addAll(
      [for (final event in zoneEvents) jsonEncode(event.signature)]..sort(),
    );
    lines.addAll(
      [for (final death in deaths) jsonEncode(death.signature)]..sort(),
    );

    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(lines.join())) {
      hash ^= byte;
      // Times the prime 2^24 + 403, in two parts: the whole product would
      // lose digits on the web.
      hash = (hash % 256 * 0x1000000 + hash * 403) % 0x100000000;
    }
    return hash;
  }

  static bool contains(HexCell cell) =>
      cell.column >= 0 &&
      cell.column < columns &&
      cell.row >= 0 &&
      cell.row < rows;

  static bool isInSpawnZone(HexCell cell, BattleMapTokenKind kind) =>
      contains(cell) && _columnsToSpawnZone(cell, kind) == 0;

  static int metersBetween(HexCell from, HexCell to) =>
      from.distanceTo(to) * metersPerCell;

  BattleMapToken? tokenById(String id) =>
      tokens.firstWhereOrNull((token) => token.id == id);

  BattleMapToken? tokenAt(HexCell cell) =>
      tokens.firstWhereOrNull((token) => token.cell == cell);

  BattleMapToken? heroToken(String characterId) => tokens.firstWhereOrNull(
    (token) =>
        token.kind == BattleMapTokenKind.hero && token.sourceId == characterId,
  );

  // The tokens of one NPC.
  List<BattleMapToken> copiesOf(String npcId) => [
    for (final token in tokens)
      if (token.kind == BattleMapTokenKind.npc && token.sourceId == npcId)
        token,
  ];

  BattleMap withoutNpc(String npcId) {
    final copies = copiesOf(npcId);

    if (copies.isEmpty) return this;

    final left = tokens.where((token) => !copies.contains(token));
    final ids = {for (final copy in copies) copy.id};
    return _copy(
      tokens: left,
      encounter: () => encounter?.without(ids) ?? encounter,
    )._settled()._withZonesSince(this);
  }

  // -- The fight ------------------------------------------------------------

  // The initiative order, without those whose token has left the map.
  List<({Combatant combatant, BattleMapToken token})> get turnOrder => [
    for (final combatant in encounter?.combatants ?? const <Combatant>[])
      if (tokenById(combatant.tokenId) case final token?)
        (combatant: combatant, token: token),
  ];

  // The tokens that have not rolled initiative.
  List<BattleMapToken> get outOfOrder => [
    for (final token in tokens)
      if (encounter?.combatantOf(token.id) == null) token,
  ];

  // Whose turn it is.
  BattleMapToken? get currentToken {
    final id = encounter?.currentId;

    return id == null ? null : tokenById(id);
  }

  // Whether the game master has yet to tell which of the token and another one
  // goes first. The order of the copies of one NPC does not matter.
  bool isTied(String tokenId) {
    final order = turnOrder;
    final own = order.firstWhereOrNull((one) => one.token.id == tokenId);

    return own != null &&
        order.any(
          (other) =>
              (other.token.kind != own.token.kind ||
                  other.token.sourceId != own.token.sourceId) &&
              other.combatant.compareRank(own.combatant) == 0 &&
              !(other.combatant.isTieSettled && own.combatant.isTieSettled),
        );
  }

  // The map after [action], or null when [by] may not do it or it changes
  // nothing, like a move to a taken hexagon.
  BattleMap? apply(BattleMapAction action, {required BattleMapActor by}) {
    final next = _apply(action, by);

    // The start of a turn has what waited at it.
    return action is RewindTurn
        ? next
        : next
              ?._withZonesSince(this)
              ._withDeathsSince(
                this,
                spellId: action is ChangeBattleMapTokenHealth
                    ? action.spellId
                    : null,
              );
  }

  BattleMap? _apply(
    BattleMapAction action,
    BattleMapActor by,
  ) => switch (action) {
    AddBattleMapToken() => _add(action, by),
    MoveBattleMapToken() => _move(action, by),
    ChangeBattleMapTokenHealth(:final tokenId, :final change) => _withHealthOf(
      tokenId,
      (token) => token.withHealthChangedBy(change),
    ),
    SetBattleMapTokenHealth(:final tokenId, :final health, :final maxHealth) =>
      by.isGameMaster
          ? _withHealthOf(
              tokenId,
              (token) => token.withHealth(health, maxHealth: maxHealth),
            )
          : null,
    RemoveBattleMapToken() => _remove(action, by),
    RemoveNpcFromBattleMap(:final npcId) =>
      by.isGameMaster && copiesOf(npcId).isNotEmpty ? withoutNpc(npcId) : null,
    SetBattleMapTokenSide() => _setSide(action, by),
    ClearBattleMap() =>
      by.isGameMaster && tokens.isNotEmpty ? const BattleMap() : null,
    PutSpellEffects() => _putEffects(action, by),
    SetSpellEffectRounds() => _setEffectRounds(action, by),
    RemoveSpellEffects() => _removeEffects(action, by),
    DispelSpells() => _dispel(action, by),
    ResistSpellEffect() => _resistEffect(action, by),
    UseSpellEffectRoll() => _useEffectRoll(action, by),
    FireSpellWard() => _fireWard(action, by),
    UseSpellWard() => _useWard(action, by),
    TellHeroDying() => _tellDying(action, by),
    MarkHeroDead() => _markDead(action, by),
    TellHeroRisen() => _tellRisen(action, by),
    SettleSpellDeath() => _settleDeath(action, by),
    UseDeathReaction() => _useReaction(action, by),
    PutSpellZone() => _putZone(action, by),
    IgniteSpellZone() => _ignite(action, by),
    ShieldFromSpellZone() => _shieldFromZone(action, by),
    SettleSpellZoneTest() => _settleZoneTest(action, by),
    UseSpellZoneRoll() => _useZoneRoll(action, by),
    DismissSpellZoneEvent() => _dismissEvent(action, by),
    MoveTokensBySpell() => _moveBySpell(action, by),
    EncounterAction() => _fight(action, by),
  };

  BattleMap? _fight(EncounterAction action, BattleMapActor by) {
    bool controls(String? tokenId) {
      final token = tokenId == null ? null : tokenById(tokenId);
      return token != null && by.controls(token);
    }

    if (action is RollInitiative) {
      if (!controls(action.tokenId)) return null;

      final fight = encounter ?? Encounter(id: action.encounterId);
      return _withFight(
        action.isReroll
            ? fight.withReroll(action.tokenId, action.roll)
            : fight.withRoll(action.tokenId, action.roll),
      );
    }

    final fight = encounter;
    if (fight == null) return null;

    final mayAct =
        by.isGameMaster ||
        switch (action) {
          EndTurn() || RewindTurn() => controls(fight.currentId),
          SeizeInitiative(:final tokenId) => controls(tokenId),
          _ => false,
        };
    if (!mayAct) return null;

    return switch (action) {
      RollInitiative() => null,
      EndEncounter() => _copy(
        encounter: () => null,
        effects: effects.map(_afterFight).nonNulls,
        zones: const [],
        zoneEvents: const [],
        deaths: const [],
      )._settled(),
      BeginEncounter() => _withFight(fight.begun(canAct: _canAct)),
      EndTurn(:final turn) => _withFight(
        fight.withTurnEnded(turn, canAct: _canAct),
      ),
      StepTurnBack(:final turn) => _withFight(
        fight.steppedBack(turn, isPresent: _isPresent),
      ),
      // TODO: Consider keeping tokens without a sheet off the map. A device that was
      // away when an NPC was deleted still has its token in [start], so the
      // rewind brings it back to everyone. It can only be removed by hand.
      RewindTurn(:final turn, :final start) =>
        turn == fight.turn
            ? start
                  ._withFight(start.encounter?.rewoundFrom(fight))
                  ?._withEventsOfNow()
            : null,
      SeizeInitiative(:final tokenId) => _withFight(fight.withSeized(tokenId)),
      SetInitiative(:final tokenId, :final total) => _withFight(
        fight.withTotal(tokenId, total),
      ),
      PlaceInOrder(:final tokenId, :final beforeId) => _withFight(
        fight.withPlace(tokenId, beforeId),
      ),
      SettleInitiativeTie(:final tokenId) => _withFight(
        fight.withTieSettled(tokenId),
      ),
    };
  }

  // The events of the turn that starts again are those of its new number.
  BattleMap _withEventsOfNow() => zoneEvents.isEmpty
      ? this
      : _copy(
          zoneEvents: [
            for (final event in zoneEvents)
              event.trigger == SpellZoneTrigger.bumped
                  ? event
                  : event.copyWith(turn: _turnNumber),
          ],
        );

  BattleMap? _withFight(Encounter? fight) =>
      fight == null ? null : withEncounter(fight);

  // [action] with the hexagon and the number its token gets on this map, for
  // the other devices to put it there too. Null when the map has no room.
  AddBattleMapToken? placed(AddBattleMapToken action) {
    final cell = _cellFor(action);

    return cell == null
        ? null
        : AddBattleMapToken(
            tokenId: action.tokenId,
            kind: action.kind,
            sourceId: action.sourceId,
            name: action.name,
            health: action.health,
            maxHealth: action.maxHealth,
            hasMana: action.hasMana,
            cell: cell,
            number: _numberFor(action),
          );
  }

  BattleMap? _add(AddBattleMapToken action, BattleMapActor by) {
    if (!by.controlsSource(action.kind, action.sourceId)) return null;
    if (tokenById(action.tokenId) != null) return null;

    final isHero = action.kind == BattleMapTokenKind.hero;
    if (isHero && heroToken(action.sourceId) != null) return null;

    final cell = _cellFor(action);
    if (cell == null) return null;

    return _withTokens([
      ...tokens,
      BattleMapToken(
        id: action.tokenId,
        kind: action.kind,
        sourceId: action.sourceId,
        name: action.name,
        number: _numberFor(action),
        cell: cell,
        health: isHero ? null : action.health,
        maxHealth: isHero ? null : action.maxHealth,
        hasMana: action.hasMana,
      ),
    ]);
  }

  BattleMap? _move(MoveBattleMapToken action, BattleMapActor by) {
    final token = tokenById(action.tokenId);
    if (token == null || !by.controls(token)) return null;
    if (!contains(action.to) ||
        tokenAt(action.to) != null ||
        zonesClosing(action.to, token.id).isNotEmpty) {
      return null;
    }

    return _withTokens([
      for (final other in tokens)
        other.id == token.id ? token.movedTo(action.to) : other,
    ]);
  }

  // The zones of the token follow it to its new side.
  BattleMap? _setSide(SetBattleMapTokenSide action, BattleMapActor by) {
    final token = tokenById(action.tokenId);
    if (!by.isGameMaster || token == null || token.side == action.side) {
      return null;
    }

    return _copy(
      tokens: [
        for (final other in tokens)
          other.id == token.id ? token.onSide(action.side) : other,
      ],
      zones: [
        for (final zone in zones)
          zone.casterId == token.id
              ? zone.copyWith(casterSide: action.side)
              : zone,
      ],
    );
  }

  BattleMap? _withHealthOf(
    String tokenId,
    BattleMapToken? Function(BattleMapToken token) change,
  ) {
    final token = tokenById(tokenId);
    final changed = token == null ? null : change(token);
    if (token == null ||
        changed == null ||
        (changed.health == token.health &&
            changed.maxHealth == token.maxHealth)) {
      return null;
    }

    final isHurt =
        changed.maxHealth == token.maxHealth &&
        (changed.health ?? 0) < (token.health ?? 0);
    return _copy(
      tokens: [
        for (final other in tokens) other.id == token.id ? changed : other,
      ],
      effects: [
        for (final effect in _wardsAt(
          tokenId,
          changed.health ?? 0,
          isHurt: isHurt,
        ))
          if (!isHurt || !effect.endsOnDamage || effect.targetId != tokenId)
            effect,
      ],
    )._settled();
  }

  BattleMap? _remove(RemoveBattleMapToken action, BattleMapActor by) {
    final token = tokenById(action.tokenId);
    if (token == null || !by.controls(token)) return null;

    return _withTokens(tokens.where((other) => other.id != token.id));
  }

  HexCell? _cellFor(AddBattleMapToken action) {
    final wanted = action.cell;

    return wanted != null &&
            contains(wanted) &&
            tokenAt(wanted) == null &&
            zonesClosing(wanted, action.tokenId).isEmpty
        ? wanted
        : _freeSpawnCell(action.kind, action.tokenId);
  }

  int _numberFor(AddBattleMapToken action) {
    final isHero = action.kind == BattleMapTokenKind.hero;
    final wanted = action.number;
    final isFree =
        wanted != null &&
        wanted > 0 &&
        !tokens.any(
          (token) =>
              token.kind == action.kind &&
              token.number == wanted &&
              (isHero || token.name == action.name),
        );

    if (isFree) return wanted;
    return isHero ? _freeHeroNumber() : _nextNpcNumber(action.name);
  }

  int _freeHeroNumber() {
    final taken = {
      for (final token in tokens)
        if (token.kind == BattleMapTokenKind.hero) token.number,
    };

    var number = 1;
    while (taken.contains(number)) {
      number++;
    }
    return number;
  }

  // Goes on from the highest number on the map, so no two NPCs share a
  // label and nobody is renumbered when one of them is gone.
  int _nextNpcNumber(String name) => tokens
      .where(
        (token) => token.kind == BattleMapTokenKind.npc && token.name == name,
      )
      .fold(1, (next, token) => max(next, token.number + 1));

  // The free hexagon closest to the middle of the spawn zone. When the zone
  // is full, the closest one next to it. Null when the whole map is taken.
  HexCell? _freeSpawnCell(BattleMapTokenKind kind, String tokenId) {
    final taken = {for (final token in tokens) token.cell};
    final middle = HexCell(switch (kind) {
      BattleMapTokenKind.hero => heroZoneFirstColumn + spawnZoneColumns ~/ 2,
      BattleMapTokenKind.npc => columns - 1 - spawnZoneColumns ~/ 2,
    }, rows ~/ 2);

    HexCell? best;
    var bestRank = (0, 0);

    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final cell = HexCell(column, row);
        if (taken.contains(cell) || zonesClosing(cell, tokenId).isNotEmpty) {
          continue;
        }

        final rank = (_columnsToSpawnZone(cell, kind), cell.distanceTo(middle));
        if (best == null ||
            rank.$1 < bestRank.$1 ||
            (rank.$1 == bestRank.$1 && rank.$2 < bestRank.$2)) {
          best = cell;
          bestRank = rank;
        }
      }
    }

    return best;
  }

  // 0 inside the zone.
  static int _columnsToSpawnZone(HexCell cell, BattleMapTokenKind kind) =>
      switch (kind) {
        BattleMapTokenKind.hero => max(
          heroZoneFirstColumn - cell.column,
          cell.column - (heroZoneFirstColumn + spawnZoneColumns - 1),
        ).clamp(0, columns),
        BattleMapTokenKind.npc => max(
          0,
          columns - spawnZoneColumns - cell.column,
        ),
      };

  static const _effectsEquality = UnorderedIterableEquality<SpellEffect>();
  static const _zonesEquality = UnorderedIterableEquality<SpellZone>();
  static const _eventsEquality = UnorderedIterableEquality<SpellZoneEvent>();
  static const _deathsEquality = UnorderedIterableEquality<SpellDeath>();

  // The order of the tokens, the effects and the zones does not matter.
  @override
  bool operator ==(Object other) =>
      other is BattleMap &&
      other.encounter == encounter &&
      other.tokens.length == tokens.length &&
      other.tokens.every((token) => tokenById(token.id) == token) &&
      _effectsEquality.equals(other.effects, effects) &&
      _zonesEquality.equals(other.zones, zones) &&
      _eventsEquality.equals(other.zoneEvents, zoneEvents) &&
      _deathsEquality.equals(other.deaths, deaths);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(tokens),
    encounter,
    Object.hashAllUnordered(effects),
    Object.hashAllUnordered(zones),
    Object.hashAllUnordered(zoneEvents),
    Object.hashAllUnordered(deaths),
  );
}

// Adds events to the zones of a map, one after another.
class _ZoneEvents {
  BattleMap map;

  // Zones of one spell may lie over each other, but it works on a token once.
  final Set<(String, String)> _worked = {};

  _ZoneEvents(this.map);

  void add(String castId, BattleMapToken token, SpellZoneTrigger trigger) {
    final zone = map.zoneOf(castId);
    final rule = zone == null ? null : spellZoneRules[zone.spellId];
    if (zone == null || rule == null || zone.isUsed) return;
    if (!BattleMap._isOnSide(zone, rule.affects, token)) return;
    if (map.isShieldedFrom(zone, token.id)) return;

    // It does nothing until its upkeep is paid. The caster may still pay for the turn
    // that has just started, and starts it inside then.
    final isWaiting = map.roundsLeftOf(zone) == 0;
    if (isWaiting &&
        !(trigger == SpellZoneTrigger.turnStarted &&
            token.id == zone.casterId)) {
      return;
    }

    if (rule.staysOnLeaving) _follow(zone, token, trigger);

    final event = rule.eventOf(zone, trigger);
    if (event == null || token.isDefeated) return;

    // Each of those that test a stay has a test of its own.
    if (!rule.testsStay && !_worked.add((token.id, zone.spellId))) return;

    // One who has come near may set it off for all who stand in it.
    final targets = [
      for (final target in rule.triggerMeters == null ? [token] : map.tokens)
        if (!target.isDefeated &&
            !map.isShieldedFrom(zone, target.id) &&
            (target.hasMana || !event.needsMana) &&
            (rule.triggerMeters == null || map.isInZone(zone, target.cell)) &&
            (target.id == token.id || _worked.add((target.id, zone.spellId))))
          target,
    ];
    if (targets.isEmpty && !rule.isSingleUse) return;

    map = map._copy(
      zones: [
        for (final other in map.zones)
          if (other.castId != castId)
            other
          else if (targets.isNotEmpty)
            other.copyWith(
              eventCount: other.eventCount + 1,
              isUsed: rule.isSingleUse,
            ),
      ],
      zoneEvents: [
        ...map.zoneEvents,
        for (final target in targets)
          SpellZoneEvent(
            castId: castId,
            spellId: zone.spellId,
            targetId: target.id,
            trigger: trigger,
            turn: map._turnNumber,
            serial: zone.eventCount + 1,
            test: event.hasTest ? SpellZoneTest.awaited : SpellZoneTest.none,
          ),
      ],
    );
  }

  // Keeps the tests of those who stay in the zone [castId], see SpellZoneRule.testsStay.
  // Those who stay no longer are free of theirs, and those who do since [before] have to
  // make one. So does [startedId], whose turn has started, when they have none.
  void followStays(String castId, BattleMap before, {String? startedId}) {
    final zone = map.zoneOf(castId)!;
    final old = before.zoneOf(castId);
    final staying = [
      for (final token in map.tokens)
        if (map._isTestedIn(zone, token)) token,
    ]..sort((a, b) => a.id.compareTo(b.id));
    final ids = {for (final token in staying) token.id};

    map = map._copy(
      zones: [
        for (final other in map.zones)
          other.castId == castId
              ? zone.copyWith(
                  failedIds: zone.failedIds.where(ids.contains),
                  passedIds: zone.passedIds.where(ids.contains),
                )
              : other,
      ],
      zoneEvents: map.zoneEvents.where(
        (event) => event.castId != castId || ids.contains(event.targetId),
      ),
    );
    for (final token in staying) {
      final was = before.tokenById(token.id);
      final hasCome =
          old == null || was == null || !before._isTestedIn(old, was);
      if (hasCome) {
        add(castId, token, SpellZoneTrigger.entered);
      } else if (token.id == startedId && !zone.hasTested(token.id)) {
        add(castId, token, SpellZoneTrigger.turnStarted);
      }
    }
  }

  // Out of the zone its spell goes on by itself, and inside the zone does the work.
  //
  // TODO: Review Spell Shield here: a mage under it who leaves an Inferno before it has
  // done anything to them burns, and the shield does not pay for it.
  void _follow(SpellZone zone, BattleMapToken token, SpellZoneTrigger trigger) {
    if (trigger == SpellZoneTrigger.left) {
      final isInAnother = map.zones.any(
        (other) =>
            other.spellId == zone.spellId && map.isInZone(other, token.cell),
      );
      if (!isInAnother && !token.isDefeated) {
        map = map._copy(effects: map._effectsWith(map._leftBy(zone, token.id)));
      }
    } else if (trigger == SpellZoneTrigger.entered) {
      map = map._copy(
        effects: map.effects.where(
          (effect) =>
              effect.spellId != zone.spellId || effect.targetId != token.id,
        ),
      );
    }
  }
}
