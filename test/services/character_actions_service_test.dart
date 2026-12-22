//test/services/character_actions_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/l10n/action/action_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_description_translations.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/services/action_roll_service.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/character_equipment_service.dart';

void main() {
  MeleeWeapon melee(String name) => CharacterEquipmentService.createMeleeWeapon(
    EquipmentCatalog.meleeWeapons.firstWhere((weapon) => weapon.name == name),
  );

  RangedWeapon ranged(String name) =>
      CharacterEquipmentService.createRangedWeapon(
        EquipmentCatalog.rangedWeapons.firstWhere(
          (weapon) => weapon.name == name,
        ),
      );

  Character character({
    String classId = 'warrior',
    int level = 1,
    MeleeWeapon? mainHand,
    MeleeWeapon? offHand,
    // Drawn unless [isBowInHands] is false.
    RangedWeapon? bow,
    bool isBowInHands = true,
    RangedWeapon? thrownWeapon,
    AmmunitionStack? ammunition,
    Map<String, TalentLevel> talents = const {},
    List<String> spellIds = const [],
    CharacterCombat? combat,
  }) {
    return Character(
      level: level,
      info: CharacterInfo(characterClassId: classId, race: 'human'),
      inventory: CharacterInventory(
        meleeWeapons: [?mainHand, ?offHand],
        rangedWeapons: [?bow, ?thrownWeapon],
        ammunitionStorage: AmmunitionStorage(stacks: [?ammunition]),
      ),
      equipment: CharacterEquipment(
        equippedMeleeWeaponId: mainHand?.id,
        equippedOffHandWeaponId: offHand?.id,
        equippedRangedWeaponId: bow?.id,
        equippedThrownWeaponId: thrownWeapon?.id,
        isBowInHands: bow != null && isBowInHands,
        equippedAmmunitionId: ammunition?.id,
      ),
      talents: [
        for (final MapEntry(key: id, value: level) in talents.entries)
          for (final rank in TalentLevel.values.take(level.index + 1))
            CharacterTalent(
              talentId: id,
              level: rank,
              source: const CharacterTalentSource(
                type: CharacterTalentSourceType.other,
                id: 'test',
              ),
            ),
      ],
      spellIds: spellIds,
      combat: combat,
    );
  }

  GameAction? find(Character character, String id) =>
      CharacterActionsService.actions(character)
          .where((action) => action.id == id)
          .firstOrNull;

  List<String> ids(Character character, ActionCost cost) => [
    for (final action in CharacterActionsService.actions(character))
      if (action.cost == cost) action.id,
  ];

  test('everyone has the basic actions', () {
    final hero = character();

    expect(ids(hero, ActionCost.major), [
      'melee_attack',
      'improvised_attack',
      'all_out_attack',
      'charge',
      'run',
      'defend',
      'heal',
    ]);
    expect(ids(hero, ActionCost.minor), [
      'aim',
      'move',
      'drop_prone',
      'mount',
      'activate',
      'guard_up',
      'stand_firm',
      'press_the_attack',
      'prepare',
      'draw',
    ]);
    expect(ids(hero, ActionCost.free), isEmpty);
    expect(find(hero, 'move')!.distance, 10);
    expect(find(hero, 'charge')!.distance, 5);
    expect(find(hero, 'run')!.distance, 20);
  });

  group('moveAllowance', () {
    (int, int, int)? allowance(CharacterCombat combat) {
      final found = CharacterActionsService.moveAllowance(
        character(combat: combat),
      );
      return found == null ? null : (found.left, found.move, found.run);
    }

    test('is the Speed and a Run, only in an encounter', () {
      expect(allowance(CharacterCombat()), isNull);
      expect(allowance(CharacterCombat(isInEncounter: true)), (0, 10, 20));
    });

    test('has what is left of the last move', () {
      expect(allowance(CharacterCombat(isInEncounter: true, metersLeft: 6)), (
        6,
        10,
        20,
      ));
      expect(
        allowance(CharacterCombat(isInEncounter: true, hasHalfMoveLeft: true)),
        (5, 10, 20),
      );
    });

    test('lets a Move become a Run while the major action is there', () {
      int? runInstead({int majorActionsUsed = 0, bool isProne = false}) =>
          CharacterActionsService.moveAllowance(
            character(
              combat: CharacterCombat(
                isInEncounter: true,
                majorActionsUsed: majorActionsUsed,
                minorActionsUsed: 1,
                isProne: isProne,
                canMoveBecomeRun: true,
              ),
            ),
          )?.runInstead;

      expect(runInstead(), 10);
      expect(runInstead(majorActionsUsed: 1), 0);
      expect(runInstead(isProne: true), 0);
    });

    test('the rest of a half Move is among the metres of the turn', () {
      ({int left, int paid})? meters(CharacterCombat combat) =>
          CharacterActionsService.metersThisTurn(character(combat: combat));

      expect(meters(CharacterCombat(isInEncounter: true)), isNull);
      expect(
        meters(CharacterCombat(isInEncounter: true, hasHalfMoveLeft: true)),
        (left: 5, paid: 5),
      );
      expect(
        meters(
          CharacterCombat(isInEncounter: true, hasHalfMoveLeft: true)
            ..walk(2, const MoveAllowance(left: 5, move: 10, run: 20)),
        ),
        (left: 3, paid: 5),
      );
    });

    test('has only the actions left of the turn', () {
      ({bool move, bool run}) can({
        int major = 0,
        int minor = 0,
        bool canMoveBecomeRun = false,
      }) {
        final found = CharacterActionsService.moveAllowance(
          character(
            combat: CharacterCombat(
              isInEncounter: true,
              majorActionsUsed: major,
              minorActionsUsed: minor,
              canMoveBecomeRun: canMoveBecomeRun,
            ),
          ),
        )!;
        return (move: found.canMove, run: found.canRun);
      }

      expect(can(), (move: true, run: true));
      expect(can(major: 1), (move: true, run: false));
      expect(can(major: 1, minor: 1), (move: false, run: false));
      expect(can(minor: 2), (move: false, run: false));
      // The minor action went on something else: only a Run is left.
      expect(can(minor: 1), (move: false, run: true));
      // A Run gives the minor action of the Move back.
      expect(can(minor: 1, canMoveBecomeRun: true).move, isTrue);
    });

    test('has no Run while prone and nothing while dying', () {
      expect(allowance(CharacterCombat(isInEncounter: true, isProne: true)), (
        0,
        10,
        0,
      ));
      expect(
        allowance(CharacterCombat(isInEncounter: true, currentHealth: 0)),
        (0, 0, 0),
      );
    });
  });

  group('Two-Handed Style', () {
    const rankId = 'talent.two_handed_style.novice';
    const talents = {'two_handed_style': TalentLevel.novice};

    // The actions that remind of moving the target.
    List<String> pushing(Character character) => [
      for (final action in CharacterActionsService.actions(character))
        if (action.attack?.pushDistance != null) action.id,
    ];

    test('every attack with a two-handed melee weapon reminds of the push', () {
      final hero = character(
        level: 15,
        mainHand: melee('Greatsword'),
        talents: talents,
      );

      expect(pushing(hero), [
        'melee_attack',
        'all_out_attack',
        'charge',
        'warrior_quick_strike',
      ]);
      for (final id in pushing(hero)) {
        expect(find(hero, id)!.attack!.pushDistance, 2);
        expect(find(hero, id)!.talentDescriptionIds, [rankId]);
      }
    });

    test('nothing without the talent or the weapon', () {
      final withoutTalent = character(mainHand: melee('Greatsword'));
      final withoutWeapon = character(
        mainHand: melee('Longsword'),
        talents: talents,
      );
      // A two-handed weapon is an improvised one on a horse.
      final mounted = character(
        mainHand: melee('Greatsword'),
        talents: talents,
        combat: CharacterCombat(isMounted: true),
      );

      for (final hero in [withoutTalent, withoutWeapon, mounted]) {
        expect(pushing(hero), isEmpty);
        expect(find(hero, 'melee_attack')!.talentDescriptionIds, isEmpty);
      }
    });
  });

  test('dropping, standing up and mounting take half of the Move', () {
    final hero = character(combat: CharacterCombat(isInEncounter: true));
    expect(find(hero, 'drop_prone')!.distance, 5);
    expect(find(hero, 'mount')!.distance, 5);

    hero.combat.useMove(MovePart.half);
    expect(find(hero, 'move')!.distance, 5);
    expect(find(hero, 'drop_prone')!.distance, 5);

    final prone = character(combat: CharacterCombat(isProne: true));
    expect(find(prone, 'drop_prone'), isNull);
    expect(find(prone, 'stand_up')!.block, isNull);
    expect(find(prone, 'mount')!.block, ActionBlock.prone);
    expect(find(prone, 'run')!.block, ActionBlock.prone);
    expect(find(hero, 'run')!.block, isNull);

    final rider = character(combat: CharacterCombat(isMounted: true));
    expect(find(rider, 'mount'), isNull);
    expect(find(rider, 'dismount')!.block, isNull);
    expect(find(rider, 'drop_prone')!.block, ActionBlock.mounted);
  });

  test('talents take dropping and mounting out of the Move', () {
    final hero = character(
      talents: {
        'riding': TalentLevel.novice,
        'quick_reflexes': TalentLevel.expert,
      },
    );

    for (final id in ['drop_prone', 'mount']) {
      final action = find(hero, id)!;
      expect((action.cost, action.movePart), (ActionCost.free, null));
      expect(action.distance, isNull);
    }
  });

  test('an improvised attack is offered next to another melee one', () {
    final action = find(
      character(mainHand: melee('Longsword'), bow: ranged('Longbow')),
      'improvised_attack',
    )!;

    // Also while the sword is put away.
    expect(action.block, isNull);
    expect(action.attack!.weapon, EquipmentCatalog.improvisedWeapon);
    expect(
      find(character(thrownWeapon: ranged('Javelin')), 'improvised_attack'),
      isNull,
    );
  });

  test('the off-hand attack of a stunt is free and adds all the Strength', () {
    Character hero({RangedWeapon? bow}) => character(
      mainHand: melee('Longsword'),
      offHand: melee('Dagger'),
      bow: bow,
      talents: {'dual_weapon_style': TalentLevel.novice},
    );
    final action = find(hero(), 'off_hand_stunt_attack')!;

    expect(action.cost, ActionCost.free);
    expect(action.block, isNull);
    expect(action.attack!.givesStuntPoints, isFalse);
    expect(action.attack!.halvesDamageAttribute, isFalse);
    expect(
      find(hero(bow: ranged('Longbow')), 'off_hand_stunt_attack')!.block,
      ActionBlock.weaponNotDrawn,
    );
    expect(find(character(), 'off_hand_stunt_attack'), isNull);
  });

  test('talents make actions cheaper', () {
    final hero = character(
      talents: {
        'surgery': TalentLevel.novice,
        'quick_reflexes': TalentLevel.novice,
      },
    );

    expect(find(hero, 'heal')!.cost, ActionCost.minor);
    expect(find(hero, 'prepare')!.cost, ActionCost.free);
  });

  test('the style of the weapon makes reloading faster', () {
    ActionCost reload(String name, [String? styleId]) {
      final weapon = ranged(name);

      return find(
        character(
          bow: weapon.isThrown ? null : weapon,
          thrownWeapon: weapon.isThrown ? weapon : null,
          talents: {?styleId: TalentLevel.expert},
        ),
        'reload',
      )!.cost;
    }

    expect(reload('Longbow'), ActionCost.minor);
    expect(reload('Crossbow'), ActionCost.major);
    expect(reload('Javelin'), ActionCost.minor);
    expect(reload('Longbow', 'archery_style'), ActionCost.free);
    expect(reload('Crossbow', 'archery_style'), ActionCost.minor);
    expect(reload('Javelin', 'thrown_weapon_style'), ActionCost.free);
    expect(reload('Javelin', 'archery_style'), ActionCost.minor);
  });

  test('a bow without a weapon group is still reloaded as a bow', () {
    final bow = RangedWeapon(
      shortRange: 10,
      longRange: 20,
      reload: ReloadAction.minorAction,
      ammunitionType: AmmunitionType.arrows,
    );
    ActionCost reload(String styleId) => find(
      character(bow: bow, talents: {styleId: TalentLevel.expert}),
      'reload',
    )!.cost;

    expect(reload('archery_style'), ActionCost.free);
    expect(reload('thrown_weapon_style'), ActionCost.minor);
  });

  test('class powers come with the level', () {
    expect(find(character(classId: 'rogue'), 'backstab'), isNotNull);
    expect(find(character(classId: 'rogue'), 'rogue_feint'), isNull);
    expect(
      find(character(classId: 'rogue', level: 4), 'rogue_feint')!.cost,
      ActionCost.minor,
    );
    expect(find(character(level: 14), 'warrior_quick_strike'), isNull);
    expect(find(character(level: 15), 'warrior_quick_strike'), isNotNull);
  });

  test('an unloaded weapon cannot attack until it is reloaded', () {
    final javelin = ranged('Javelin');
    final hero = character(thrownWeapon: javelin);

    expect(find(hero, 'ranged_attack')!.block, isNull);
    expect(find(hero, 'reload')!.block, ActionBlock.alreadyLoaded);

    hero.combat.unloadWeapon(javelin.id);
    final attack = find(hero, 'ranged_attack')!;
    expect(attack.block, ActionBlock.notLoaded);
    expect(attack.canRollEffect, isTrue);
    expect(find(hero, 'reload')!.block, isNull);

    hero.combat.reloadWeapon(javelin.id);
    expect(find(hero, 'ranged_attack')!.block, isNull);

    hero.combat
      ..unloadWeapon(javelin.id)
      ..startTurn();
    expect(find(hero, 'ranged_attack')!.block, ActionBlock.notLoaded);
    hero.combat.endEncounter();
    expect(find(hero, 'ranged_attack')!.block, isNull);
  });

  test('a bow without arrows is blocked, its damage roll is not', () {
    final bow = ranged('Longbow');
    final empty = find(character(bow: bow), 'ranged_attack')!;

    expect(empty.block, ActionBlock.noAmmunition);
    expect(empty.canRollEffect, isTrue);

    final loaded = character(
      bow: bow,
      ammunition: AmmunitionStack(
        id: 'arrows',
        ammunition: Ammunition(name: 'Arrow', type: bow.ammunitionType!),
        quantity: 1,
      ),
    );
    expect(find(loaded, 'ranged_attack')!.block, isNull);
  });

  test('a weapon that cannot be used mounted becomes an improvised one', () {
    final hero = character(
      mainHand: melee('Greatsword'),
      combat: CharacterCombat(isMounted: true),
    );

    expect(
      find(hero, 'melee_attack')!.attack!.weapon.id,
      EquipmentCatalog.improvisedWeaponId,
    );
  });

  group('two weapon sets', () {
    Character fighter({required bool isBowInHands}) => character(
      mainHand: melee('Dagger'),
      offHand: melee('Dagger'),
      bow: ranged('Longbow'),
      isBowInHands: isBowInHands,
      talents: {'dual_weapon_style': TalentLevel.master},
    );

    test('with the bow put away its attack waits for it to be drawn', () {
      final hero = fighter(isBowInHands: false);

      expect(find(hero, 'melee_attack')!.block, isNull);
      expect(
        find(hero, 'put_away_ranged_attack')!.block,
        ActionBlock.weaponNotDrawn,
      );
      expect(find(hero, 'draw_bow')!.drawsBow, isTrue);
    });

    test('both sets have the same actions, whichever is in the hands', () {
      final heroes = <String, Character Function(bool isBowInHands)>{
        'a fighter': (isBowInHands) => fighter(isBowInHands: isBowInHands),
        'a thrower': (isBowInHands) => character(
          thrownWeapon: ranged('Javelin'),
          bow: ranged('Crossbow'),
          isBowInHands: isBowInHands,
        ),
        'a rogue': (isBowInHands) => character(
          classId: 'rogue',
          level: 20,
          mainHand: melee('Dagger'),
          bow: ranged('Longbow'),
          isBowInHands: isBowInHands,
        ),
        'a mage': (isBowInHands) => character(
          classId: 'mage',
          level: 20,
          mainHand: melee('Staff'),
          bow: ranged('Crossbow'),
          isBowInHands: isBowInHands,
        ),
      };
      List<String> kinds(Character hero) => [
        for (final action in CharacterActionsService.actions(hero))
          if (action.drawsBow == null)
            '${action.cost.name} ${action.id.replaceFirst('put_away_', '')}',
      ];

      heroes.forEach((name, hero) {
        expect(kinds(hero(true)), kinds(hero(false)), reason: name);
      });
    });

    test('the weapon put away cannot be reloaded', () {
      final bow = ranged('Longbow');
      final javelin = ranged('Javelin');
      final arrows = AmmunitionStack(
        id: 'arrows',
        ammunition: Ammunition(name: 'Arrow', type: bow.ammunitionType!),
        quantity: 1,
      );
      Character hero({required bool isBowInHands}) => character(
        bow: bow,
        thrownWeapon: javelin,
        isBowInHands: isBowInHands,
        ammunition: arrows,
        combat: CharacterCombat(unloadedWeaponIds: {bow.id}),
      );

      // The javelin in the hands is loaded, the bow stays unloaded.
      final thrower = hero(isBowInHands: false);
      expect(
        find(thrower, 'put_away_reload')!.block,
        ActionBlock.weaponNotDrawn,
      );
      expect(find(thrower, 'reload')!.reloads, javelin);
      expect(find(thrower, 'reload')!.block, ActionBlock.alreadyLoaded);
      expect(find(thrower, 'ranged_attack')!.block, isNull);

      final archer = hero(isBowInHands: true);
      expect(find(archer, 'reload')!.reloads, bow);
      expect(find(archer, 'reload')!.block, isNull);
      expect(find(archer, 'ranged_attack')!.block, ActionBlock.notLoaded);
    });

    test('with the bow drawn attacks of both hands are blocked', () {
      final hero = fighter(isBowInHands: true);

      for (final id in [
        'melee_attack',
        'all_out_attack',
        'charge',
        'off_hand_attack',
      ]) {
        expect(find(hero, id)!.block, ActionBlock.weaponNotDrawn, reason: id);
        expect(find(hero, id)!.canRollEffect, isFalse, reason: id);
      }
      expect(find(hero, 'dual_weapon_stance')!.block, ActionBlock.wrongWeapons);
      expect(find(hero, 'put_bow_away')!.drawsBow, isFalse);
    });

    test('a ranged weapon hits as an improvised one in melee', () {
      for (final hero in [
        character(thrownWeapon: ranged('Javelin')),
        character(bow: ranged('Longbow')),
      ]) {
        final attack = find(hero, 'melee_attack')!;

        expect(attack.block, isNull);
        expect(attack.attack!.weapon.id, EquipmentCatalog.improvisedWeaponId);
      }
    });
  });

  test('a fighting style needs its weapons', () {
    const talents = {
      'single_weapon_style': TalentLevel.novice,
      'dual_weapon_style': TalentLevel.master,
    };
    final single = character(talents: talents, mainHand: melee('Dagger'));
    final dual = character(
      talents: talents,
      mainHand: melee('Dagger'),
      offHand: melee('Dagger'),
    );

    expect(find(single, 'single_weapon_stance')!.block, isNull);
    expect(find(single, 'dual_weapon_stance')!.block, ActionBlock.wrongWeapons);
    expect(find(single, 'off_hand_attack')!.block, ActionBlock.wrongWeapons);

    expect(find(dual, 'single_weapon_stance')!.block, ActionBlock.wrongWeapons);
    expect(find(dual, 'dual_weapon_stance')!.block, isNull);
    expect(find(dual, 'off_hand_attack')!.block, isNull);
  });

  test('lists only spells that take a major action', () {
    final hero = character(
      classId: 'mage',
      spellIds: ['lightning', 'heal', 'rock_armor'],
    );

    expect(find(hero, 'spell.lightning'), isNotNull);
    expect(find(hero, 'spell.heal'), isNotNull);
    expect(find(hero, 'spell.rock_armor'), isNull);
  });

  test('a dying character can do nothing', () {
    final actions = CharacterActionsService.actions(
      character(combat: CharacterCombat(currentHealth: 0)),
    );

    expect(
      actions.every(
        (action) => action.block == ActionBlock.dying && !action.canRollEffect,
      ),
      isTrue,
    );
  });

  test('every action has a name and a description in both languages', () {
    final all = [
      character(
        bow: ranged('Longbow'),
        talents: {
          for (final id in [
            'surgery',
            'command',
            'dual_weapon_style',
            'polearm_style',
            'single_weapon_style',
            'archery_style',
            'riding',
            'creation_magic',
            'primal_magic',
            'spirit_magic',
            'quick_reflexes',
          ])
            id: TalentLevel.master,
        },
      ),
      character(bow: ranged('Longbow'), isBowInHands: false),
      character(
        talents: {'riding': TalentLevel.novice},
        combat: CharacterCombat(isMounted: true),
      ),
      character(combat: CharacterCombat(isProne: true)),
    ].expand(CharacterActionsService.actions);

    for (final action in all) {
      for (final language in ['en', 'uk']) {
        final texts = actionTranslations[language]!;
        expect(texts, contains('action.${action.id}.name'));
        expect(
          texts.containsKey('action.${action.id}.description') ||
              action.talentDescriptionIds.isNotEmpty,
          isTrue,
          reason: action.id,
        );
        for (final id in action.talentDescriptionIds) {
          expect(talentDescriptionTranslations[language], contains(id));
        }
      }
    }
    expect(
      actionTranslations['uk']!.keys,
      unorderedEquals(actionTranslations['en']!.keys),
    );
  });

  group('rolls', () {
    final attributes = [
      CharacterAttribute(name: 'STRENGTH', baseValue: 3),
      CharacterAttribute(name: 'DEXTERITY', baseValue: 2),
      CharacterAttribute(name: 'CUNNING', baseValue: 1),
    ];

    DiceRoll attack(ActionAttack attack) => ActionRollService.attackRoll(
      attack: attack,
      attributes: attributes,
      actionName: 'Action',
      attributeLabel: 'Attribute',
      focusLabel: 'Focus',
      weaponBonusLabel: 'Weapon',
    );

    DiceRoll? damage(ActionAttack attack) => ActionRollService.damageRoll(
      attack: attack,
      attributes: attributes,
      actionName: 'Action',
      attributeLabel: 'Attribute',
      weaponBonusLabel: 'Weapon',
    );

    test('an action adds its bonuses and dice to the weapon', () {
      final weapon = melee('Dagger');
      final plain = ActionAttack(weapon: weapon);
      final backstab = ActionAttack(
        weapon: weapon,
        attackBonus: 2,
        extraDamageDice: 1,
      );

      expect(attack(backstab).totalModifier, attack(plain).totalModifier + 2);
      expect(damage(backstab)!.diceCount, damage(plain)!.diceCount + 1);
      expect(damage(backstab)!.totalModifier, damage(plain)!.totalModifier);
    });

    test('an off-hand attack adds half the Strength, rounded down', () {
      final roll = damage(
        ActionAttack(weapon: melee('Dagger'), halvesDamageAttribute: true),
      )!;

      expect(roll.modifier, 1);
    });

    test('Heal is a Cunning test against 11', () {
      final action = find(character(), 'heal')!;
      final roll = ActionRollService.testRoll(
        test: action.test!,
        attributes: attributes,
        attributeLabel: 'Attribute',
        focusLabel: 'Focus',
      );

      expect(roll.targetNumber, 11);
      expect(roll.totalModifier, 1);
    });
  });

  test('the Speed of a stat block sets how far an NPC goes', () {
    final npc = Character();
    npc.combat
      ..setCustomValue(CombatStat.speed, 1)
      ..startEncounter();
    final distances = {
      for (final action in CharacterActionsService.actions(
        npc,
        speedOverride: 14,
      ))
        action.id: action.distance,
    };

    expect(distances['move'], 15);
    expect(distances['run'], 30);
    expect(distances['charge'], 7);
    expect(distances['drop_prone'], 7);

    final allowance = CharacterActionsService.moveAllowance(
      npc,
      speedOverride: 14,
    )!;
    expect((allowance.move, allowance.run), (15, 30));

    // Haste adds to it, as it does to the Speed of a hero.
    npc.combat.addSpell(const ActiveSpell(spellId: 'haste', roundsLeft: 1));
    expect(
      CharacterActionsService.moveAllowance(npc, speedOverride: 14)!.move,
      25,
    );
  });
}
