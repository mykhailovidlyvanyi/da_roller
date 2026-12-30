//lib/services/target_test_json_codec.dart

import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/roll_record_json_codec.dart';

/// Turns the events of tests between characters into JSON that goes to every
/// device at the table, and back.
class TargetTestJsonCodec {
  // Raise it when the layout changes in a way older versions of the app
  // cannot read.
  static const int version = 6;

  static const _rolls = RollRecordJsonCodec();

  const TargetTestJsonCodec();

  Map<String, dynamic> encode(TargetTestEvent event) {
    return {
      'v': version,
      'turnId': ?event.turnId,
      ...switch (event) {
        TestRequested(:final request) => {
          'type': 'test.requested',
          'request': _encodeRequest(request),
        },
        TestRolled(
          :final id,
          :final requestId,
          :final side,
          :final roll,
          :final replacesId,
        ) =>
          {
            'type': 'test.rolled',
            'id': id,
            'requestId': requestId,
            'side': side.name,
            'roll': _rolls.encode(roll.record),
            'attributeValue': roll.attributeValue,
            'focusBonus': roll.focusBonus,
            if (roll.canReroll) 'canReroll': true,
            'replacesId': ?replacesId,
          },
        TestCancelled(:final requestId) => {
          'type': 'test.cancelled',
          'requestId': requestId,
        },
        OpenTestsWanted(:final id, :final openIds) => {
          'type': 'test.wanted',
          'id': id,
          if (openIds.isNotEmpty) 'openIds': openIds,
        },
        AttackRolled() => {
          'type': 'attack.rolled',
          'attackId': event.attackId,
          'target': _encodeTarget(event.target),
          'total': event.total,
          if (event.isMelee) 'isMelee': true,
        },
        AttackAnswered(:final attackId, :final isHit) => {
          'type': 'attack.answered',
          'attackId': attackId,
          'isHit': ?isHit,
        },
        OpenTestsKnown(:final id, :final openIds) => {
          'type': 'test.known',
          'id': id,
          'openIds': openIds,
        },
        RollCancelled(:final rollId, :final attackId) => {
          'type': 'roll.cancelled',
          'rollId': rollId,
          'attackId': ?attackId,
        },
        DamageTaken(:final damageId) => {
          'type': 'test.damageTaken',
          'damageId': damageId,
        },
        HealthTaken(:final givenId, :final refusal) => {
          'type': 'test.healthTaken',
          'givenId': givenId,
          'refusal': ?refusal?.name,
        },
        KnockedDown() => {
          'type': 'test.knocked',
          'castId': event.castId,
          'target': _encodeTarget(event.target),
          if (event.losesPrepared) 'losesPrepared': true,
        },
        KnockTaken(:final knockId) => {
          'type': 'test.knockTaken',
          'knockId': knockId,
        },
        ManaChanged() => {
          'type': 'test.mana',
          'id': event.id,
          'target': _encodeTarget(event.target),
          'amount': event.amount,
          'replacesId': ?event.replacesId,
        },
        ManaTaken(:final changeId) => {
          'type': 'test.manaTaken',
          'changeId': changeId,
        },
        CastAsked() => {
          'type': 'cast.asked',
          'id': event.id,
          'castId': event.castId,
          'kind': event.kind.name,
          'mage': _encodeTarget(event.mage),
          'caster': _encodeTarget(event.caster),
          'cost': event.cost,
        },
        CastAnswered(:final askId, :final isStopped) => {
          'type': 'cast.answered',
          'askId': askId,
          'isStopped': isStopped,
        },
        HealthGiven() => {
          'type': 'test.health',
          'id': event.id,
          'target': _encodeTarget(event.target),
          'amount': event.amount,
          'targetAttribute': ?event.targetAttribute,
          if (event.isForDying) 'isForDying': true,
          'replacesId': ?event.replacesId,
        },
        DamageDealt() => {
          'type': 'test.damage',
          'id': event.id,
          'target': _encodeTarget(event.target),
          'damage': event.damage,
          if (event.isPenetrating) 'isPenetrating': true,
          if (event.penetrating > 0) 'penetrating': event.penetrating,
          if (event.drainedBy case final mage?)
            'drainedBy': _encodeTarget(mage),
          'spellId': ?event.spellId,
          if (event.isOrdinaryWeapon) 'isOrdinaryWeapon': true,
          'replacesId': ?event.replacesId,
        },
      },
    };
  }

