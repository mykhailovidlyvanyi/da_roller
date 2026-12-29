//test/models/battle_map/spell_effect_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';

const _gm = BattleMapActor.gameMaster();
const _aria = BattleMapActor.hero('aria');
const _bran = BattleMapActor.hero('bran');

SpellEffect _effect({
  String castId = 'c',
  String spellId = 'haste',
  String casterId = 'aria',
  String targetId = 'bran',
  SpellEffectSpan span = SpellEffectSpan.rounds,
  int? rounds = 1,
  bool hasUpkeep = false,
}) => SpellEffect(
  castId: castId,
  spellId: spellId,
  casterId: casterId,
  targetId: targetId,
  span: span,
  rounds: rounds,
  hasUpkeep: hasUpkeep,
);

extension on BattleMap {
  BattleMap after(List<BattleMapAction> actions, {BattleMapActor by = _gm}) =>
      actions.fold(this, (map, action) => map.apply(action, by: by)!);

  // Ends [turns] turns.
  BattleMap turns(int turns) =>
      [for (var i = 0; i < turns; i++) i]
          .fold(this, (map, _) => map.after([EndTurn(map.encounter!.turn)]));

  int? get left => roundsLeftOf(effects.single);
}

void main() {
  final field = const BattleMap().after([
    for (final id in ['aria', 'bran', 'genlock'])
      AddBattleMapToken(
        tokenId: id,
        kind: id == 'genlock'
            ? BattleMapTokenKind.npc
            : BattleMapTokenKind.hero,
        sourceId: id,
        name: id,
        health: id == 'genlock' ? 10 : null,
        maxHealth: id == 'genlock' ? 10 : null,
      ),
  ]);
  // The turns go: Aria, Bran, the Genlock.
  final fight = field.after([
    for (final (index, id) in ['aria', 'bran', 'genlock'].indexed)
      RollInitiative(
        tokenId: id,
        roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
      ),
    const BeginEncounter(),
  ]);

  test('only the caster and the game master change the effects of a cast', () {
    final put = PutSpellEffects([_effect()]);
    expect(field.apply(put, by: _bran), isNull);
    final map = field.apply(put, by: _aria)!;
    expect(map.effectsOn('bran'), [_effect()]);

    const extend = SetSpellEffectRounds(
      castId: 'c',
      rounds: 4,
      hasUpkeep: false,
    );
    expect(map.apply(extend, by: _bran), isNull);
    expect(map.apply(extend, by: _aria)!.left, 4);
    const end = RemoveSpellEffects('c');
    expect(map.apply(end, by: _bran), isNull);
    expect(map.apply(end, by: _aria)!.effects, isEmpty);
    expect(map.apply(end, by: _gm)!.effects, isEmpty);
  });

  test('a cast on nobody of the map changes nothing', () {
    expect(
      field.apply(PutSpellEffects([_effect(targetId: 'gone')]), by: _gm),
      isNull,
    );
    expect(field.apply(const RemoveSpellEffects('gone'), by: _gm), isNull);
  });

  test('a round ends at the start of the next turn of the caster', () {
    final map = fight.after([
      PutSpellEffects([_effect()]),
    ]);
    expect(map.left, 1);
    expect(map.turns(2).left, 1);
    expect(map.turns(3).effects, isEmpty);
  });

  test('of somebody whose turn comes later too', () {
    final map = fight.turns(1).after([
      PutSpellEffects([_effect(casterId: 'bran', targetId: 'aria')]),
    ]);
    expect(map.turns(2).left, 1);
    expect(map.turns(3).effects, isEmpty);
  });

  test('one with upkeep waits for it for the turn of the caster', () {
    final map = fight.after([
      PutSpellEffects([_effect(hasUpkeep: true)]),
    ]);
    final waiting = map.turns(3);
    expect(waiting.left, 0);
    expect(waiting.turns(3).effects, isEmpty);

    final paid = waiting.after([
      const SetSpellEffectRounds(castId: 'c', rounds: 1, hasUpkeep: true),
    ], by: _aria);
    expect(paid.left, 1);
    expect(paid.turns(2).left, 1);
    expect(paid.turns(3).left, 0);
  });

  test('ends though its caster has left the map or has fallen', () {
    final genlocks = fight.turns(2).after([
      PutSpellEffects([
        _effect(casterId: 'genlock', rounds: 2, hasUpkeep: true),
      ]),
    ]);
    for (final gone in <BattleMapAction>[
      const RemoveBattleMapToken('genlock'),
      const ChangeBattleMapTokenHealth(tokenId: 'genlock', change: -10),
    ]) {
      final map = genlocks.after([gone]);
      expect(map.effects, hasLength(1));
      expect(map.turns(6).effects, isEmpty);
    }
  });

  test('the end of the fight leaves minutes and what has no end', () {
    final map = fight.after([
      PutSpellEffects([
        _effect(castId: 'rounds', spellId: 'a', rounds: 9),
        _effect(
          castId: 'encounter',
          spellId: 'b',
          span: SpellEffectSpan.encounter,
          rounds: null,
        ),
        _effect(
          castId: 'minutes',
          spellId: 'c',
          span: SpellEffectSpan.minutes,
          rounds: 4,
        ),
        _effect(
          castId: 'hours',
          spellId: 'd',
          span: SpellEffectSpan.untilRemoved,
          rounds: null,
        ),
      ]),
    ]);
    final after = map.turns(3).after([const EndEncounter()]);
    expect(after.effects.map((effect) => effect.castId), ['minutes', 'hours']);
    // Nobody counts them now, and a new fight goes on from there.
    expect(after.roundsLeftOf(after.effects.first), isNull);
    expect(after.effects.first.rounds, 3);
  });

  test('a token that leaves takes what is on it along', () {
    final map = field.after([
      PutSpellEffects([_effect(), _effect(targetId: 'aria')]),
      const RemoveBattleMapToken('bran'),
    ]);
    expect(map.effects.single.targetId, 'aria');
  });

  test('one that waits for its upkeep gives way to a new one', () {
    final waiting = fight
        .after([
          PutSpellEffects([
            _effect(hasUpkeep: true),
            _effect(targetId: 'aria', hasUpkeep: true),
          ]),
        ])
        .turns(3);
    for (final casterId in ['aria', 'genlock']) {
      final map = waiting.after([
        PutSpellEffects([_effect(castId: 'new', casterId: casterId)]),
        // Paid for, the old cast goes on where it still is.
        const SetSpellEffectRounds(castId: 'c', rounds: 1, hasUpkeep: true),
      ]);
      expect(
        {for (final effect in map.effects) effect.id},
        {'c aria', 'new bran'},
      );
      expect(map.effects.map(map.roundsLeftOf), everyElement(1));
    }
  });

  // What the tests and the rolls of the turns have come to: a failure, a roll of the
  // caster, and then a failure that may still be rolled again.
  test('the new one starts its turns anew', () {
    ResistSpellEffect fail({bool canReroll = false}) => ResistSpellEffect(
      castId: 'c',
      targetId: 'bran',
      turn: 1,
      hasPassed: false,
      canReroll: canReroll,
    );
    (int, int, int, int, int) turnsIn(BattleMap map) {
      final effect = map.effects.single;
      return (
        effect.putAt,
        effect.triedAt,
        effect.rolledAt,
        effect.rerollAt,
        effect.failures,
      );
    }

    final old = fight
        .after([
          PutSpellEffects([_effect(hasUpkeep: true)]),
        ])
        .turns(1)
        .after([
          fail(),
          const UseSpellEffectRoll(castId: 'c', targetId: 'bran', turn: 1),
          fail(canReroll: true),
        ]);
    expect(turnsIn(old), (0, 1, 1, 1, 1));

    final again = PutSpellEffects([_effect(castId: 'new', hasUpkeep: true)]);
    // It works still.
    expect(old.apply(again, by: _gm), isNull);
    final map = old.turns(2).after([again]);
    expect(map.effects.single.castId, 'new');
    expect(turnsIn(map), (1, 0, 0, 0, 0));
  });

  test('one who has the spell keeps the old one, whoever casts it again', () {
    final map = field.after([
      PutSpellEffects([_effect(castId: 'a', rounds: 2)]),
    ]);
    for (final again in [
      _effect(castId: 'b', rounds: 5),
      _effect(castId: 'g', casterId: 'genlock', rounds: 5),
    ]) {
      expect(map.apply(PutSpellEffects([again]), by: _gm), isNull);
    }

    // Those in the area who do not have it get it.
    final more = map.after([
      PutSpellEffects([
        _effect(castId: 'g', casterId: 'genlock'),
        _effect(castId: 'g', casterId: 'genlock', targetId: 'aria'),
        _effect(castId: 'g', casterId: 'genlock', spellId: 'other'),
      ]),
    ]);
    expect(more.effects, [
      map.effects.single,
      isA<SpellEffect>().having((one) => one.targetId, 'target', 'aria'),
      isA<SpellEffect>().having((one) => one.spellId, 'spell', 'other'),
    ]);
  });
}
