//lib/models/battle_map/battle_map.dart

import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';

import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';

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

  const BattleMap() : tokens = const [], encounter = null;

  BattleMap._(Iterable<BattleMapToken> tokens, [Encounter? encounter])
    : tokens = List.unmodifiable(tokens),
      encounter = tokens.isEmpty ? null : encounter;

  // This map with other tokens, and the fight that goes on with them.
  BattleMap _withTokens(Iterable<BattleMapToken> tokens) =>
      BattleMap._(tokens, encounter)._settled();

  BattleMap withEncounter(Encounter? encounter) =>
      BattleMap._(tokens, encounter)._settled();

  // The turn never stays with a token that has left the map.
  BattleMap _settled() {
    final settled = encounter?.settled(isPresent: _isPresent, canAct: _canAct);

    return identical(settled, encounter) ? this : BattleMap._(tokens, settled);
  }

  bool _isPresent(String tokenId) => tokenById(tokenId) != null;

  bool _canAct(String tokenId) => tokenById(tokenId)?.isDefeated == false;

  // The map another device sent. Null when no map can be like that: with two
  // tokens of one id, of one hero or on one hexagon, or a token off the map.
  static BattleMap? ofTokens(
    List<BattleMapToken> tokens, {
    Encounter? encounter,
  }) {
    final heroIds = [
      for (final token in tokens)
        if (token.kind == BattleMapTokenKind.hero) token.sourceId,
    ];
    final isValid =
        heroIds.toSet().length == heroIds.length &&
        tokens.every((token) => contains(token.cell)) &&
        tokens.map((token) => token.id).toSet().length == tokens.length &&
        tokens.map((token) => token.cell).toSet().length == tokens.length;

    return isValid ? BattleMap._(tokens, encounter) : null;
  }

  // The same on every device for the same tokens in any order and the same
  // fight, so two devices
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
    return BattleMap._(left, encounter?.without(ids) ?? encounter)._settled();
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
      EndEncounter() => BattleMap._(tokens),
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

    return _withTokens([
      for (final other in tokens) other.id == token.id ? changed : other,
    ]);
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

  // The order of the tokens does not matter.
  @override
  bool operator ==(Object other) =>
      other is BattleMap &&
      other.encounter == encounter &&
      other.tokens.length == tokens.length &&
      other.tokens.every((token) => tokenById(token.id) == token);

  @override
  int get hashCode => Object.hash(Object.hashAllUnordered(tokens), encounter);
}