  /// Reads an event another device sent. Returns null for anything that is
  /// not an event of a version this app can read.
  TargetTestEvent? decode(Object? json) {
    if (json is! Map) return null;

    final version = json['v'];
    if (version is! int || version > TargetTestJsonCodec.version) return null;

    return switch (json['type']) {
      'test.requested' => _decodeRequested(json),
      'test.rolled' => _decodeRolled(json),
      'test.cancelled' => switch (json['requestId']) {
        final String requestId => TestCancelled(requestId),
        _ => null,
      },
      'test.wanted' => switch (json['id']) {
        final String id => OpenTestsWanted(
          id,
          openIds: _stringList(json['openIds']) ?? const [],
        ),
        _ => null,
      },
      'attack.rolled' => _decodeAttack(json),
      'attack.answered' => switch ((json['attackId'], json['isHit'])) {
        (final String attackId, final bool? isHit) => AttackAnswered(
          attackId,
          isHit: isHit,
        ),
        _ => null,
      },
      'test.known' => switch ((json['id'], _stringList(json['openIds']))) {
        (final String id, final openIds?) => OpenTestsKnown(
          id,
          openIds: openIds,
        ),
        _ => null,
      },
      'roll.cancelled' => switch ((json['rollId'], json['attackId'])) {
        (final String rollId, final String? attackId) => RollCancelled(
          rollId,
          attackId: attackId,
        ),
        _ => null,
      },
      'test.damageTaken' => switch (json['damageId']) {
        final String damageId => DamageTaken(damageId),
        _ => null,
      },
      'test.damage' => _decodeDamage(json),
      'test.healthTaken' => switch (json['givenId']) {
        final String givenId => HealthTaken(
          givenId,
          refusal: HealthRefusalReason.values
              .where((one) => one.name == json['refusal'])
              .firstOrNull,
        ),
        _ => null,
      },
      'test.health' => _decodeHealth(json),
      'test.knocked' => _decodeKnocked(json),
      'test.knockTaken' => switch (json['knockId']) {
        final String knockId => KnockTaken(knockId),
        _ => null,
      },
      'test.mana' => _decodeMana(json),
      'test.manaTaken' => switch (json['changeId']) {
        final String changeId => ManaTaken(changeId),
        _ => null,
      },
      'cast.asked' => _decodeCastAsked(json),
      'cast.answered' => switch ((json['askId'], json['isStopped'])) {
        (final String askId, final bool isStopped) => CastAnswered(
          askId,
          isStopped: isStopped,
        ),
        _ => null,
      },
      _ => null,
    };
  }

  Map<String, dynamic> _encodeRequest(TestRequest request) => {
    'id': request.id,
    'initiator': _encodeParty(request.initiator),
    'target': _encodeParty(request.target),
    'focusIds': request.focusIds,
    'difficulty': switch (request.difficulty) {
      TestAgainst(:final targetNumber) => {
        'type': 'against',
        'targetNumber': targetNumber,
      },
      TestOpposed(:final initiatorFocusIds) => {
        'type': 'opposed',
        'initiatorFocusIds': initiatorFocusIds,
      },
    },
    'source': switch (request.source) {
      SpellTestSource(
        :final spellId,
        :final spellName,
        :final castDragonDie,
        :final isSecondary,
      ) =>
        {
          'type': 'spell',
          'spellId': spellId,
          'spellName': ?spellName,
          'castDragonDie': ?castDragonDie,
          if (isSecondary) 'isSecondary': true,
        },
    },
  };

