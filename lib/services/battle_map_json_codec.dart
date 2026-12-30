//lib/services/battle_map_json_codec.dart

import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/spell_death.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/table/battle_map_event.dart';

/// Turns the events of the battle map into JSON that goes to every device at
/// the table, and back.
class BattleMapJsonCodec {
  // Raise it when the layout changes in a way older versions of the app
  // cannot read.
  static const int version = 12;

  const BattleMapJsonCodec();

  Map<String, dynamic> encode(BattleMapEvent event) => {
    'v': version,
    'id': event.id,
    ...switch (event) {
      BattleMapActionSent() => {
        'type': 'map.action',
        'by': ?event.by.characterId,
        'turnId': ?event.turnId,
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
        'fight': ?_encodeEncounter(event.map.encounter),
        ..._encodeSpells(event.map),
      },
      BattleMapStateSent() => {
        'type': 'map.state',
        'revision': event.revision,
        'afterId': ?event.afterId,
        'emptyId': ?event.emptyId,
        if (event.silentIds.isNotEmpty) 'silentIds': [...event.silentIds],
        'tokens': _encodeTokens(event.map),
        'fight': ?_encodeEncounter(event.map.encounter),
        ..._encodeSpells(event.map),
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

  Map<String, dynamic> _encodeAction(
    BattleMapAction action,
  ) => switch (action) {
    AddBattleMapToken() => {
      'type': 'add',
      'tokenId': action.tokenId,
      'kind': action.kind.name,
      'sourceId': action.sourceId,
      'name': action.name,
      'health': ?action.health,
      'maxHealth': ?action.maxHealth,
      if (action.hasMana) 'hasMana': true,
      'cell': ?_encodeCell(action.cell),
      'number': ?action.number,
    },
    MoveBattleMapToken(:final tokenId, :final to) => {
      'type': 'move',
      'tokenId': tokenId,
      'to': _encodeCell(to),
    },
    ChangeBattleMapTokenHealth() => {
      'type': 'changeHealth',
      'tokenId': action.tokenId,
      'change': action.change,
      'spellId': ?action.spellId,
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
    SetBattleMapTokenSide(:final tokenId, :final side) => {
      'type': 'setSide',
      'tokenId': tokenId,
      'side': side.name,
    },
    ClearBattleMap() => {'type': 'clear'},
    PutSpellEffects(:final effects) => {
      'type': 'putEffects',
      'effects': [
        for (final effect in effects) _encodeEffect(effect, (id) => id),
      ],
    },
    SetSpellEffectRounds() => {
      'type': 'effectRounds',
      'castId': action.castId,
      'rounds': action.rounds,
      if (action.hasUpkeep) 'hasUpkeep': true,
    },
    RemoveSpellEffects(:final castId, :final targetId, :final isOverByItself) =>
      {
        'type': 'removeEffects',
        'castId': castId,
        'targetId': ?targetId,
        if (isOverByItself) 'isOver': true,
      },
    DispelSpells(:final casterId, :final spells) => {
      'type': 'dispel',
      'casterId': casterId,
      'spells': [
        for (final (:castId, :targetId) in spells) [castId, ?targetId],
      ],
    },
    ResistSpellEffect() => {
      'type': 'resistEffect',
      'castId': action.castId,
      'targetId': action.targetId,
      'turn': ?action.turn,
      if (action.hasPassed) 'hasPassed': true,
      if (action.staysResisted) 'staysResisted': true,
      if (action.canReroll) 'canReroll': true,
    },
    UseSpellEffectRoll() => {
      'type': 'effectRoll',
      'castId': action.castId,
      'targetId': action.targetId,
      'turn': action.turn,
    },
    FireSpellWard() => {
      'type': 'fireWard',
      'castId': action.castId,
      'targetId': action.targetId,
      if (action.isFired) 'isFired': true,
    },
    UseSpellWard(:final castId, :final targetId) => {
      'type': 'useWard',
      'castId': castId,
      'targetId': targetId,
    },
    TellHeroDying(:final tokenId, :final spellId) => {
      'type': 'heroDying',
      'tokenId': tokenId,
      'spellId': ?spellId,
    },
    MarkHeroDead(:final tokenId) => {'type': 'heroDead', 'tokenId': tokenId},
    TellHeroRisen(:final tokenId) => {'type': 'heroRisen', 'tokenId': tokenId},
    SettleSpellDeath() => {
      'type': 'settleDeath',
      'deathId': action.deathId,
      if (action.isConfirmed) 'isConfirmed': true,
      if (action.spirit case (:final tokenId, :final name)) ...{
        'spiritId': tokenId,
        'spiritName': name,
      },
    },
    UseDeathReaction() => {
      'type': 'useDeath',
      'deathId': action.deathId,
      'castId': action.castId,
      'nextTargetId': ?action.nextTargetId,
      if (action.isDropped) 'isDropped': true,
    },
    PutSpellZone(:final zone) => {
      'type': 'putZone',
      'zone': _encodeZone(zone, (id) => id),
    },
    IgniteSpellZone(:final castId) => {'type': 'ignite', 'castId': castId},
    ShieldFromSpellZone(:final castId, :final targetId) => {
      'type': 'shieldFromZone',
      'castId': castId,
      'targetId': targetId,
    },
    SettleSpellZoneTest() => {
      'type': 'zoneTest',
      'eventId': action.eventId,
      if (action.hasPassed) 'hasPassed': true,
      if (action.canReroll) 'canReroll': true,
      'rounds': ?action.rounds,
    },
    UseSpellZoneRoll(:final eventIds) => {
      'type': 'zoneRoll',
      'eventIds': eventIds,
    },
    DismissSpellZoneEvent(:final eventId) => {
      'type': 'dismissZoneEvent',
      'eventId': eventId,
    },
    MoveTokensBySpell() => {
      'type': 'moveBySpell',
      'castId': action.castId,
      'spellId': action.spellId,
      'casterId': action.casterId,
      'center': _encodeCell(action.center),
      'move': action.move.name,
      'meters': action.meters,
      'targetIds': action.targetIds,
    },
    RollInitiative() => {
      'type': 'initiative',
      'tokenId': action.tokenId,
      'fightId': action.encounterId,
      'roll': _encodeRoll(action.roll),
      if (action.isReroll) 'isReroll': true,
    },
    BeginEncounter() => {'type': 'beginFight'},
    EndEncounter() => {'type': 'endFight'},
    EndTurn(:final turn) => {'type': 'endTurn', 'turn': turn},
    StepTurnBack(:final turn) => {'type': 'stepBack', 'turn': turn},
    RewindTurn(:final turn, :final start) => {
      'type': 'rewind',
      'turn': turn,
      'tokens': _encodeTokens(start),
      'fight': ?_encodeEncounter(start.encounter),
      ..._encodeSpells(start),
    },
    SeizeInitiative(:final tokenId) => {'type': 'seize', 'tokenId': tokenId},
    SetInitiative(:final tokenId, :final total) => {
      'type': 'setInitiative',
      'tokenId': tokenId,
      'total': total,
    },
    PlaceInOrder(:final tokenId, :final beforeId) => {
      'type': 'place',
      'tokenId': tokenId,
      'beforeId': ?beforeId,
    },
    SettleInitiativeTie(:final tokenId) => {
      'type': 'settleTie',
      'tokenId': tokenId,
    },
  };

  // The spells that last on the map, without the lists that are empty. The tokens are
  // places in the list of the tokens, but for those who have left the map.
  Map<String, dynamic> _encodeSpells(BattleMap map) {
    final ids = [for (final token in map.tokens) token.id];
    Object encodeId(String id) => ids.contains(id) ? ids.indexOf(id) : id;

    return {
      if (map.effects.isNotEmpty)
        'effects': [
          for (final effect in map.effects) _encodeEffect(effect, encodeId),
        ],
      if (map.zones.isNotEmpty)
        'zones': [for (final zone in map.zones) _encodeZone(zone, encodeId)],
      if (map.zoneEvents.isNotEmpty)
        'zoneEvents': [
          for (final event in map.zoneEvents) _encodeZoneEvent(event, encodeId),
        ],
      if (map.deaths.isNotEmpty)
        'deaths': [
          for (final death in map.deaths) _encodeDeath(death, encodeId),
        ],
    };
  }

  // Token, stage, turn, 1 when they are only dying and 2 when they have risen, and the spells that answer to it
  // with those they hit.
  List<Object?> _encodeDeath(
    SpellDeath death,
    Object Function(String tokenId) encodeId,
  ) => [
    encodeId(death.tokenId),
    death.stage.name,
    death.turn,
    (death.isDying ? 1 : 0) | (death.hasRisen ? 2 : 0),
    [
      for (final reaction in death.reactions)
        [
          _encodeEffect(reaction.effect, encodeId),
          [for (final id in reaction.targetIds) encodeId(id)],
        ],
    ],
  ];

  // Cast, spell, step, caster and their side, Magic, spellpower, the span, the rounds,
  // the last round, the middle, the radius, the flags, the number of the events, those
  // who failed, those who passed and the shields that have paid.
  List<Object?> _encodeZone(
    SpellZone zone,
    Object Function(String tokenId) encodeId,
  ) => [
    zone.castId,
    zone.spellId,
    zone.step,
    encodeId(zone.casterId),
    zone.casterSide.name,
    zone.magic,
    zone.spellpower,
    zone.span.name,
    zone.rounds,
    zone.endRound,
    _encodeCell(zone.center),
    zone.radius,
    (zone.hasUpkeep ? 1 : 0) + (zone.isBurning ? 2 : 0) + (zone.isUsed ? 4 : 0),
    zone.eventCount,
    [for (final id in zone.failedIds) encodeId(id)],
    [for (final id in zone.passedIds) encodeId(id)],
    [
      for (final (:tokenId, :castId) in zone.paidShields)
        [encodeId(tokenId), castId],
    ],
  ];

  // Cast, spell, target, trigger, turn, number, test and whether it was rolled for.
  List<Object?> _encodeZoneEvent(
    SpellZoneEvent event,
    Object Function(String tokenId) encodeId,
  ) => [
    event.castId,
    event.spellId,
    encodeId(event.targetId),
    event.trigger.name,
    event.turn,
    event.serial,
    event.test.name,
    if (event.isRolled) 1,
  ];

  // Short as the tokens are: cast, spell, step, caster, target, Magic, spellpower,
  // the span, the rounds, the last round and the flags. Then, unless all of them are
  // 0, the turns it was put, tested, rolled for and last failed but could be rolled
  // again in, and the failed tests. Then the name of one that comes from no spell. Last,
  // unless all of them are as usual, the Willpower, the part and the test.
  List<Object?> _encodeEffect(
    SpellEffect effect,
    Object Function(String tokenId) encodeId,
  ) => [
    effect.castId,
    effect.spellId,
    effect.step,
    encodeId(effect.casterId),
    encodeId(effect.targetId),
    effect.magic,
    effect.spellpower,
    effect.span.name,
    effect.rounds,
    effect.endRound,
    (effect.isResisted ? 1 : 0) +
        (effect.hasUpkeep ? 2 : 0) +
        (effect.endsOnDamage ? 4 : 0) +
        (effect.isFired ? 8 : 0),
    if (_turnsOf(effect) case final turns when turns.any((turn) => turn != 0))
      ...turns,
    ?effect.name,
    if (effect.willpower != 0 ||
        effect.part != SpellEffectPart.main ||
        effect.test != SpellEffectTest.none)
      [effect.willpower, effect.part.name, effect.test.name],
  ];

  static List<int> _turnsOf(SpellEffect effect) => [
    effect.putAt,
    effect.triedAt,
    effect.rolledAt,
    effect.rerollAt,
    effect.failures,
  ];

  // Null when any of them cannot be read.
  static List<T>? _decodeAll<T extends Object>(
    Object? json,
    T? Function(Object? json) decode,
  ) {
    if (json is! List) return null;

    final all = [for (final one in json) ?decode(one)];
    return all.length == json.length ? all : null;
  }

  // The token by its place in [ids], the tokens of the map, or by its id.
  static String? _decodeId(Object? json, List<String> ids) => switch (json) {
    final String id => id,
    final int index when index >= 0 && index < ids.length => ids[index],
    _ => null,
  };

  static T? _byName<T extends Enum>(List<T> values, Object? name) =>
      values.where((value) => value.name == name).firstOrNull;

  SpellZone? _decodeZone(Object? json, List<String> ids) {
    if (json case [
      final String castId,
      final String spellId,
      final int step,
      final casterJson,
      final sideJson,
      final int magic,
      final int spellpower,
      final spanJson,
      final int? rounds,
      final int? endRound,
      final centerJson,
      final int radius,
      final int flags,
      final int eventCount,
      final failedJson,
      final passedJson,
      final paidJson,
    ]) {
      final casterId = _decodeId(casterJson, ids);
      final side = _byName(BattleMapSide.values, sideJson);
      final span = _byName(SpellEffectSpan.values, spanJson);
      final center = _decodeCell(centerJson);
      final failedIds = _decodeAll(failedJson, (id) => _decodeId(id, ids));
      final passedIds = _decodeAll(passedJson, (id) => _decodeId(id, ids));
      final paidShields = _decodeAll(
        paidJson,
        (json) => _decodePaid(json, ids),
      );
      if (casterId == null ||
          side == null ||
          span == null ||
          center == null && centerJson != null ||
          failedIds == null ||
          passedIds == null ||
          paidShields == null) {
        return null;
      }

      return SpellZone(
        castId: castId,
        spellId: spellId,
        step: step,
        casterId: casterId,
        casterSide: side,
        magic: magic,
        spellpower: spellpower,
        span: span,
        rounds: rounds,
        endRound: endRound,
        hasUpkeep: flags & 1 != 0,
        center: center,
        radius: radius,
        failedIds: failedIds,
        passedIds: passedIds,
        paidShields: paidShields,
        isBurning: flags & 2 != 0,
        isUsed: flags & 4 != 0,
        eventCount: eventCount,
      );
    }
    return null;
  }

  PaidShield? _decodePaid(Object? json, List<String> ids) => switch (json) {
    [final id, final String castId] => switch (_decodeId(id, ids)) {
      final tokenId? => (tokenId: tokenId, castId: castId),
      null => null,
    },
    _ => null,
  };

  SpellZoneEvent? _decodeZoneEvent(Object? json, List<String> ids) {
    if (json case [
      final String castId,
      final String spellId,
      final targetJson,
      final triggerJson,
      final int turn,
      final int serial,
      final testJson,
      ...final rest,
    ]) {
      final targetId = _decodeId(targetJson, ids);
      final trigger = _byName(SpellZoneTrigger.values, triggerJson);
      final test = _byName(SpellZoneTest.values, testJson);
      if (targetId == null || trigger == null || test == null) return null;

      return SpellZoneEvent(
        castId: castId,
        spellId: spellId,
        targetId: targetId,
        trigger: trigger,
        turn: turn,
        serial: serial,
        test: test,
        isRolled: rest.isNotEmpty,
      );
    }
    return null;
  }

  SpellEffect? _decodeEffect(Object? json, List<String> ids) {
    if (json case [
      final String castId,
      final String spellId,
      final int step,
      final casterJson,
      final targetJson,
      final int magic,
      final int spellpower,
      final spanJson,
      final int? rounds,
      final int? endRound,
      final int flags,
      ...final tail,
    ]) {
      final extra = tail.lastOrNull;
      final rest = extra is List ? tail.sublist(0, tail.length - 1) : tail;
      final (:willpower, :part, :test) = switch (extra) {
        [final int willpower, final part, final test] => (
          willpower: willpower,
          part: _byName(SpellEffectPart.values, part),
          test: _byName(SpellEffectTest.values, test),
        ),
        List() => (willpower: 0, part: null, test: null),
        _ => (
          willpower: 0,
          part: SpellEffectPart.main,
          test: SpellEffectTest.none,
        ),
      };
      if (part == null || test == null) return null;

      final name = rest.lastOrNull;
      final turnsJson = name is String
          ? rest.sublist(0, rest.length - 1)
          : rest;
      final casterId = _decodeId(casterJson, ids);
      final targetId = _decodeId(targetJson, ids);
      final span = _byName(SpellEffectSpan.values, spanJson);
      final turns = turnsJson.isEmpty
          ? const [0, 0, 0, 0, 0]
          : turnsJson.whereType<int>().toList();
      if (casterId == null || targetId == null || span == null) return null;
      if (turns.length != 5 || turnsJson.length > 5) return null;

      return SpellEffect(
        castId: castId,
        spellId: spellId,
        step: step,
        casterId: casterId,
        targetId: targetId,
        magic: magic,
        spellpower: spellpower,
        willpower: willpower,
        part: part,
        test: test,
        isFired: flags & 8 != 0,
        isResisted: flags & 1 != 0,
        span: span,
        rounds: rounds,
        endRound: endRound,
        hasUpkeep: flags & 2 != 0,
        endsOnDamage: flags & 4 != 0,
        putAt: turns[0],
        triedAt: turns[1],
        rolledAt: turns[2],
        rerollAt: turns[3],
        failures: turns[4],
        name: name is String ? name : null,
      );
    }
    return null;
  }

  SpellDeath? _decodeDeath(Object? json, List<String> ids) {
    if (json case [
      final tokenJson,
      final stageJson,
      final int turn,
      final int flags,
      final reactionsJson,
    ]) {
      final tokenId = _decodeId(tokenJson, ids);
      final stage = _byName(SpellDeathStage.values, stageJson);
      final reactions = _decodeAll(
        reactionsJson,
        (one) => _decodeReaction(one, ids),
      );
      if (tokenId == null || stage == null || reactions == null) return null;

      return SpellDeath(
        tokenId: tokenId,
        isDying: flags & 1 != 0,
        hasRisen: flags & 2 != 0,
        stage: stage,
        turn: turn,
        reactions: reactions,
      );
    }
    return null;
  }

  // Only of a spell that has a rule for it, or nobody could tell what it does.
  DeathReaction? _decodeReaction(Object? json, List<String> ids) {
    if (json case [final effectJson, final targetsJson]) {
      final effect = _decodeEffect(effectJson, ids);
      final targetIds = _decodeAll(targetsJson, (id) => _decodeId(id, ids));

      return effect == null ||
              targetIds == null ||
              spellEffectRules[effect.ruleId]?.death == null
          ? null
          : DeathReaction(effect, targetIds: targetIds);
    }
    return null;
  }

  // Dice, modifier, focus bonus and Dexterity, then 1 when the players see only
  // the total.
  List<Object> _encodeRoll(InitiativeRoll roll) => [
    roll.dice,
    roll.modifier,
    roll.focusBonus,
    roll.dexterity,
    if (roll.hidesDetails) 1,
  ];

  // Short as the tokens are: id, round, turn, and the combatants in their order,
  // each with the token, the roll, the turns, the round of the last one, the
  // total set by hand and the flags. The other lists and the one whose turn it is
  // are places in that order, and the turns taken back are by their numbers.
  Map<String, dynamic>? _encodeEncounter(Encounter? encounter) {
    if (encounter == null) return null;

    final ids = [for (final one in encounter.combatants) one.tokenId];

    return {
      'i': encounter.id,
      'r': encounter.round,
      't': encounter.turn,
      if (encounter.currentId case final id?) 'c': ids.indexOf(id),
      'e': [for (final id in encounter.endedIds) ids.indexOf(id)],
      'p': [for (final id in encounter.previousEndedIds) ids.indexOf(id)],
      if (encounter.rewoundTurns.isNotEmpty) 'b': encounter.rewoundTurns,
      'o': [
        for (final one in encounter.combatants)
          [
            one.tokenId,
            _encodeRoll(one.roll),
            one.turns,
            one.startedRound,
            one.setTotal,
            (one.isTieSettled ? 1 : 0) + (one.isOutOfRank ? 2 : 0),
          ],
      ],
    };
  }

  // Short keys, as the whole map has to fit into one message, which PubNub
  // sends as a part of an address: id, kind, source, name, number, cell, Health,
  // whether it has Mana, whether it is on the other side and whether it is a spirit.
  Map<String, dynamic> _encodeToken(BattleMapToken token) => {
    'i': token.id,
    'k': token.kind.name,
    's': token.sourceId,
    'n': token.name,
    if (token.number != 1) 'u': token.number,
    'c': _encodeCell(token.cell),
    'h': ?token.health,
    'm': ?token.maxHealth,
    if (token.hasMana) 'g': 1,
    if (token.isOnOtherSide) 'o': 1,
    if (token.isSpirit) 'p': 1,
  };

  List<int>? _encodeCell(HexCell? cell) =>
      cell == null ? null : [cell.column, cell.row];

  BattleMapActionSent? _decodeActionSent(
    Map<dynamic, dynamic> json,
    String id,
  ) {
    final action = _decodeAction(json['action']);
    final characterId = json['by'];
    final turnId = json['turnId'];
    if (action == null || characterId is! String? || turnId is! String?) {
      return null;
    }

    return BattleMapActionSent(
      id: id,
      action: action,
      by: characterId == null
          ? const BattleMapActor.gameMaster()
          : BattleMapActor.hero(characterId),
      turnId: turnId,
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
    final map = _decodeMap(json);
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
      ('changeHealth', final String tokenId) => switch ((
        json['change'],
        json['spellId'],
      )) {
        (final int change, final String? spellId) => ChangeBattleMapTokenHealth(
          tokenId: tokenId,
          change: change,
          spellId: spellId,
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
      ('setSide', final String tokenId) => switch (_byName(
        BattleMapSide.values,
        json['side'],
      )) {
        final side? => SetBattleMapTokenSide(tokenId: tokenId, side: side),
        null => null,
      },
      ('removeNpc', _) => switch (json['npcId']) {
        final String npcId => RemoveNpcFromBattleMap(npcId),
        _ => null,
      },
      ('clear', _) => const ClearBattleMap(),
      ('putEffects', _) => switch (_decodeAll(
        json['effects'],
        (one) => _decodeEffect(one, const []),
      )) {
        final effects? => PutSpellEffects(effects),
        null => null,
      },
      ('effectRounds', _) => switch ((json['castId'], json['rounds'])) {
        (final String castId, final int rounds) => SetSpellEffectRounds(
          castId: castId,
          rounds: rounds,
          hasUpkeep: json['hasUpkeep'] == true,
        ),
        _ => null,
      },
      ('removeEffects', _) => switch ((json['castId'], json['targetId'])) {
        (final String castId, final String? targetId) => RemoveSpellEffects(
          castId,
          targetId: targetId,
          isOverByItself: json['isOver'] == true,
        ),
        _ => null,
      },
      ('dispel', _) => switch ((
        json['casterId'],
        _decodeAll(json['spells'], _decodeDispelled),
      )) {
        (final String casterId, final spells?) => DispelSpells(
          casterId: casterId,
          spells: spells,
        ),
        _ => null,
      },
      ('resistEffect', _) => switch ((
        json['castId'],
        json['targetId'],
        json['turn'],
      )) {
        (final String castId, final String targetId, final int? turn) =>
          ResistSpellEffect(
            castId: castId,
            targetId: targetId,
            turn: turn,
            hasPassed: json['hasPassed'] == true,
            staysResisted: json['staysResisted'] == true,
            canReroll: json['canReroll'] == true,
          ),
        _ => null,
      },
      ('effectRoll', _) => switch ((
        json['castId'],
        json['targetId'],
        json['turn'],
      )) {
        (final String castId, final String targetId, final int turn) =>
          UseSpellEffectRoll(castId: castId, targetId: targetId, turn: turn),
        _ => null,
      },
      ('fireWard', _) => switch ((json['castId'], json['targetId'])) {
        (final String castId, final String targetId) => FireSpellWard(
          castId,
          targetId: targetId,
          isFired: json['isFired'] == true,
        ),
        _ => null,
      },
      ('useWard', _) => switch ((json['castId'], json['targetId'])) {
        (final String castId, final String targetId) => UseSpellWard(
          castId,
          targetId: targetId,
        ),
        _ => null,
      },
      ('heroDying', final String tokenId) => switch (json['spellId']) {
        final String? spellId => TellHeroDying(tokenId, spellId: spellId),
        _ => null,
      },
      ('heroDead', final String tokenId) => MarkHeroDead(tokenId),
      ('heroRisen', final String tokenId) => TellHeroRisen(tokenId),
      ('settleDeath', _) => switch ((
        json['deathId'],
        json['spiritId'],
        json['spiritName'],
      )) {
        (final String deathId, final String? spiritId, final String? name) =>
          SettleSpellDeath(
            deathId,
            isConfirmed: json['isConfirmed'] == true,
            spirit: spiritId == null || name == null
                ? null
                : (tokenId: spiritId, name: name),
          ),
        _ => null,
      },
      ('useDeath', _) => switch ((
        json['deathId'],
        json['castId'],
        json['nextTargetId'],
      )) {
        (
          final String deathId,
          final String castId,
          final String? nextTargetId,
        ) =>
          UseDeathReaction(
            deathId,
            castId: castId,
            nextTargetId: nextTargetId,
            isDropped: json['isDropped'] == true,
          ),
        _ => null,
      },
      ('putZone', _) => switch (_decodeZone(json['zone'], const [])) {
        final zone? => PutSpellZone(zone),
        null => null,
      },
      ('ignite', _) => switch (json['castId']) {
        final String castId => IgniteSpellZone(castId),
        _ => null,
      },
      ('shieldFromZone', _) => switch ((json['castId'], json['targetId'])) {
        (final String castId, final String targetId) => ShieldFromSpellZone(
          castId,
          targetId: targetId,
        ),
        _ => null,
      },
      ('zoneTest', _) => switch ((json['eventId'], json['rounds'])) {
        (final String eventId, final int? rounds) => SettleSpellZoneTest(
          eventId: eventId,
          hasPassed: json['hasPassed'] == true,
          canReroll: json['canReroll'] == true,
          rounds: rounds,
        ),
        _ => null,
      },
      ('zoneRoll', _) => switch (_decodeAll(json['eventIds'], _asId)) {
        final eventIds? => UseSpellZoneRoll(eventIds),
        null => null,
      },
      ('dismissZoneEvent', _) => switch (json['eventId']) {
        final String eventId => DismissSpellZoneEvent(eventId),
        _ => null,
      },
      ('moveBySpell', _) => _decodeMoveBySpell(json),
      ('initiative', final String tokenId) => switch ((
        json['fightId'],
        _decodeRoll(json['roll']),
      )) {
        (final String encounterId, final roll?) => RollInitiative(
          encounterId: encounterId,
          tokenId: tokenId,
          roll: roll,
          isReroll: json['isReroll'] == true,
        ),
        _ => null,
      },
      ('beginFight', _) => const BeginEncounter(),
      ('endFight', _) => const EndEncounter(),
      ('endTurn', _) => switch (json['turn']) {
        final int turn => EndTurn(turn),
        _ => null,
      },
      ('stepBack', _) => switch (json['turn']) {
        final int turn => StepTurnBack(turn),
        _ => null,
      },
      ('rewind', _) => switch ((json['turn'], _decodeMap(json))) {
        (final int turn, final start?) => RewindTurn(turn, start: start),
        _ => null,
      },
      ('seize', final String tokenId) => SeizeInitiative(tokenId),
      ('setInitiative', final String tokenId) => switch (json['total']) {
        final int total => SetInitiative(tokenId: tokenId, total: total),
        _ => null,
      },
      ('place', final String tokenId) => switch (json['beforeId']) {
        final String? beforeId => PlaceInOrder(
          tokenId: tokenId,
          beforeId: beforeId,
        ),
        _ => null,
      },
      ('settleTie', final String tokenId) => SettleInitiativeTie(tokenId),
      _ => null,
    };
  }

  static DispelledSpell? _decodeDispelled(Object? json) => switch (json) {
    [final String castId] => (castId: castId, targetId: null),
    [final String castId, final String targetId] => (
      castId: castId,
      targetId: targetId,
    ),
    _ => null,
  };

  static String? _asId(Object? json) => json is String ? json : null;

  MoveTokensBySpell? _decodeMoveBySpell(Map<dynamic, dynamic> json) => switch ((
    json['castId'],
    json['spellId'],
    json['casterId'],
    _decodeCell(json['center']),
    _byName(SpellMove.values, json['move']),
    json['meters'],
    _decodeAll(json['targetIds'], _asId),
  )) {
    (
      final String castId,
      final String spellId,
      final String casterId,
      final center?,
      final move?,
      final int meters,
      final targetIds?,
    ) =>
      MoveTokensBySpell(
        castId: castId,
        spellId: spellId,
        casterId: casterId,
        center: center,
        move: move,
        meters: meters,
        targetIds: targetIds,
      ),
    _ => null,
  };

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
          hasMana: json['hasMana'] == true,
          cell: cell,
          number: number,
        ),
      _ => null,
    };
  }

  BattleMapStateSent? _decodeState(Map<dynamic, dynamic> json, String id) {
    final map = _decodeMap(json);
    if (map == null) return null;

    return switch ((json['revision'], json['afterId'], json['emptyId'])) {
      (final int revision, final String? afterId, final String? emptyId) =>
        BattleMapStateSent(
          id: id,
          map: map,
          revision: revision,
          afterId: afterId,
          emptyId: emptyId,
          silentIds: _decodeIds(json['silentIds']).toSet(),
        ),
      _ => null,
    };
  }

  // One token, effect or zone that cannot be read spoils the whole map: a map without it
  // would look right and not be.
  BattleMap? _decodeMap(Map<dynamic, dynamic> json) {
    final tokensJson = json['tokens'];
    final encounterJson = json['fight'];
    if (tokensJson is! List) return null;

    final tokens = <BattleMapToken>[];
    for (final tokenJson in tokensJson) {
      final token = _decodeToken(tokenJson);
      if (token == null) return null;
      tokens.add(token);
    }

    final encounter = _decodeEncounter(encounterJson);
    if (encounter == null && encounterJson != null) return null;

    final ids = [for (final token in tokens) token.id];
    final effects = _decodeAll(
      json['effects'] ?? const <Object>[],
      (one) => _decodeEffect(one, ids),
    );
    final zones = _decodeAll(
      json['zones'] ?? const <Object>[],
      (one) => _decodeZone(one, ids),
    );
    final zoneEvents = _decodeAll(
      json['zoneEvents'] ?? const <Object>[],
      (one) => _decodeZoneEvent(one, ids),
    );
    final deaths = _decodeAll(
      json['deaths'] ?? const <Object>[],
      (one) => _decodeDeath(one, ids),
    );
    if (effects == null ||
        zones == null ||
        zoneEvents == null ||
        deaths == null) {
      return null;
    }

    return BattleMap.ofTokens(
      tokens,
      encounter: encounter,
      effects: effects,
      zones: zones,
      zoneEvents: zoneEvents,
      deaths: deaths,
    );
  }

  Encounter? _decodeEncounter(Object? json) {
    if (json is! Map) return null;

    final id = json['i'];
    final round = json['r'];
    final turn = json['t'];
    final order = json['o'];
    final current = json['c'];
    final rewound = json['b'] ?? const <int>[];
    if (rewound is! List || rewound.any((turn) => turn is! int)) return null;
    if (id is! String || round is! int || turn is! int || order is! List) {
      return null;
    }

    final combatants = [for (final one in order) ?_decodeCombatant(one)];
    final ids = {for (final one in combatants) one.tokenId}.toList();
    if (ids.length != order.length) return null;

    bool isPlace(Object? index) =>
        index is int && index >= 0 && index < ids.length;
    List<String>? idsAt(Object? places) =>
        places is List && places.every(isPlace)
        ? [for (final index in places) ids[index as int]]
        : null;

    final ended = idsAt(json['e']);
    final previousEnded = idsAt(json['p']);
    if (ended == null || previousEnded == null) return null;
    if (current != null && !isPlace(current)) return null;

    return Encounter(
      id: id,
      combatants: combatants,
      round: round,
      turn: turn,
      currentId: current == null ? null : ids[current as int],
      endedIds: ended,
      previousEndedIds: previousEnded,
      rewoundTurns: rewound.cast<int>(),
    );
  }

  Combatant? _decodeCombatant(Object? json) {
    if (json case [
      final String tokenId,
      final rollJson,
      final int turns,
      final int startedRound,
      final int? setTotal,
      final int flags,
    ]) {
      final roll = _decodeRoll(rollJson);

      return roll == null
          ? null
          : Combatant(
              tokenId: tokenId,
              roll: roll,
              setTotal: setTotal,
              isTieSettled: flags & 1 != 0,
              isOutOfRank: flags & 2 != 0,
              turns: turns,
              startedRound: startedRound,
            );
    }
    return null;
  }

  InitiativeRoll? _decodeRoll(Object? json) {
    if (json
        case [
          [final int first, final int second, final int dragon],
          final int modifier,
          final int focusBonus,
          final int dexterity,
          ...final rest,
        ]
        when [first, second, dragon].every((die) => die >= 1 && die <= 6)) {
      return InitiativeRoll(
        dice: [first, second, dragon],
        modifier: modifier,
        focusBonus: focusBonus,
        dexterity: dexterity,
        hidesDetails: rest.isNotEmpty,
      );
    }
    return null;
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
          hasMana: json['g'] == 1,
          isOnOtherSide: json['o'] == 1,
          isSpirit: json['p'] == 1,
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
