//lib/services/battle_map_json_codec.dart

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/table/battle_map_event.dart';

/// Turns the events of the battle map into JSON that goes to every device at
/// the table, and back.
class BattleMapJsonCodec {
  // Raise it when the layout changes in a way older versions of the app
  // cannot read.
  static const int version = 1;

  const BattleMapJsonCodec();

  Map<String, dynamic> encode(BattleMapEvent event) => {
    'v': version,
    ...switch (event) {
      BattleMapActionSent() => {
        'type': 'map.action',
        'id': event.id,
        'by': ?event.by.characterId,
        'checksum': event.checksum,
        'action': _encodeAction(event.action),
      },
      BattleMapRequested(:final requestId) => {
        'type': 'map.request',
        'requestId': requestId,
      },
      BattleMapStateSent(:final map, :final requestId) => {
        'type': 'map.state',
        'requestId': ?requestId,
        'tokens': [for (final token in map.tokens) _encodeToken(token)],
      },
    },
  };

  /// Reads an event another device sent. Returns null for anything that is
  /// not an event of a version this app can read.
  BattleMapEvent? decode(Object? json) {
    if (json is! Map) return null;

    final version = json['v'];
    if (version is! int || version > BattleMapJsonCodec.version) return null;

    return switch (json['type']) {
      'map.action' => _decodeActionSent(json),
      'map.request' => switch (json['requestId']) {
        final String requestId => BattleMapRequested(requestId),
        _ => null,
      },
      'map.state' => _decodeState(json),
      _ => null,
    };
  }

  Map<String, dynamic> _encodeAction(BattleMapAction action) =>
      switch (action) {
        AddBattleMapToken() => {
          'type': 'add',
          'tokenId': action.tokenId,
          'kind': action.kind.name,
          'sourceId': action.sourceId,
          'name': action.name,
          'health': ?action.health,
          'maxHealth': ?action.maxHealth,
          'cell': ?_encodeCell(action.cell),
          'number': ?action.number,
        },
        MoveBattleMapToken(:final tokenId, :final to) => {
          'type': 'move',
          'tokenId': tokenId,
          'to': _encodeCell(to),
        },
        ChangeBattleMapTokenHealth(:final tokenId, :final change) => {
          'type': 'changeHealth',
          'tokenId': tokenId,
          'change': change,
        },
        SetBattleMapTokenHealth() => {
          'type': 'setHealth',
          'tokenId': action.tokenId,
          'health': action.health,
          'maxHealth': action.maxHealth,
        },
        RemoveBattleMapToken(:final tokenId) => {
          'type': 'remove',
          'tokenId': tokenId,
        },
        RemoveNpcFromBattleMap(:final npcId) => {
          'type': 'removeNpc',
          'npcId': npcId,
        },
        ClearBattleMap() => {'type': 'clear'},
      };

  // Short keys, as the whole map has to fit into one message, which PubNub
  // sends as a part of an address: id, kind, source, name, number, cell and
  // Health.
  Map<String, dynamic> _encodeToken(BattleMapToken token) => {
    'i': token.id,
    'k': token.kind.name,
    's': token.sourceId,
    'n': token.name,
    if (token.number != 1) 'u': token.number,
    'c': _encodeCell(token.cell),
    'h': ?token.health,
    'm': ?token.maxHealth,
  };

  List<int>? _encodeCell(HexCell? cell) =>
      cell == null ? null : [cell.column, cell.row];

  BattleMapActionSent? _decodeActionSent(Map<dynamic, dynamic> json) {
    final action = _decodeAction(json['action']);
    if (action == null) return null;

    return switch ((json['id'], json['by'], json['checksum'])) {
      (final String id, final String? characterId, final int checksum) =>
        BattleMapActionSent(
          id: id,
          action: action,
          by: characterId == null
              ? const BattleMapActor.gameMaster()
              : BattleMapActor.hero(characterId),
          checksum: checksum,
        ),
      _ => null,
    };
  }

  BattleMapAction? _decodeAction(Object? json) {
    if (json is! Map) return null;

    return switch ((json['type'], json['tokenId'])) {
      ('add', final String tokenId) => _decodeAdd(json, tokenId),
      ('move', final String tokenId) => switch (_decodeCell(json['to'])) {
        final to? => MoveBattleMapToken(tokenId: tokenId, to: to),
        null => null,
      },
      ('changeHealth', final String tokenId) => switch (json['change']) {
        final int change => ChangeBattleMapTokenHealth(
          tokenId: tokenId,
          change: change,
        ),
        _ => null,
      },
      ('setHealth', final String tokenId) => switch ((
        json['health'],
        json['maxHealth'],
      )) {
        (final int health, final int maxHealth) => SetBattleMapTokenHealth(
          tokenId: tokenId,
          health: health,
          maxHealth: maxHealth,
        ),
        _ => null,
      },
      ('remove', final String tokenId) => RemoveBattleMapToken(tokenId),
      ('removeNpc', _) => switch (json['npcId']) {
        final String npcId => RemoveNpcFromBattleMap(npcId),
        _ => null,
      },
      ('clear', _) => const ClearBattleMap(),
      _ => null,
    };
  }

  AddBattleMapToken? _decodeAdd(Map<dynamic, dynamic> json, String tokenId) {
    final cell = _decodeCell(json['cell']);
    if (cell == null && json['cell'] != null) return null;

    return switch ((
      _decodeKind(json['kind']),
      json['sourceId'],
      json['name'],
      json['health'],
      json['maxHealth'],
      json['number'],
    )) {
      (
        final kind?,
        final String sourceId,
        final String name,
        final int? health,
        final int? maxHealth,
        final int? number,
      ) =>
        AddBattleMapToken(
          tokenId: tokenId,
          kind: kind,
          sourceId: sourceId,
          name: name,
          health: health,
          maxHealth: maxHealth,
          cell: cell,
          number: number,
        ),
      _ => null,
    };
  }

  // One token that cannot be read spoils the whole map: a map without it
  // would look right and not be.
  BattleMapStateSent? _decodeState(Map<dynamic, dynamic> json) {
    final tokensJson = json['tokens'];
    final requestId = json['requestId'];
    if (tokensJson is! List || requestId is! String?) return null;

    final tokens = <BattleMapToken>[];
    for (final tokenJson in tokensJson) {
      final token = _decodeToken(tokenJson);
      if (token == null) return null;
      tokens.add(token);
    }

    final map = BattleMap.ofTokens(tokens);
    return map == null ? null : BattleMapStateSent(map, requestId: requestId);
  }

  BattleMapToken? _decodeToken(Object? json) {
    if (json is! Map) return null;

    return switch ((
      json['i'],
      _decodeKind(json['k']),
      json['s'],
      json['n'],
      json['u'] ?? 1,
      _decodeCell(json['c']),
      json['h'],
      json['m'],
    )) {
      (
        final String id,
        final kind?,
        final String sourceId,
        final String name,
        final int number,
        final cell?,
        final int? health,
        final int? maxHealth,
      )
          when number > 0 =>
        BattleMapToken(
          id: id,
          kind: kind,
          sourceId: sourceId,
          name: name,
          number: number,
          cell: cell,
          health: health,
          maxHealth: maxHealth,
        ),
      _ => null,
    };
  }

  BattleMapTokenKind? _decodeKind(Object? json) =>
      BattleMapTokenKind.values.where((kind) => kind.name == json).firstOrNull;

  HexCell? _decodeCell(Object? json) => switch (json) {
    [final int column, final int row] => HexCell(column, row),
    _ => null,
  };
}