  Map<String, dynamic> _encodeParty(TestParty party) => {
    'characterId': ?party.characterId,
    'name': party.name,
    'tokenId': party.tokenId,
  };

  Map<String, dynamic> _encodeTarget(RollTarget target) => {
    'name': target.name,
    'tokenId': target.tokenId,
    'characterId': ?target.characterId,
  };

  TestRequested? _decodeRequested(Map<dynamic, dynamic> json) {
    final request = json['request'];
    if (request is! Map) return null;

    final id = request['id'];
    final initiator = _decodeParty(request['initiator']);
    final target = _decodeParty(request['target']);
    final focusIds = _stringList(request['focusIds']);
    final difficulty = _decodeDifficulty(request['difficulty']);
    final source = _decodeSource(request['source']);

    if (id is! String ||
        initiator == null ||
        target == null ||
        focusIds == null ||
        focusIds.isEmpty ||
        difficulty == null ||
        source == null) {
      return null;
    }

    return TestRequested(
      TestRequest(
        id: id,
        initiator: initiator,
        target: target,
        focusIds: focusIds,
        difficulty: difficulty,
        source: source,
      ),
      turnId: _turnIdOf(json),
    );
  }

  TestParty? _decodeParty(Object? json) {
    if (json is! Map) return null;

    return switch ((json['characterId'], json['name'], json['tokenId'])) {
      (final String? characterId, final String name, final String tokenId) =>
        TestParty(characterId: characterId, name: name, tokenId: tokenId),
      _ => null,
    };
  }

  TestDifficulty? _decodeDifficulty(Object? json) {
    if (json is! Map) return null;

    return switch (json['type']) {
      'against' => switch (json['targetNumber']) {
        final int targetNumber => TestAgainst(targetNumber),
        _ => null,
      },
      'opposed' => switch (_stringList(json['initiatorFocusIds'])) {
        final List<String> ids when ids.isNotEmpty => TestOpposed(ids),
        _ => null,
      },
      _ => null,
    };
  }

  TestSource? _decodeSource(Object? json) {
    if (json is! Map) return null;

    return switch ((
      json['type'],
      json['spellId'],
      json['spellName'],
      json['castDragonDie'],
    )) {
      (
        'spell',
        final String spellId,
        final String? spellName,
        final int? castDragonDie,
      ) =>
        SpellTestSource(
          spellId,
          spellName: spellName,
          castDragonDie: castDragonDie,
          isSecondary: json['isSecondary'] == true,
        ),
      _ => null,
    };
  }

  TestRolled? _decodeRolled(Map<dynamic, dynamic> json) {
    final id = json['id'];
    final requestId = json['requestId'];
    final side = TestSide.values
        .where((side) => side.name == json['side'])
        .firstOrNull;
    final record = _rolls.decode(json['roll']);
    final attributeValue = json['attributeValue'];
    final focusBonus = json['focusBonus'] ?? 0;
    final replacesId = json['replacesId'];

    if (id is! String ||
        requestId is! String ||
        side == null ||
        record == null ||
        attributeValue is! int ||
        focusBonus is! int ||
        replacesId is! String?) {
      return null;
    }

    return TestRolled(
      id: id,
      requestId: requestId,
      side: side,
      roll: TestRoll(
        record: record,
        attributeValue: attributeValue,
        focusBonus: focusBonus,
        canReroll: json['canReroll'] == true,
      ),
      replacesId: replacesId,
    );
  }

  AttackRolled? _decodeAttack(Map<dynamic, dynamic> json) {
    final target = _decodeTarget(json['target']);

    return switch ((json['attackId'], json['total'])) {
      (final String attackId, final int total) when target != null =>
        AttackRolled(
          attackId: attackId,
          target: target,
          total: total,
          isMelee: json['isMelee'] == true,
          turnId: _turnIdOf(json),
        ),
      _ => null,
    };
  }

