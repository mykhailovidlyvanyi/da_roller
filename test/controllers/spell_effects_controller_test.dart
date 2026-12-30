//test/controllers/spell_effects_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/services/stunt_cost_service.dart';
import 'package:da_roller/services/target_stats_service.dart';

import '../helpers/spell_devices.dart';
import '../repositories/fake_battle_map_table.dart';

// Spells of Aria, of Bran of another device, and of the Genlocks of the game master
// on each other. The turns go: Aria, Bran, the two Genlocks.
void main() {
  late FakeBattleMapTable maps;
  late SpellBus events;
  late SpellDevice gm;
  late SpellDevice aria;
  late SpellDevice bran;

  final sword = CharacterEquipmentService.createMeleeWeapon(
    EquipmentCatalog.meleeWeapons.firstWhere((w) => w.name == 'Shortsword'),
  );

  setUp(() async {
    maps = FakeBattleMapTable();
    events = SpellBus();
    gm = SpellDevice();
    aria = SpellDevice(hero: spellHero('Aria'));
    bran = SpellDevice(hero: spellHero('Bran'));
    await gm.sit(maps, events, 'gm');
    await aria.sit(maps, events, 'aria');
    await bran.sit(maps, events, 'bran');
    await pumpEventQueue();
  });
  tearDown(() {
    for (final device in [gm, aria, bran]) {
      device.dispose();
    }
  });

  void place(String id, int index) {
    final isNpc = id.startsWith('g');
    gm.map
      ..perform(
        AddBattleMapToken(
          tokenId: id,
          kind: isNpc ? BattleMapTokenKind.npc : BattleMapTokenKind.hero,
          sourceId: isNpc ? 'genlock-npc' : id,
          name: isNpc ? 'Genlock' : id,
          health: isNpc ? 40 : null,
          maxHealth: isNpc ? 40 : null,
        ),
        by: gameMaster,
      )
      ..perform(
        MoveBattleMapToken(tokenId: id, to: HexCell(8 + index, 8)),
        by: gameMaster,
      );
  }

  Future<void> meet({bool fights = true}) async {
    const ids = ['aria', 'bran', 'g1', 'g2'];
    for (final (index, id) in ids.indexed) {
      place(id, index);
      if (!fights) continue;
      gm.map.perform(
        RollInitiative(
          tokenId: id,
          roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
        ),
        by: gameMaster,
      );
    }
    if (fights) gm.map.perform(const BeginEncounter(), by: gameMaster);
    await pumpEventQueue();
  }

  SpellDevice ownerOf(String id) => switch (id) {
    'aria' => aria,
    'bran' => bran,
    _ => gm,
  };
  Character sheet(String id) => ownerOf(id).sheet(id);

  // [of] every one of [ids] on the device that has the sheet.
  void expectEach(
    List<String> ids,
    Object? Function(Character) of,
    Object? is_,
  ) {
    for (final id in ids) {
      expect(of(sheet(id)), is_, reason: id);
    }
  }

  // Ends turns until it is the one of Aria again, or [turns] of them.
  Future<void> next([int turns = 1]) async {
    for (var turn = 0; turn < turns; turn++) {
      gm.next();
      await pumpEventQueue();
    }
  }

  const round = 4;

  Future<void> answer(String id, {required bool passes}) async {
    await pumpEventQueue();
    ownerOf(id).answer(id, passes: passes);
    await pumpEventQueue();
  }

  int defence(Character one) => CharacterStatusService.defence(one);
  int armor(Character one) => CharacterStatusService.armor(one);
  int speed(Character one) =>
      CharacterActionsService.actions(one)
          .firstWhere((action) => action.id == 'move')
          .distance!;
  int attribute(Character one, String name) =>
      one.attributes.firstWhere((attribute) => attribute.name == name).value;
  int strength(Character one) => attribute(one, 'STRENGTH');
  SpellRestriction restriction(Character one) =>
      ActiveSpellService.spellsInEffect(one)
          .map((spell) => spell.modifiers.restriction)
          .followedBy([SpellRestriction.none])
          .first;

  const test_ = DiceRoll(type: DiceRollType.attribute, diceCount: 3);
  int onTests(Character one) => ActiveSpellService.applyTo(
    test_,
    character: one,
    nameOf: (spell) => spell.id,
  ).totalModifier;
  int againstSpells(Character one) => ActiveSpellService.withTestEffects(
    test_,
    character: one,
    nameOf: (spell) => spell.id,
    isAgainstSpellpower: true,
  ).totalModifier;

  // The damage of a sword that has none of its own.
  DiceRoll swing(Character one) => ActiveSpellService.applyTo(
    DiceRoll(
      type: DiceRollType.damage,
      diceCount: 1,
      subject: DamageRollSubject(weaponName: sword.name, weapon: sword),
    ),
    character: one,
    nameOf: (spell) => spell.id,
  );
  (int dice, int modifier, int piercing) blow(Character one) {
    final roll = swing(one);
    return (roll.diceCount, roll.totalModifier, roll.penetratingBonus);
  }

  bool isProne(Character one) => one.combat.isProne;
  int health(Character one) => one.combat.currentHealth;
  int stuntPoints(Character one) =>
      ActiveSpellService.spellsInEffect(one).total((m) => m.stuntPoints);

  // Every device has the same effects.
  void expectSameEverywhere() {
    expect(aria.map.map.effects, unorderedEquals(gm.map.map.effects));
    expect(bran.map.map.effects, unorderedEquals(gm.map.map.effects));
  }

  // One side of an opposed test rolls [die] on every die.
  Future<void> oppose(String id, TestSide side, int die) async {
    final tests = ownerOf(id).tests;
    tests.submitRoll(
      tests.involving(id).last.id,
      side,
      TestRoll(
        record: RollRecord(
          characterId: id,
          characterName: id,
          origin: RollOrigin.local,
          diceResults: [die, die, die],
          totalModifier: 0,
        ),
        attributeValue: 0,
      ),
    );
    await pumpEventQueue();
  }

  const others = ['bran', 'g1'];
  const everyone = ['aria', 'bran', 'g1', 'g2'];

  group('Levitate', () {
    setUp(meet);

    for (final (casterId, holderId) in [('aria', 'g1'), ('g1', 'bran')]) {
      Future<void> levitate() async {
        ownerOf(casterId).cast(casterId, 'levitate', on: holderId);
        await pumpEventQueue();
        expect(sheet(casterId).combat.spells.single.spellId, 'levitate');
      }

      test(
        'of $casterId is over once the holder wins the opposed test',
        () async {
          await levitate();
          await oppose(holderId, TestSide.target, 5);
          expect(sheet(casterId).combat.spells, hasLength(1));

          await oppose(casterId, TestSide.initiator, 2);
          expect(sheet(casterId).combat.spells, isEmpty);
        },
      );

      test('of $casterId goes on when they win it', () async {
        await levitate();
        await oppose(casterId, TestSide.initiator, 5);
        await oppose(holderId, TestSide.target, 2);
        expect(sheet(casterId).combat.spells, hasLength(1));
      });
    }
  });

  group('spells that help', () {
    setUp(meet);

    test(
      'Haste: Speed, Lightning Attack for 2 SP, while it is paid for',
      () async {
        final before = speed(sheet('bran'));
        aria.cast('aria', 'haste', on: 'bran');
        gm.cast('g1', 'haste', on: 'g2');
        await pumpEventQueue();

        expectEach(['bran', 'g2'], speed, before + 10);
        expectEach(['aria', 'g1'], speed, before);
        final lightning = combatStunts.firstWhere(
          (stunt) => stunt.id == 'lightning_attack',
        );
        for (final id in ['bran', 'g2']) {
          final action = CharacterActionsService.actions(sheet(id))
              .firstWhere((action) => action.id == 'lightning_attack');
          expect(action.attack!.givesStuntPoints, isFalse);
          expect(lightning.id, action.id);
          expect(
            ActiveSpellService.spellsInEffect(sheet(id))
                .single
                .modifiers
                .lightningAttackCost,
            2,
          );
        }

        await next(round);
        // It waits for the Mana of Aria.
        expect(speed(sheet('bran')), before);
        final record = aria.records('aria').single;
        expect(record.needsUpkeep, isTrue);
        aria.change('aria', (one) => one.combat.extendSpell(record));
        await pumpEventQueue();
        expect(speed(sheet('bran')), before + 10);
        expect(sheet('aria').combat.currentMana, 50);
        expectSameEverywhere();

        await next(round * 2);
        expect(speed(sheet('bran')), before);
        expect(gm.map.map.effectsOn('bran'), isEmpty);
        expect(aria.records('aria'), isEmpty);
      },
    );

    test('Heroic Aura: +2 Defence until the end of the fight', () async {
      final before = defence(sheet('bran'));
      aria.cast('aria', 'heroic_aura', on: 'bran');
      gm.cast('g1', 'heroic_aura', on: 'g1');
      await next(round * 3);
      expectEach(others, defence, before + 2);

      gm.map.perform(const EndEncounter(), by: gameMaster);
      await pumpEventQueue();
      expectEach(others, defence, before);
    });

    test('Heroic Defense: +5 Defence and +2 armour for half Magic', () async {
      final before = (defence(sheet('bran')), armor(sheet('bran')));
      aria.cast('aria', 'heroic_defense', on: 'bran');
      gm.cast('g1', 'heroic_defense', on: 'g1');
      await next(round);
      expectEach(others, defence, before.$1 + 5);
      expectEach(others, armor, before.$2 + 2);

      await next(round);
      expect(defence(sheet('bran')), before.$1);
      expect(armor(sheet('bran')), before.$2);
      expect(aria.records('aria').single.upkeep, 4);
    });

    test('Frost Weapons: 2 more damage, which alone pierces armour', () async {
      aria.cast('aria', 'frost_weapons', alsoOn: ['bran']);
      gm.cast('g1', 'frost_weapons');
      await pumpEventQueue();

      expectEach(['aria', 'bran', 'g1', 'g2'], blow, (1, 2, 2));
      const armored = TargetStats(
        defence: 10,
        meleeDefence: 10,
        armor: 5,
        penetratingArmor: 0,
      );
      expect(armored.healthLost(3 + 2, penetrating: 2), 2);
      expect(armored.healthLost(8 + 2, penetrating: 2), 5);

      // A minute.
      await next(round * 4 - 1);
      expect(blow(sheet('bran')), (1, 2, 2));
      await next();
      expect(blow(sheet('bran')), (1, 0, 0));
    });

    test('Flaming Weapons: 1d6 more', () async {
      aria.cast('aria', 'flaming_weapons', alsoOn: ['bran']);
      gm.cast('g1', 'flaming_weapons');
      await pumpEventQueue();
      expectEach(everyone, blow, (2, 0, 0));
    });

    test(
      'Telekinetic Weapons: Magic of the caster, cheaper Pierce Armor',
      () async {
        aria.cast('aria', 'telekinetic_weapons', alsoOn: ['bran']);
        gm.cast('g1', 'telekinetic_weapons');
        await pumpEventQueue();
        expectEach(everyone, blow, (1, 4, 0));
        expectEach(
          everyone,
          (one) =>
              ActiveSpellService.spellsInEffect(one)
                  .total((m) => m.pierceArmorDiscount),
          1,
        );
        // The numbers are those of the cast.
        aria.hero = aria.hero!.copyWith(attributes: spellAttributes(magic: 1));
        await next();
        expect(blow(sheet('bran')), (1, 4, 0));
      },
    );

    test(
      'Elemental Mastery: primal damage, also of the weapons of others',
      () async {
        aria.cast('aria', 'frost_weapons', alsoOn: ['bran']);
        await pumpEventQueue();
        final cast = aria.cast('aria', 'elemental_mastery');
        await pumpEventQueue();

        expect(blow(sheet('bran')), (1, 4, 4));
        expect(blow(sheet('aria')), (1, 4, 4));
        DiceRoll flame(String id) => ActiveSpellService.applyTo(
          const DiceRoll(
            type: DiceRollType.damage,
            diceCount: 1,
            subject: SpellEffectRollSubject(
              spellId: 'flame_blast',
              isHealing: false,
            ),
          ),
          character: sheet(id),
          nameOf: (spell) => spell.id,
        );
        expect(flame('aria').totalModifier, 2);
        expect(flame('bran').totalModifier, 0);

        aria.change(
          'aria',
          (one) => one.combat.removeSpell(
            one.combat.spells.firstWhere((spell) => spell.castId == cast),
          ),
        );
        await pumpEventQueue();
        expect(blow(sheet('bran')), (1, 2, 2));
      },
    );

    test('Heroic Offense: +1 Strength until the end of the fight', () async {
      final before = strength(sheet('bran'));
      aria.cast('aria', 'heroic_offense', on: 'bran');
      gm.cast('g1', 'heroic_offense', on: 'g1');
      await next(round);
      expectEach(others, strength, before + 1);
      // What is kept for longer does not get it.
      expect(
        strength(ActiveSpellService.withoutAttributeEffects(sheet('bran'))),
        before,
      );
      expect(strength(gm.npcs.npcs.single.character), before);

      gm.map.perform(const EndEncounter(), by: gameMaster);
      await pumpEventQueue();
      expectEach(others, strength, before);
    });

    test(
      'every spell is an entry of its own in the attribute, and one spell of '
      'two mages is one',
      () async {
        List<AttributeEffect> effects() =>
            sheet('bran').attributes
                .firstWhere((attribute) => attribute.name == 'STRENGTH')
                .effects;
        aria.cast('aria', 'heroic_offense', on: 'bran');
        gm.cast('g1', 'heroic_offense', on: 'bran');
        gm.cast('g1', 'weakness', on: 'bran');
        await answer('bran', passes: false);
        expect(
          effects(),
          unorderedEquals([
            (spellId: 'heroic_offense', value: 1),
            (spellId: 'weakness', value: -1),
          ]),
        );

        gm.map.perform(const EndEncounter(), by: gameMaster);
        await pumpEventQueue();
        expect(effects(), isEmpty);
      },
    );

    test('Anti-Magic Ward: +5 on tests against spellpower only', () async {
      aria.cast('aria', 'anti_magic_ward', on: 'bran');
      gm.cast('g1', 'anti_magic_ward', on: 'g1');
      await pumpEventQueue();
      expectEach(others, onTests, 0);
      expectEach(others, againstSpells, 5);
      expect(againstSpells(sheet('aria')), 0);
    });

    test(
      'Invigorate: 1 SP for the allies near the caster at the moment',
      () async {
        aria.cast('aria', 'invigorate');
        gm.cast('g1', 'invigorate');
        await pumpEventQueue();
        expectEach(everyone, stuntPoints, 1);

        // 12 metres away.
        gm.map.perform(
          const MoveBattleMapToken(tokenId: 'bran', to: HexCell(14, 8)),
          by: gameMaster,
        );
        await pumpEventQueue();
        expect(stuntPoints(sheet('bran')), 0);
        expect(stuntPoints(sheet('aria')), 1);
        expect(aria.records('aria').single.upkeep, 1);
      },
    );

    test('Force Field: no damage, no moving and no attacks', () async {
      aria.cast('aria', 'force_field', on: 'bran');
      gm.cast('g1', 'force_field', on: 'g1', step: 1);
      await pumpEventQueue();
      expectEach(others, restriction, SpellRestriction.noMoveOrAttack);
      expectEach(
        others,
        (one) => CharacterActionsService.moveAllowance(one)!.move,
        0,
      );

      for (final id in others) {
        aria.tests.dealDamage(
          target: targetOf(aria.token(id)),
          damage: 9,
          isPenetrating: true,
        );
      }
      await pumpEventQueue();
      expectEach(others, health, 40);

      // A round for Bran, and one more that the Genlock has paid for.
      await next(round);
      expect(restriction(sheet('bran')), SpellRestriction.none);
      expect(restriction(sheet('g1')), SpellRestriction.noMoveOrAttack);
      aria.tests.dealDamage(
        target: targetOf(aria.token('bran')),
        damage: 9,
        isPenetrating: true,
      );
      await pumpEventQueue();
      expect(health(sheet('bran')), 31);
    });
  });

  group('attacks', () {
    setUp(meet);

    test('Daze: -1 on tests, and no actions for those who fail', () async {
      aria.cast('aria', 'daze', on: 'bran', alsoOn: ['g1', 'g2']);
      await answer('bran', passes: false);
      await answer('g1', passes: false);
      await answer('g2', passes: true);
      expectEach(['bran', 'g1', 'g2'], onTests, -1);
      expectEach(others, restriction, SpellRestriction.noActions);
      expect(restriction(sheet('g2')), SpellRestriction.none);

      await next(round - 1);
      expectEach(others, onTests, -1);
      await next();
      expectEach(['bran', 'g1', 'g2'], onTests, 0);
      expectEach(others, restriction, SpellRestriction.none);
    });

    test('Weakness: Strength, Dexterity and Speed, or Speed alone', () async {
      int dexterity(Character one) => attribute(one, 'DEXTERITY');
      final before = (
        strength(sheet('bran')),
        dexterity(sheet('bran')),
        speed(sheet('bran')),
        defence(sheet('bran')),
      );
      aria.cast('aria', 'weakness', on: 'bran', dragonDie: 2);
      await answer('bran', passes: false);
      aria.cast('aria', 'weakness', on: 'g1', dragonDie: 2);
      await answer('g1', passes: true);

      expect(strength(sheet('bran')), before.$1 - 1);
      expect(dexterity(sheet('bran')), before.$2 - 1);
      // The Speed of the lower Dexterity too.
      expect(speed(sheet('bran')), before.$3 - 6);
      expect(defence(sheet('bran')), before.$4 - 1);
      expect(strength(sheet('g1')), before.$1);
      expect(speed(sheet('g1')), before.$3 - 5);

      await next(round);
      expect(strength(sheet('bran')), before.$1 - 1);
      await next(round);
      expectEach(others, strength, before.$1);
      expectEach(others, speed, before.$3);
    });

    test('Vulnerability Hex: Defence and tests, or Defence alone', () async {
      final before = defence(sheet('bran'));
      aria.cast('aria', 'vulnerability_hex', on: 'bran');
      await answer('bran', passes: false);
      aria.cast('aria', 'vulnerability_hex', on: 'g1');
      await answer('g1', passes: true);
      expectEach(others, defence, before - 1);
      expect(againstSpells(sheet('bran')), -2);
      expect(againstSpells(sheet('g1')), 0);

      // One for a character, whoever has cast it.
      gm.cast('g2', 'vulnerability_hex', on: 'bran');
      await answer('bran', passes: false);
      await next(round);
      expect(defence(sheet('bran')), before - 1);
      expect(againstSpells(sheet('bran')), -2);
    });

    // The main target is told apart wherever it stands among the others.
    void hex({String main = 'bran'}) => aria.cast(
      'aria',
      'affliction_hex',
      alsoOn: ['g1', main, 'g2'],
      main: main,
    );

    test('Affliction Hex on those who fail with its main target', () async {
      hex();
      await answer('g1', passes: true);
      // Whether it holds is up to the main target.
      expect(gm.map.map.effects, isEmpty);
      await answer('bran', passes: false);
      await answer('g2', passes: false);
      expectEach(['bran', 'g2'], againstSpells, -2);
      expect(againstSpells(sheet('g1')), 0);
    });

    test('Affliction Hex: the main target who passes frees the rest', () async {
      hex();
      await answer('g1', passes: false);
      await answer('bran', passes: true);
      expect(againstSpells(sheet('bran')), -1);
      expectEach(['g1', 'g2'], againstSpells, 0);
      expect(gm.tests.involving('g2'), isEmpty);
    });

    test('Affliction Hex with the mage as its main target', () async {
      hex(main: 'aria');
      await answer('g1', passes: false);
      expect(againstSpells(sheet('g1')), 0);
      await answer('aria', passes: false);
      expectEach(['aria', 'g1'], againstSpells, -2);
    });

    test('Cone of Cold: Speed for half Magic rounds', () async {
      final before = speed(sheet('bran'));
      aria.cast('aria', 'cone_of_cold', alsoOn: others);
      await answer('bran', passes: false);
      await answer('g1', passes: true);
      expect(speed(sheet('bran')), before - 10);
      expect(speed(sheet('g1')), before - 5);
      await next(round * 2 - 1);
      expect(speed(sheet('bran')), before - 10);
      await next();
      expectEach(others, speed, before);
    });

    test('Mind Blast: all fall, and who fails has no major action', () async {
      for (final id in others) {
        ownerOf(id).change(
          id,
          (one) => one.combat.addEffect(
            const CombatEffect(CombatEffectKind.prepare),
          ),
        );
      }
      aria.cast('aria', 'mind_blast', alsoOn: others);
      await pumpEventQueue();
      expectEach(others, isProne, isTrue);
      expectEach(others, (one) => one.combat.effects, isEmpty);

      await answer('bran', passes: false);
      await answer('g1', passes: true);
      expect(restriction(sheet('bran')), SpellRestriction.noMajorAction);
      expect(restriction(sheet('g1')), SpellRestriction.none);
      final allowance = CharacterActionsService.moveAllowance(sheet('bran'))!;
      expect((allowance.canRun, allowance.canMove), (false, true));

      await next(round);
      expect(restriction(sheet('bran')), SpellRestriction.none);
      expectEach(others, isProne, isTrue);
    });

    for (final spellId in ['fireball', 'stonefist']) {
      test('$spellId knocks down those who fail', () async {
        final isArea = findSpellById(spellId)!.area != null;
        if (isArea) {
          aria.cast('aria', spellId, alsoOn: ['bran', 'g1', 'g2']);
        } else {
          for (final id in ['bran', 'g1', 'g2']) {
            aria.cast('aria', spellId, on: id);
          }
        }
        await pumpEventQueue();
        expectEach(['bran', 'g1', 'g2'], isProne, isFalse);
        await answer('bran', passes: false);
        await answer('g1', passes: false);
        await answer('g2', passes: true);
        expectEach(others, isProne, isTrue);
        expect(isProne(sheet('g2')), isFalse);
        expect(gm.map.map.effects, isEmpty);
      });
    }

    test('Fist of the Maker knocks everybody down', () async {
      aria.cast('aria', 'fist_of_the_maker', alsoOn: others);
      await pumpEventQueue();
      expectEach(others, isProne, isTrue);
      await answer('bran', passes: true);
      expect(isProne(sheet('bran')), isTrue);
    });

    test('of an NPC works on heroes', () async {
      await next(2);
      gm.cast('g1', 'daze', on: 'aria', alsoOn: ['bran']);
      gm.cast('g1', 'mind_blast', alsoOn: ['aria']);
      await answer('bran', passes: false);
      expect(onTests(sheet('bran')), -1);
      expect(isProne(sheet('aria')), isTrue);
      await next(round);
      expect(onTests(sheet('bran')), 0);
    });
  });

  group('one spell of two casters', () {
    setUp(meet);

    test('leaves the first as it is, though the other is stronger', () async {
      aria.cast('aria', 'telekinetic_weapons', alsoOn: ['aria']);
      await pumpEventQueue();
      final first = gm.map.map.effects.single;
      bran.hero = bran.hero!.copyWith(attributes: spellAttributes(magic: 6));
      bran.cast('bran', 'telekinetic_weapons', alsoOn: ['aria', 'g1']);
      await pumpEventQueue();
      expect(blow(sheet('aria')), (1, 4, 0));
      expectEach(['bran', 'g1'], blow, (1, 6, 0));
      expect(gm.map.map.effects, contains(first));

      // The end of the first does not bring the other one on its target.
      aria.change(
        'aria',
        (one) => one.combat.removeSpell(one.combat.spells.single),
      );
      await pumpEventQueue();
      expect(blow(sheet('aria')), isNot((1, 6, 0)));
      expectSameEverywhere();
    });

    test('cast at the same time leaves one, and one record of it', () async {
      final before = defence(sheet('bran'));
      aria.cast('aria', 'heroic_aura', on: 'bran');
      gm.cast('g1', 'heroic_aura', on: 'bran');
      await pumpEventQueue();
      expect(defence(sheet('bran')), before + 2);
      expect(gm.map.map.effects, hasLength(1));
      expect([...aria.records('aria'), ...gm.records('g1')], hasLength(1));
      expectSameEverywhere();
    });

    test('of auras over each other counts once', () async {
      int stunts(Character one) =>
          ActiveSpellService.spellsInEffect(one).total((m) => m.stuntPoints);
      aria.cast('aria', 'invigorate');
      bran.cast('bran', 'invigorate');
      await pumpEventQueue();
      expect(gm.map.map.effects, hasLength(2));
      expectEach(['aria', 'bran'], stunts, 1);
    });

    test('of the same caster leaves the first on its target', () async {
      aria.cast('aria', 'heroic_aura', on: 'bran');
      await pumpEventQueue();
      final record = aria.records('aria').single.castId;
      final before = defence(sheet('bran'));
      aria.cast('aria', 'heroic_aura', on: 'bran');
      await pumpEventQueue();
      expect(defence(sheet('bran')), before);
      expect(gm.map.map.effects.single.castId, record);
      expect(aria.records('aria').single.castId, record);

      aria.cast('aria', 'heroic_aura', on: 'g1');
      await pumpEventQueue();
      expect(gm.map.map.effects, hasLength(2));
      expect(aria.records('aria'), hasLength(2));
    });

    test('takes the place of one that waits for its upkeep', () async {
      final fast = speed(sheet('bran')) + 10;
      final first = aria.cast('aria', 'haste', on: 'bran');
      await next(round);
      expect(speed(sheet('bran')), fast - 10);

      Future<void> castAgain() async {
        aria.change('aria', (one) => one.combat.spendMana(10));
        final second = aria.cast('aria', 'haste', on: 'bran');
        await pumpEventQueue();
        expect(speed(sheet('bran')), fast);
        expect(gm.map.map.effects.single.castId, second);
        expect(aria.records('aria').single.castId, second);
        expect(aria.hero!.combat.currentMana, 50);
        expectSameEverywhere();
      }

      await castAgain();
      gm.rewind();
      await pumpEventQueue();
      expect(speed(sheet('bran')), fast - 10);
      expect(gm.map.map.effects.single.castId, first);
      expect(aria.records('aria').single.castId, first);
      expect(aria.records('aria').single.needsUpkeep, isTrue);
      expect(aria.hero!.combat.currentMana, 60);
      expectSameEverywhere();

      await castAgain();
      await next();
      expect(speed(sheet('bran')), fast);
      expectSameEverywhere();
    });

    test('of another caster takes it too, and only there', () async {
      final fast = speed(sheet('g2')) + 10;
      final old = aria.cast('aria', 'haste', on: 'bran', alsoOn: ['g2']);
      await next(round);
      gm.cast('g1', 'haste', on: 'bran');
      await pumpEventQueue();
      expect(aria.records('aria').single.needsUpkeep, isTrue);
      expect(speed(sheet('g2')), fast - 10);

      // The upkeep of the old cast does not bring it back on Bran.
      aria.change(
        'aria',
        (one) => one.combat.extendSpell(one.combat.spells.single),
      );
      await pumpEventQueue();
      expect(speed(sheet('g2')), fast);
      expect(gm.map.map.effectsOn('bran').single.casterId, 'g1');
      expect(gm.map.map.effectsOn('g2').single.castId, old);
      expect(aria.records('aria').single.castId, old);
      expectSameEverywhere();
    });

    test('at once with a paid upkeep leaves one', () async {
      aria.cast('aria', 'haste', on: 'bran');
      await next(round);
      aria.change(
        'aria',
        (one) => one.combat.extendSpell(one.combat.spells.single),
      );
      gm.cast('g1', 'haste', on: 'bran');
      await pumpEventQueue();
      expect(gm.map.map.effects, hasLength(1));
      expect([...aria.records('aria'), ...gm.records('g1')], hasLength(1));
      expectSameEverywhere();
    });

    test('still knocks down those who have it', () async {
      aria.cast('aria', 'mind_blast', alsoOn: ['bran']);
      await answer('bran', passes: false);
      final first = gm.map.map.effects.single;
      bran.change('bran', (one) => one.combat.isProne = false);

      gm.cast('g1', 'mind_blast', alsoOn: ['bran']);
      await answer('bran', passes: false);
      expect(isProne(sheet('bran')), isTrue);
      expect(gm.map.map.effects.single, first);
    });
  });

  group('taking the turn back', () {
    setUp(meet);

    test('undoes a cast and its falls everywhere', () async {
      final before = (speed(sheet('bran')), aria.hero!.combat.currentMana);
      aria.change('aria', (one) => one.combat.spendMana(10));
      aria.cast('aria', 'cone_of_cold', alsoOn: others);
      await answer('bran', passes: false);
      aria.cast('aria', 'fist_of_the_maker', alsoOn: others);
      await pumpEventQueue();
      expect(speed(sheet('bran')), isNot(before.$1));

      gm.rewind();
      await pumpEventQueue();
      expectEach(others, isProne, isFalse);
      expectEach(others, speed, before.$1);
      expect(aria.hero!.combat.currentMana, before.$2);
      expect(aria.records('aria'), isEmpty);
      expect(gm.map.map.effects, isEmpty);
      expectSameEverywhere();
    });

    test('brings back what ended in it', () async {
      final before = defence(sheet('bran'));
      aria.cast('aria', 'heroic_aura', on: 'bran');
      await next();
      aria.change(
        'aria',
        (one) => one.combat.removeSpell(one.combat.spells.single),
      );
      await pumpEventQueue();
      expect(defence(sheet('bran')), before);

      bran.rewind();
      await pumpEventQueue();
      expect(defence(sheet('bran')), before + 2);
      expect(aria.records('aria').single.isOnMap, isTrue);
      expectSameEverywhere();
    });

    test('brings back a paid upkeep', () async {
      final fast = speed(sheet('bran')) + 10;
      aria.cast('aria', 'haste', on: 'bran');
      await next(round);
      aria.change(
        'aria',
        (one) => one.combat.extendSpell(one.combat.spells.single),
      );
      await pumpEventQueue();
      expect(speed(sheet('bran')), fast);
      gm.rewind();
      await pumpEventQueue();
      expect(speed(sheet('bran')), fast - 10);
      expect(aria.records('aria').single.needsUpkeep, isTrue);
      expect(aria.hero!.combat.currentMana, 60);
    });

    test('drops a cast whose targets have not rolled yet', () async {
      aria.cast('aria', 'daze', on: 'bran', alsoOn: ['g1']);
      await answer('bran', passes: false);
      gm.rewind();
      await pumpEventQueue();
      expect(gm.map.map.effects, isEmpty);
      expect(onTests(sheet('bran')), 0);
      expect(gm.tests.involving('g1'), isEmpty);
    });
  });

  test('a test not rolled before the end of the turn leaves nothing', () async {
    await meet();
    aria.cast('aria', 'daze', on: 'bran');
    await next();
    expect(gm.map.map.effects, isEmpty);
    expect(aria.records('aria'), isEmpty);
    await next(round);
    expect(onTests(sheet('bran')), 0);
  });

  group('a fall', () {
    setUp(meet);

    test('told twice counts once', () async {
      aria.cast('aria', 'fist_of_the_maker', alsoOn: others);
      await pumpEventQueue();
      expectEach(others, isProne, isTrue);
      for (final id in others) {
        ownerOf(id).change(id, (one) => one.combat.isProne = false);
      }
      for (final fall in aria.bus.sent.whereType<KnockedDown>().toList()) {
        events.bring(fall);
      }
      await pumpEventQueue();
      expectEach(others, isProne, isFalse);
    });

    test('and an effect reach a device that was away', () async {
      bran.bus.isAway = true;
      bran.mapExchange.losesEvents = true;
      aria.cast('aria', 'fist_of_the_maker', alsoOn: others);
      aria.cast('aria', 'haste', on: 'bran');
      await pumpEventQueue();
      expect(isProne(sheet('bran')), isFalse);

      final slow = speed(sheet('bran'));
      bran.mapExchange.comeBack();
      bran.bus.comeBack();
      await pumpEventQueue();
      expect(speed(sheet('bran')), slow + 10);
      expect(isProne(sheet('bran')), isTrue);
      expectSameEverywhere();
    });

    test('late for its turn stays when the next one is taken back', () async {
      final release = aria.turns.hold();
      gm.next();
      await pumpEventQueue();
      aria.cast('aria', 'fist_of_the_maker', alsoOn: others);
      await pumpEventQueue();
      release();
      await pumpEventQueue();
      expectEach(others, isProne, isTrue);
      bran.rewind();
      await pumpEventQueue();
      expectEach(others, isProne, isTrue);
    });
  });

  test(
    'a device that joins in the middle of the fight sees the effects',
    () async {
      await meet();
      aria.cast('aria', 'heroic_defense', on: 'bran');
      await next(2);
      final cara = SpellDevice(hero: spellHero('Cara'));
      addTearDown(cara.dispose);
      await cara.sit(maps, events, 'cara');
      await pumpEventQueue();
      expect(cara.map.map.effects, gm.map.map.effects);
      expect(cara.map.map.roundsLeftOf(cara.map.map.effects.single), 2);
    },
  );

  group('who may end it', () {
    late String castId;
    setUp(() async {
      await meet();
      castId = aria.cast('aria', 'heroic_aura', on: 'bran');
      await pumpEventQueue();
    });

    TokenEffect effect() => sheet('bran').combat.tokenEffects!.single;

    test('not its target', () {
      expect(effect().effect.castId, castId);
      expect(bran.effects.endOf(effect(), by: const .hero('bran')), isNull);
    });

    test('the game master, and the caster keeps nothing up then', () async {
      gm.effects.endOf(effect(), by: gameMaster)!();
      await pumpEventQueue();
      expect(sheet('bran').combat.tokenEffects, isEmpty);
      expect(aria.records('aria'), isEmpty);
    });

    test('its caster', () async {
      aria.change(
        'aria',
        (one) => one.combat.removeSpell(one.combat.spells.single),
      );
      await pumpEventQueue();
      expect(sheet('bran').combat.tokenEffects, isEmpty);
    });
  });

  group('without a fight', () {
    setUp(() => meet(fights: false));

    test('a spell of a minute lasts until it is ended by hand', () async {
      aria.cast('aria', 'aura_of_might');
      await pumpEventQueue();
      expect(blow(sheet('aria')), (1, 2, 0));
      expect(gm.map.map.effects.single.span, SpellEffectSpan.minutes);
      expect(gm.map.map.roundsLeftOf(gm.map.map.effects.single), isNull);
      aria.change(
        'aria',
        (one) => one.combat.removeSpell(one.combat.spells.single),
      );
      await pumpEventQueue();
      expect(blow(sheet('aria')), (1, 0, 0));
    });

    test('a token that leaves the map loses its effects', () async {
      aria.cast('aria', 'heroic_aura', on: 'bran');
      aria.cast('aria', 'aura_of_might');
      await pumpEventQueue();
      gm.map.perform(const RemoveBattleMapToken('bran'), by: gameMaster);
      gm.map.perform(const RemoveBattleMapToken('aria'), by: gameMaster);
      await pumpEventQueue();
      expect(gm.map.map.effects, isEmpty);
      expect(blow(sheet('aria')), (1, 0, 0));
      expect(aria.records('aria'), isEmpty);
    });
  });

  test('without a token a spell on oneself works by the sheet, and goes to the map '
      'with the token', () async {
    aria.cast('aria', 'heroic_aura');
    await pumpEventQueue();
    final raised = defence(sheet('aria'));
    expect(aria.records('aria').single.isOnMap, isFalse);

    place('aria', 0);
    await pumpEventQueue();
    // Once, not twice.
    expect(defence(sheet('aria')), raised);
    expect(aria.records('aria').single.isOnMap, isTrue);
    expect(gm.map.map.effectsOn('aria'), hasLength(1));

    aria.change(
      'aria',
      (one) => one.combat.removeSpell(one.combat.spells.single),
    );
    await pumpEventQueue();
    expect(defence(sheet('aria')), raised - 2);
  });

  test(
    'a spell from before the token is dropped where the same one is',
    () async {
      await meet(fights: false);
      aria.cast('aria', 'heroic_aura', on: 'bran');
      await pumpEventQueue();
      // The device of Bran comes to the table with their own one.
      bran.dispose();
      bran = SpellDevice(hero: spellHero('Bran'))..cast('bran', 'heroic_aura');
      await bran.sit(maps, events, 'bran again');
      await pumpEventQueue();
      expect(bran.records('bran'), isEmpty);
      expect(gm.map.map.effects.single.casterId, 'aria');
    },
  );

  test('Haste makes Lightning Attack cost 2 stunt points', () async {
    await meet();
    aria.cast('aria', 'haste', on: 'bran');
    await pumpEventQueue();
    final costs = StuntCostService.reductions(
      character: sheet('bran'),
      roll: DiceRoll(
        type: DiceRollType.attack,
        diceCount: 3,
        subject: AttackRollSubject(weaponName: sword.name, weapon: sword),
      ),
    );
    expect(costs['lightning_attack']!.cost, 2);
  });
}
