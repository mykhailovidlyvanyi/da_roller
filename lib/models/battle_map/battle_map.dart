//lib/models/battle_map/battle_map.dart

import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';

import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';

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

  const BattleMap() : tokens = const [], encounter = null, effects = const [];

  BattleMap._(
    Iterable<BattleMapToken> tokens,
    Encounter? encounter,
    Iterable<SpellEffect> effects,
  ) : tokens = List.unmodifiable(tokens),
      encounter = tokens.isEmpty ? null : encounter,
      effects = _effectsOn(tokens, effects);

  static List<SpellEffect> _effectsOn(
    Iterable<BattleMapToken> tokens,
    Iterable<SpellEffect> effects,
  ) {
    if (effects.isEmpty) return const [];

    final ids = {for (final token in tokens) token.id};
    return List.unmodifiable(
      effects.where((effect) => ids.contains(effect.targetId)),
    );
  }

  // This map with other tokens, and the fight that goes on with them.
  BattleMap _withTokens(Iterable<BattleMapToken> tokens) =>
      BattleMap._(tokens, encounter, effects)._settled();

  BattleMap withEncounter(Encounter? encounter) =>
      BattleMap._(tokens, encounter, effects)._settled();

  // The turn never stays with a token that has left the map, and no effect stays
  // when its rounds are over.
  BattleMap _settled() {
    final settled = encounter?.settled(isPresent: _isPresent, canAct: _canAct);
    final map = identical(settled, encounter)
        ? this
        : BattleMap._(tokens, settled, effects);

    return map._withoutEnded();
  }

  // -- Spell effects ----------------------------------------------------------

  // The spells on the token [tokenId], those that wait for their upkeep too.
  List<SpellEffect> effectsOn(String tokenId) => [
    for (final effect in effects)
      if (effect.targetId == tokenId) effect,
  ];

  // The rounds [effect] still has, the current one included: 0 when it waits for
  // its upkeep. Null for one that is not counted in rounds now.
  int? roundsLeftOf(SpellEffect effect) {
    if (effect.endRound case final endRound?) {
      return max(0, endRound - _roundOf(effect.casterId));
    }
    return effect.span == SpellEffectSpan.minutes ? null : effect.rounds;
  }

  // The round as [casterId] counts it: a new one comes with their turn. For one who
  // has no turns any more it comes with the round itself, or their effects would
  // never end.
  int _roundOf(String casterId) {
    final fight = encounter;
    if (fight == null) return 0;

    final started = _hasTurns(casterId)
        ? fight.combatantOf(casterId)!.startedRound
        : 0;
    return started > 0 ? started : max(1, fight.round);
  }

  bool _hasTurns(String casterId) =>
      _canAct(casterId) && encounter?.combatantOf(casterId) != null;

  BattleMap _withoutEnded() {
    if (effects.isEmpty || encounter?.hasBegun != true) return this;

    final left = [
      for (final effect in effects)
        if (_counted(effect) case final counted when !_hasEnded(counted))
          counted,
    ];
    return const ListEquality<SpellEffect>().equals(left, effects)
        ? this
        : BattleMap._(tokens, encounter, left);
  }

  // [effect] with its last round, once a fight counts them.
  SpellEffect _counted(SpellEffect effect) {
    final rounds = effect.rounds;
    if (rounds == null || !effect.countsRounds || effect.endRound != null) {
      return effect;
    }
    return effect.copyWith(endRound: () => _roundOf(effect.casterId) + rounds);
  }

  bool _hasEnded(SpellEffect effect) {
    final endRound = effect.endRound;
    if (endRound == null) return false;

    final left = endRound - _roundOf(effect.casterId);
    return left < 0 ||
        left == 0 && !(effect.hasUpkeep && _hasTurns(effect.casterId));
  }

  // What is left of [effect] when the fight is over, or null.
  // A new fight counts on the rounds that a spell of minutes has not used up.
  SpellEffect? _afterFight(SpellEffect effect) => switch (effect.span) {
    SpellEffectSpan.rounds || SpellEffectSpan.encounter => null,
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
  bool _controlsCaster(SpellEffect effect, BattleMapActor by) {
    final caster = tokenById(effect.casterId);

    return by.isGameMaster || caster != null && by.controls(caster);
  }

  BattleMap? _withEffects(Iterable<SpellEffect> effects) {
    final next = BattleMap._(tokens, encounter, effects)._settled();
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
      _withEffects([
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
      ]);

  BattleMap? _removeEffects(RemoveSpellEffects action, BattleMapActor by) =>
      _withEffects([
        for (final effect in effects)
          if (effect.castId != action.castId ||
              (action.targetId ?? effect.targetId) != effect.targetId ||
              !_controlsCaster(effect, by))
            effect,
      ]);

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
        else if (action.hasPassed) ...[
          if (action.staysResisted)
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

  bool _isPresent(String tokenId) => tokenById(tokenId) != null;

  bool _canAct(String tokenId) => tokenById(tokenId)?.isDefeated == false;

  // The map another device sent. Null when no map can be like that: with two
  // tokens of one id, of one hero or on one hexagon, a token off the map, or an
  // effect twice or on nobody.
  static BattleMap? ofTokens(
    List<BattleMapToken> tokens, {
    Encounter? encounter,
    List<SpellEffect> effects = const [],
  }) {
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
        {for (final effect in effects) effect.id}.length == effects.length;

    return isValid ? BattleMap._(tokens, encounter, effects) : null;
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
        ]),
    ]..sort();
    if (encounter case final encounter?) {
      lines.add(jsonEncode(encounter.signature));
    }
    lines.addAll(
      [for (final effect in effects) jsonEncode(effect.signature)]..sort(),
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
    return BattleMap._(
      left,
      encounter?.without(ids) ?? encounter,
      effects,
    )._settled();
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
  BattleMap? apply(
    BattleMapAction action, {
    required BattleMapActor by,
  }) => switch (action) {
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
    ClearBattleMap() =>
      by.isGameMaster && tokens.isNotEmpty ? const BattleMap() : null,
    PutSpellEffects() => _putEffects(action, by),
    SetSpellEffectRounds() => _setEffectRounds(action, by),
    RemoveSpellEffects() => _removeEffects(action, by),
    ResistSpellEffect() => _resistEffect(action, by),
    UseSpellEffectRoll() => _useEffectRoll(action, by),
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
      EndEncounter() => BattleMap._(
        tokens,
        null,
        effects.map(_afterFight).nonNulls,
      ),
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
            ? start._withFight(start.encounter?.rewoundFrom(fight))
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
      ),
    ]);
  }

  BattleMap? _move(MoveBattleMapToken action, BattleMapActor by) {
    final token = tokenById(action.tokenId);
    if (token == null || !by.controls(token)) return null;
    if (!contains(action.to) || tokenAt(action.to) != null) return null;

    return _withTokens([
      for (final other in tokens)
        other.id == token.id ? token.movedTo(action.to) : other,
    ]);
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
    return BattleMap._(
      [for (final other in tokens) other.id == token.id ? changed : other],
      encounter,
      [
        for (final effect in effects)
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

    return wanted != null && contains(wanted) && tokenAt(wanted) == null
        ? wanted
        : _freeSpawnCell(action.kind);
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
  HexCell? _freeSpawnCell(BattleMapTokenKind kind) {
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
        if (taken.contains(cell)) continue;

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

  // The order of the tokens and the effects does not matter.
  @override
  bool operator ==(Object other) =>
      other is BattleMap &&
      other.encounter == encounter &&
      other.tokens.length == tokens.length &&
      other.tokens.every((token) => tokenById(token.id) == token) &&
      _effectsEquality.equals(other.effects, effects);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(tokens),
    encounter,
    Object.hashAllUnordered(effects),
  );
}