  RollTarget? _decodeTarget(Object? json) {
    if (json is! Map) return null;

    return switch ((json['name'], json['tokenId'], json['characterId'])) {
      (final String name, final String tokenId, final String? characterId) =>
        RollTarget(name: name, tokenId: tokenId, characterId: characterId),
      _ => null,
    };
  }

  DamageDealt? _decodeDamage(Map<dynamic, dynamic> json) {
    final id = json['id'];
    final target = _decodeTarget(json['target']);
    final damage = json['damage'];
    final replacesId = json['replacesId'];

    if (id is! String || target == null || damage is! int) return null;
    final spellId = json['spellId'];
    if (replacesId != null && replacesId is! String) return null;
    if (spellId != null && spellId is! String) return null;
    final penetrating = json['penetrating'] ?? 0;
    if (penetrating is! int || penetrating < 0) return null;

    return DamageDealt(
      id: id,
      target: target,
      damage: damage,
      isPenetrating: json['isPenetrating'] == true,
      penetrating: penetrating,
      drainedBy: _decodeTarget(json['drainedBy']),
      spellId: spellId as String?,
      isOrdinaryWeapon: json['isOrdinaryWeapon'] == true,
      replacesId: replacesId as String?,
      turnId: _turnIdOf(json),
    );
  }

  KnockedDown? _decodeKnocked(Map<dynamic, dynamic> json) {
    final target = _decodeTarget(json['target']);

    return switch (json['castId']) {
      final String castId when target != null => KnockedDown(
        castId: castId,
        target: target,
        losesPrepared: json['losesPrepared'] == true,
        turnId: _turnIdOf(json),
      ),
      _ => null,
    };
  }

  ManaChanged? _decodeMana(Map<dynamic, dynamic> json) {
    final target = _decodeTarget(json['target']);

    return switch ((json['id'], json['amount'], json['replacesId'])) {
      (final String id, final int amount, final String? replacesId)
          when target != null =>
        ManaChanged(
          id: id,
          target: target,
          amount: amount,
          replacesId: replacesId,
          turnId: _turnIdOf(json),
        ),
      _ => null,
    };
  }

  CastAsked? _decodeCastAsked(Map<dynamic, dynamic> json) {
    final mage = _decodeTarget(json['mage']);
    final caster = _decodeTarget(json['caster']);
    final kind = CastStopKind.values
        .where((kind) => kind.name == json['kind'])
        .firstOrNull;

    return switch ((json['id'], json['castId'], json['cost'])) {
      (final String id, final String castId, final int cost)
          when mage != null && caster != null && kind != null && cost >= 0 =>
        CastAsked(
          id: id,
          castId: castId,
          kind: kind,
          mage: mage,
          caster: caster,
          cost: cost,
          turnId: _turnIdOf(json),
        ),
      _ => null,
    };
  }

  HealthGiven? _decodeHealth(Map<dynamic, dynamic> json) {
    final target = _decodeTarget(json['target']);

    return switch ((
      json['id'],
      json['amount'],
      json['targetAttribute'],
      json['replacesId'],
    )) {
      (
        final String id,
        final int amount,
        final String? targetAttribute,
        final String? replacesId,
      )
          when target != null && amount >= 0 =>
        HealthGiven(
          id: id,
          target: target,
          amount: amount,
          targetAttribute: targetAttribute,
          isForDying: json['isForDying'] == true,
          replacesId: replacesId,
          turnId: _turnIdOf(json),
        ),
      _ => null,
    };
  }

  String? _turnIdOf(Map<dynamic, dynamic> json) => switch (json['turnId']) {
    final String id => id,
    _ => null,
  };

  List<String>? _stringList(Object? json) {
    if (json is! List || json.any((value) => value is! String)) return null;

    return json.cast<String>();
  }
}
