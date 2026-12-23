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
    'id': event.id,
    ...switch (event) {
      BattleMapActionSent() => {
        'type': 'map.action',
        'by': ?event.by.characterId,
        'seen': ?_encodeSeen(event.seen),
        'action': _encodeAction(event.action),
      },
      BattleMapCompared(:final seen) => {
        'type': 'map.compare',
        'seen': _encodeSeen(seen),
      },
      BattleMapRequested() => {
        'type': 'map.request',
        'deviceId': event.deviceId,
        'seen': ?_encodeSeen(event.seen),
        if (event.pendingIds.isNotEmpty) 'pendingIds': event.pendingIds,
      },
      BattleMapAnswered() => {
        'type': 'map.answer',
        'requestId': event.requestId,
        'deviceId': event.deviceId,
        'revision': event.revision,
        'trust': event.trust.name,
        if (event.silentIds.isNotEmpty) 'silentIds': [...event.silentIds],
        'stood': _idsOf(event.outcomes, stood: true),
        'refused': _idsOf(event.outcomes, stood: false),
        'tokens': _encodeTokens(event.map),
      },
      BattleMapStateSent() => {
        'type': 'map.state',
        'revision': event.revision,
        'undoneId': ?event.undoneId,
        'afterId': ?event.afterId,
        'emptyId': ?event.emptyId,
        if (event.silentIds.isNotEmpty) 'silentIds': [...event.silentIds],
        'tokens': _encodeTokens(event.map),
      },
    },
  };

  /// Reads an event another device sent. Returns null for anything that is
  /// not an event of a version this app can read.
  BattleMapEvent? decode(Object? json) {
    if (json is! Map) return null;

    final version = json['v'];
    if (version is! int || version > BattleMapJsonCodec.version) return null;

    final id = json['id'];
    if (id is! String) return null;

    return switch (json['type']) {
      'map.action' => _decodeActionSent(json, id),
      'map.compare' => switch (_decodeSeen(json['seen'])) {
        final seen? => BattleMapCompared(id: id, seen: seen),
        null => null,
      },
      'map.request' => _decodeRequested(json, id),
      'map.answer' => _decodeAnswered(json, id),
      'map.state' => _decodeState(json, id),
      _ => null,
    };
  }

  Map<String, dynamic>? _encodeSeen(BattleMapSeen? seen) => seen == null
      ? null
      : {
          'eventId': seen.eventId,
          'revision': seen.revision,
          'checksum': seen.checksum,
          if (seen.isGuess) 'isGuess': true,
        };

  List<String> _idsOf(Map<String, bool> outcomes, {required bool stood}) => [
    for (final MapEntry(key: id, :value) in outcomes.entries)
      if (value == stood) id,
  ];

  List<Object> _encodeTokens(BattleMap map) => [
    for (final token in map.tokens) _encodeToken(token),
  ];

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

  BattleMapActionSent? _decodeActionSent(
    Map<dynamic, dynamic> json,
    String id,
  ) {
    final action = _decodeAction(json['action']);
    final characterId = json['by'];
    if (action == null || characterId is! String?) return null;

    return BattleMapActionSent(
      id: id,
      action: action,
      by: characterId == null
          ? const BattleMapActor.gameMaster()
          : BattleMapActor.hero(characterId),
      seen: _decodeSeen(json['seen']),
    );
  }

  BattleMapRequested? _decodeRequested(Map<dynamic, dynamic> json, String id) =>
      switch (json['deviceId']) {
        final String deviceId => BattleMapRequested(
          id: id,
          deviceId: deviceId,
          seen: _decodeSeen(json['seen']),
          pendingIds: _decodeIds(json['pendingIds']),
        ),
        _ => null,
      };

  BattleMapAnswered? _decodeAnswered(Map<dynamic, dynamic> json, String id) {
    final map = _decodeMap(json['tokens']);
    if (map == null) return null;

    return switch ((
      json['requestId'],
      json['deviceId'],
      json['revision'],
      BattleMapTrust.values
          .where((trust) => trust.name == json['trust'])
          .firstOrNull,
    )) {
      (
        final String requestId,
        final String deviceId,
        final int revision,
        final trust?,
      ) =>
        BattleMapAnswered(
          id: id,
          requestId: requestId,
          deviceId: deviceId,
          map: map,
          revision: revision,
          trust: trust,
          silentIds: _decodeIds(json['silentIds']).toSet(),
          outcomes: {
            for (final id in _decodeIds(json['stood'])) id: true,
            for (final id in _decodeIds(json['refused'])) id: false,
          },
        ),
      _ => null,
    };
  }

  List<String> _decodeIds(Object? json) =>
      json is List ? json.whereType<String>().toList() : const [];

  // Only for a check, so an event is good without it.
  BattleMapSeen? _decodeSeen(Object? json) => switch (json) {
    final Map<dynamic, dynamic> json &&
        {
          'eventId': final String eventId,
          'revision': final int revision,
          'checksum': final int checksum,
        } =>
      (
        eventId: eventId,
        revision: revision,
        checksum: checksum,
        isGuess: json['isGuess'] == true,
      ),
    _ => null,
  };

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

  BattleMapStateSent? _decodeState(Map<dynamic, dynamic> json, String id) {
    final map = _decodeMap(json['tokens']);
    if (map == null) return null;

    return switch ((
      json['revision'],
      json['undoneId'],
      json['afterId'],
      json['emptyId'],
    )) {
      (
        final int revision,
        final String? undoneId,
        final String? afterId,
        final String? emptyId,
      ) =>
        BattleMapStateSent(
          id: id,
          map: map,
          revision: revision,
          undoneId: undoneId,
          afterId: afterId,
          emptyId: emptyId,
          silentIds: _decodeIds(json['silentIds']).toSet(),
        ),
      _ => null,
    };
  }

  // One token that cannot be read spoils the whole map: a map without it
  // would look right and not be.
  BattleMap? _decodeMap(Object? json) {
    if (json is! List) return null;

    final tokens = <BattleMapToken>[];
    for (final tokenJson in json) {
      final token = _decodeToken(tokenJson);
      if (token == null) return null;
      tokens.add(token);
    }
    return BattleMap.ofTokens(tokens);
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
