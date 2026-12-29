//test/models/actions/turn_attacks_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/dice/roll_target.dart';

void main() {
  const genlock = RollTarget(name: 'Genlock', tokenId: 'genlock');
  const ogre = RollTarget(name: 'Ogre', tokenId: 'ogre');

  TurnAttack attack({
    String key = 'sword',
    RollTarget? target = genlock,
    bool? isHit = true,
  }) => TurnAttack(key: key, target: target, isHit: isHit);

  test('every attack has an id of its own', () {
    expect(attack().id, isNot(attack().id));
  });

  test('two hits of a weapon wait for their damage in their order', () {
    final first = attack();
    final second = attack(target: ogre);
    final attacks = TurnAttacks()
      ..add(first)
      ..add(second);

    expect(attacks.currentOf('sword'), first);
    expect(attacks.finish(first), isTrue);
    expect(attacks.finish(first), isFalse);
    expect(attacks.currentOf('sword'), second);
    expect(attacks.finish(second), isTrue);
    expect(attacks.currentOf('sword')!.stage, EffectRollStage.done);
  });

  test('a miss does not take the damage of the hit before it', () {
    final hit = attack();
    final miss = attack(target: ogre, isHit: false);
    final attacks = TurnAttacks()
      ..add(hit)
      ..add(miss);

    expect(attacks.currentOf('sword'), hit);
    expect(attacks.finish(miss), isFalse);
    attacks.finish(hit);
    expect(attacks.currentOf('sword')!.stage, EffectRollStage.failed);
  });

  test('an attack the app cannot judge gives way to the next one', () {
    final second = attack(target: ogre, isHit: null);
    final attacks = TurnAttacks()
      ..add(attack(isHit: null))
      ..add(second);

    expect(attacks.waitingOf('sword'), [second]);
  });

  test('a hit on a target that left the map gives way while it is gone', () {
    final gone = attack();
    final here = attack(target: ogre);
    final attacks = TurnAttacks()
      ..add(gone)
      ..add(here);
    bool isHere(RollTarget target) => target == ogre;

    expect(attacks.currentOf('sword', isTargetHere: isHere), here);
    attacks.finish(here);
    expect(
      attacks.currentOf('sword', isTargetHere: isHere)!.stage,
      EffectRollStage.done,
    );
    // A rewind of the turn brought the target back.
    expect(attacks.currentOf('sword', isTargetHere: (_) => true), gone);
  });

  test('an attack without an answer waits for it over the turns', () {
    final asked = TurnAttack.asked(id: 'a1', key: 'sword', target: genlock);
    final attacks = TurnAttacks()..add(asked);
    expect(attacks.currentOf('sword')!.stage, EffectRollStage.awaited);
    expect(attacks.finish(asked), isFalse);

    // Another attack does not take its place, but its damage goes first.
    final hit = attack(target: ogre);
    attacks.add(hit);
    expect(attacks.currentOf('sword'), hit);

    attacks
      ..endTurn()
      ..settle((_) => null);
    expect(attacks.currentOf('sword'), asked);

    attacks.settle((id) => id == 'a1' ? (isHit: true) : null);
    expect(attacks.waitingOf('sword'), [asked]);
    expect(attacks.finish(asked), isTrue);
  });

  test('an old attack without an answer does not hide how the last one '
      'ended', () {
    final asked = TurnAttack.asked(id: 'a1', key: 'sword', target: genlock);
    final miss = attack(target: ogre, isHit: false);
    final attacks = TurnAttacks()
      ..add(asked)
      ..endTurn()
      ..add(miss);
    expect(attacks.currentOf('sword'), miss);
    expect(attacks.awaitedOf('sword'), [asked]);

    final hit = attack(target: ogre);
    attacks
      ..add(hit)
      ..finish(hit);
    expect(attacks.currentOf('sword'), hit);

    // Of two without an answer the first one goes first.
    attacks.add(TurnAttack.asked(id: 'a2', key: 'sword', target: ogre));
    expect(attacks.currentOf('sword'), asked);

    attacks.settle((id) => id == 'a1' ? (isHit: true) : null);
    expect(attacks.currentOf('sword'), asked);
    expect(attacks.finish(asked), isTrue);
  });

  test('weapons do not mix, and a new turn forgets the attacks', () {
    final sword = attack();
    final attacks = TurnAttacks()
      ..add(sword)
      ..add(attack(key: 'bow', isHit: null));
    expect(attacks.currentOf('sword'), sword);

    attacks.endTurn();
    expect(attacks.finish(sword), isFalse);
    expect(attacks.currentOf('sword'), isNull);
  });
}
