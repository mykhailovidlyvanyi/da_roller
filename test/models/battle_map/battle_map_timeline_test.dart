//test/models/battle_map/battle_map_timeline_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_timeline.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/table/battle_map_event.dart';

const _gm = BattleMapActor.gameMaster();

AddBattleMapToken _add(String id) => AddBattleMapToken(
  tokenId: id,
  kind: BattleMapTokenKind.npc,
  sourceId: 'npc-$id',
  name: id,
  health: 20,
  maxHealth: 20,
);

void main() {
  late BattleMapTimeline timeline;
  var step = 0;

  String? turnId() => BattleMapTimeline.turnOf(timeline.map);
  int? health(String tokenId) => timeline.map.tokenById(tokenId)?.health;

  bool apply(BattleMapAction action, {String? turnId}) {
    step++;
    return timeline.apply(
      BattleMapActionSent(
        id: 'e$step',
        action: action,
        by: _gm,
        turnId: turnId,
      ),
      step,
    );
  }

  void end() => apply(EndTurn(timeline.map.encounter!.turn), turnId: turnId());
  void rewind() => apply(
    RewindTurn(timeline.map.encounter!.turn, start: timeline.turnStart!),
    turnId: turnId(),
  );
  // It is the turn of the Genlock, then of the Ogre.
  setUp(() {
    timeline = BattleMapTimeline();
    for (final (index, id) in ['genlock', 'ogre'].indexed) {
      apply(_add(id));
      apply(
        RollInitiative(
          encounterId: 'fight',
          tokenId: id,
          roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
        ),
      );
    }
    apply(const BeginEncounter());
  });

  group('a change of a turn that was taken back', () {
    late String rewound;

    setUp(() {
      rewound = turnId()!;
      rewind();
      expect(turnId(), isNot(rewound));
    });

    for (final action in [
      const ChangeBattleMapTokenHealth(tokenId: 'ogre', change: -6),
      const SetBattleMapTokenHealth(tokenId: 'ogre', health: 3, maxHealth: 20),
      const MoveBattleMapToken(tokenId: 'ogre', to: HexCell(10, 10)),
      const RemoveBattleMapToken('ogre'),
      _add('archer'),
      const SeizeInitiative('ogre'),
    ]) {
      test('counts for nothing: ${action.runtimeType}', () {
        final before = timeline.map;
        expect(apply(action, turnId: rewound), isFalse);
        expect(timeline.map, before);
        // It could be done in the turn that goes on.
        expect(apply(action, turnId: turnId()), isTrue);
      });
    }

    test('counts when it ends the fight, clears the map or deletes an NPC', () {
      apply(const RemoveNpcFromBattleMap('npc-ogre'), turnId: rewound);
      expect(timeline.map.tokens.map((token) => token.id), ['genlock']);
      apply(const EndEncounter(), turnId: rewound);
      expect(timeline.map.encounter, isNull);
      apply(const ClearBattleMap(), turnId: rewound);
      expect(timeline.map.tokens, isEmpty);
    });
  });

  test('a rewind takes back the steps of its turn alone', () {
    const move = MoveBattleMapToken(tokenId: 'ogre', to: HexCell(10, 10));
    apply(move, turnId: turnId());
    final before = step;
    end();
    apply(
      const ChangeBattleMapTokenHealth(tokenId: 'ogre', change: -5),
      turnId: turnId(),
    );
    final hit = step;
    rewind();
    expect(timeline.isUndone(before), isFalse);
    expect(timeline.isUndone(hit), isTrue);
  });

  test('a rewind does not bring back an NPC deleted after its token left', () {
    apply(const RemoveBattleMapToken('ogre'), turnId: turnId());
    expect(
      apply(const RemoveNpcFromBattleMap('npc-ogre'), turnId: turnId()),
      isTrue,
    );
    rewind();
    expect(timeline.map.tokens.single.id, 'genlock');
  });

  group('a change that comes after its turn', () {
    test('stays when the next turn is taken back', () {
      final late = turnId()!;
      end();
      apply(
        const ChangeBattleMapTokenHealth(tokenId: 'ogre', change: -5),
        turnId: turnId(),
      );
      apply(
        const ChangeBattleMapTokenHealth(tokenId: 'ogre', change: -6),
        turnId: late,
      );
      final lateStep = step;
      apply(
        const MoveBattleMapToken(tokenId: 'genlock', to: HexCell(10, 10)),
        turnId: late,
      );
      expect(health('ogre'), 9);

      rewind();
      expect(health('ogre'), 14);
      expect(timeline.map.tokenById('genlock')!.cell, const HexCell(10, 10));
      expect(timeline.isUndone(lateStep), isFalse);
    });

    test('is of the turn that goes on when it was made in it', () {
      end();
      apply(
        const ChangeBattleMapTokenHealth(tokenId: 'ogre', change: -5),
        turnId: turnId(),
      );
      rewind();
      expect(health('ogre'), 20);
    });

    test('passes the turn when it removes the one who acts', () {
      final late = turnId()!;
      end();
      expect(timeline.map.encounter!.currentId, 'ogre');
      apply(const RemoveBattleMapToken('ogre'), turnId: late);
      expect(timeline.map.encounter!.currentId, 'genlock');
      rewind();
      expect(timeline.map.tokenById('ogre'), isNull);
    });
  });
}
