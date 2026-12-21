//test/services/action_reach_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/action_reach_service.dart';
import 'package:da_roller/services/character_actions_service.dart';

void main() {
  Character hero({String classId = 'warrior', int level = 1}) => Character(
    level: level,
    info: CharacterInfo(characterClassId: classId, race: 'human'),
  );

  GameAction actionOf(Character character, String id) =>
      CharacterActionsService.actions(character)
          .firstWhere((action) => action.id == id);

  List<ReachZone> reachOf(GameAction action, [Character? character]) =>
      ActionReachService.reachOf(action, character ?? hero());

  GameAction attackWith(Weapon weapon) => GameAction(
    id: 'attack',
    cost: ActionCost.major,
    attack: ActionAttack(weapon: weapon),
  );

  test('a melee attack reaches the hexagons next to the hero', () {
    expect(reachOf(attackWith(MeleeWeapon())), [
      const ReachZone(ReachKind.attack, 2),
    ]);
  });

  test('a ranged attack reaches its short and its long range', () {
    final bow = RangedWeapon(
      shortRange: 26,
      longRange: 52,
      reload: ReloadAction.minorAction,
    );

    expect(reachOf(attackWith(bow)), [
      const ReachZone(ReachKind.attack, 26),
      const ReachZone(ReachKind.farAttack, 52),
    ]);
  });

  test('a Charge is not for a foe next to the hero, runs, then strikes', () {
    final character = hero();
    final charge = actionOf(character, 'charge');
    final run = charge.distance!;

    expect(reachOf(charge, character), [
      const ReachZone(ReachKind.forbidden, 2),
      ReachZone(ReachKind.move, run),
      ReachZone(ReachKind.attack, run + 2),
    ]);
  });

  group('Backstab', () {
    test(
      'comes up with a Move, not to a foe next to the start of the turn',
      () {
        final character = hero(classId: 'rogue')..combat.startEncounter();
        final move = actionOf(character, 'move').distance!;

        expect(reachOf(actionOf(character, 'backstab'), character), [
          const ReachZone(ReachKind.forbidden, 2, fromTurnStart: true),
          ReachZone(ReachKind.move, move),
          ReachZone(ReachKind.attack, move + 2),
        ]);
      },
    );

    test('after a Move comes up with what is left of it', () {
      final character = hero(classId: 'rogue')
        ..combat.startEncounter()
        ..combat.metersPaid = 10
        ..combat.metersLeft = 4;

      expect(reachOf(actionOf(character, 'backstab'), character), [
        const ReachZone(ReachKind.forbidden, 2, fromTurnStart: true),
        const ReachZone(ReachKind.move, 4),
        const ReachZone(ReachKind.attack, 6),
      ]);
    });

    test('with the whole Move walked only strikes', () {
      final character = hero(classId: 'rogue')
        ..combat.startEncounter()
        ..combat.metersPaid = 10
        ..combat.metersLeft = 0;

      expect(reachOf(actionOf(character, 'backstab'), character), [
        const ReachZone(ReachKind.forbidden, 2, fromTurnStart: true),
        const ReachZone(ReachKind.attack, 2),
      ]);
    });

    test('counts the foes next to the hero now out of an encounter', () {
      final character = hero(classId: 'rogue');

      expect(
        reachOf(actionOf(character, 'backstab'), character).first,
        const ReachZone(ReachKind.forbidden, 2),
      );
    });

    test('with Feint reaches a foe next to the hero too', () {
      final character = hero(classId: 'rogue', level: 4);

      expect(
        reachOf(
          actionOf(character, 'backstab'),
          character,
        ).map((zone) => zone.kind),
        isNot(contains(ReachKind.forbidden)),
      );
    });
  });

  test('a Move reaches as far as it goes', () {
    expect(
      reachOf(
        const GameAction(id: 'move', cost: ActionCost.minor, distance: 10),
      ),
      [const ReachZone(ReachKind.move, 10)],
    );
  });

  test('an action that goes nowhere reaches nothing', () {
    expect(
      reachOf(const GameAction(id: 'guard_up', cost: ActionCost.minor)),
      isEmpty,
    );
  });
}
