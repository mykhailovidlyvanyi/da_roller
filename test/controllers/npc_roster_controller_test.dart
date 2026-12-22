//test/controllers/npc_roster_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/services/target_stats_service.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/talents/talent_level.dart';

void main() {
  group('NpcRosterController', () {
    test('adds a blank NPC in the form and opens its tab', () {
      final roster = NpcRosterController()
        ..add()
        ..add();

      expect(roster.npcs, hasLength(2));
      expect(roster.selectedIndex, 1);
      expect(roster.selected, same(roster.npcs[1]));
      expect(roster.selected!.isSaved, isFalse);
    });

    test('updates the NPC with the same id', () {
      final roster = NpcRosterController()..add();

      roster.update(roster.selected!.withName('Warden'));

      expect(roster.npcs.single.name, 'Warden');
    });

    test('removing the open last tab opens the one before it', () {
      final roster = NpcRosterController()
        ..add()
        ..add()
        ..add();
      final first = roster.npcs[0];
      final second = roster.npcs[1];

      roster.remove(roster.npcs[2].id);

      expect(roster.npcs, [first, second]);
      expect(roster.selected, second);
    });

    test('removing a tab before the open one keeps the same NPC open', () {
      final roster = NpcRosterController()
        ..add()
        ..add()
        ..add();
      final third = roster.npcs[2];

      roster.remove(roster.npcs[0].id);

      expect(roster.selected, third);
    });

    test('removing the open middle tab opens the next one', () {
      final roster = NpcRosterController()
        ..add()
        ..add()
        ..add();
      final third = roster.npcs[2];
      roster.select(1);

      roster.remove(roster.npcs[1].id);

      expect(roster.selected, third);
    });

    test('moving a tab keeps the same NPC open', () {
      final roster = NpcRosterController()
        ..addAll([
          for (final name in ['A', 'B', 'C']) Npc().withName(name),
        ]);

      roster.move(0, 2);
      expect(roster.npcs.map((n) => n.name), ['B', 'C', 'A']);
      expect(roster.selected!.name, 'A');

      roster.move(1, 0);
      expect(roster.npcs.map((n) => n.name), ['C', 'B', 'A']);
      expect(roster.selected!.name, 'A');
    });

    test('removing the only NPC leaves nothing open', () {
      final roster = NpcRosterController()..add();

      roster.remove(roster.npcs.single.id);

      expect(roster.npcs, isEmpty);
      expect(roster.selected, isNull);
    });
  });

  group('Npc', () {
    test('typed attributes and focuses go into its hero sheet', () {
      final npc = Npc()
          .withAttribute('strength', 5)
          .withFocus('strength_heavy_blades')
          .withFocus('perception_seeing');

      final strength = npc.character.attributes.firstWhere(
        (attribute) => attribute.name == 'STRENGTH',
      );
      expect(strength.value, 5);
      expect(strength.focuses.single.focusId, 'strength_heavy_blades');
      expect(npc.focusesOf('perception'), ['perception_seeing']);
    });

    test('a new attribute value keeps the focuses of the attribute', () {
      final npc = Npc()
          .withFocus('willpower_morale')
          .withAttribute('willpower', 7);

      expect(npc.attribute('willpower'), 7);
      expect(npc.focusesOf('willpower'), ['willpower_morale']);
    });

    test('adds a focus only once and removes it', () {
      final npc = Npc()
          .withFocus('willpower_morale')
          .withFocus('willpower_morale');

      expect(npc.focuses, ['willpower_morale']);
      expect(npc.withoutFocus('willpower_morale').focuses, isEmpty);
    });

    test('keeps weapon groups in catalog order', () {
      final npc = Npc()
          .withWeaponGroup(WeaponGroup.heavyBlades, selected: true)
          .withWeaponGroup(WeaponGroup.brawling, selected: true)
          .withWeaponGroup(WeaponGroup.lightBlades, selected: true)
          .withWeaponGroup(WeaponGroup.lightBlades, selected: false);

      expect(npc.weaponGroups, [WeaponGroup.brawling, WeaponGroup.heavyBlades]);
    });

    test('a talent added again moves to the new level', () {
      final npc = Npc()
          .withTalent('unarmed_style', TalentLevel.novice)
          .withTalent('unarmed_style', TalentLevel.master);

      expect(npc.character.talents.single.level, TalentLevel.master);
      expect(npc.withoutTalent('unarmed_style').character.talents, isEmpty);
    });

    test('new Health and Mana keep the turn and what is in effect', () {
      final npc = Npc();
      npc.character.combat
        ..startEncounter()
        ..useAction(ActionCost.major)
        ..addEffect(const CombatEffect(CombatEffectKind.defend))
        ..unloadWeapon('crossbow');

      final combat = npc
          .withHealthAndMana(maxHealth: 70, maxMana: 10)
          .character
          .combat;

      expect(combat.isInEncounter, isTrue);
      expect(combat.majorActionsUsed, 1);
      expect(combat.effects.single.kind, CombatEffectKind.defend);
      expect(combat.unloadedWeaponIds, {'crossbow'});
    });

    test('new Health keeps an unhurt NPC unhurt and a hurt one hurt', () {
      final unhurt = Npc().withHealthAndMana(maxHealth: 60, maxMana: null);
      expect(unhurt.character.combat.currentHealth, 60);
      expect(unhurt.character.combat.maxMana, isNull);

      unhurt.character.combat.currentHealth = 25;
      final hurt = unhurt.withHealthAndMana(maxHealth: 70, maxMana: 10);
      expect(hurt.character.combat.currentHealth, 25);
      expect(hurt.character.combat.currentMana, 10);
    });
  });

  group('copies on the battle map', () {
    BattleMapToken token(String id, {int health = 60}) => BattleMapToken(
      id: id,
      kind: BattleMapTokenKind.npc,
      sourceId: 'warden',
      name: 'Warden',
      cell: const HexCell(0, 0),
      health: health,
      maxHealth: 60,
    );
    final arrows = AmmunitionStack(
      id: 'arrows',
      ammunition: EquipmentCatalog.arrows,
      quantity: 20,
    );
    late NpcRosterController roster;

    setUp(() {
      final npc = Npc(id: 'warden')
          .withHealthAndMana(maxHealth: 60, maxMana: 20);
      roster = NpcRosterController()
        ..addAll([
          npc.copyWith(
            character: npc.character.copyWith(
              inventory: CharacterInventory(
                ammunitionStorage: AmmunitionStorage(stacks: [arrows]),
              ),
            ),
          ),
        ]);
    });
    tearDown(() => roster.dispose());

    int arrowsOf(Npc npc) =>
        npc.character.inventory.ammunitionStorage.stacks.single.quantity;

    Npc withArrows(Npc npc, int quantity) => npc.copyWith(
      character: npc.character.copyWith(
        inventory: npc.character.inventory.copyWith(
          ammunitionStorage: AmmunitionStorage(
            stacks: [
              AmmunitionStack(
                id: 'arrows',
                ammunition: arrows.ammunition,
                quantity: quantity,
              ),
            ],
          ),
        ),
      ),
    );

    test('spend their own Mana, ammunition and turn', () {
      final changed = withArrows(roster.copyOf(token('a'))!, 19);
      changed.character.combat
        ..spendMana(5)
        ..startEncounter()
        ..useAction(ActionCost.major)
        ..addEffect(const CombatEffect(CombatEffectKind.defend));
      roster.updateCopy('a', changed);

      final a = roster.copyOf(token('a'))!;
      expect(a.character.combat.currentMana, 15);
      expect(a.character.combat.majorActionsUsed, 1);
      expect(arrowsOf(a), 19);

      final b = roster.copyOf(token('b'))!;
      for (final other in [b, roster.npcs.single]) {
        expect(other.character.combat.currentMana, 20);
        expect(other.character.combat.isInEncounter, isFalse);
        expect(arrowsOf(other), 20);
      }
      expect(
        TargetStatsService.ofNpc(a).defence,
        TargetStatsService.ofNpc(b).defence + 2,
      );
    });

    test('share what the NPC is and the ratings changed by hand', () {
      final changed = roster.copyOf(token('a'))!.withAttribute('strength', 5);
      changed.character.combat.setCustomValue(CombatStat.defence, 1);
      roster.updateCopy('a', changed);
      roster.update(roster.npcs.single.withName('Keeper'));

      final b = roster.copyOf(token('b'))!;
      expect(b.attribute('strength'), 5);
      expect(b.character.combat.customValue(CombatStat.defence), 1);
      expect(roster.copyOf(token('a'))!.name, 'Keeper');
    });

    test('start as the NPC is then, with no encounter behind them', () {
      final npc = roster.npcs.single;
      npc.character.combat
        ..spendMana(4)
        ..startEncounter()
        ..addEffect(const CombatEffect(CombatEffectKind.defend));
      roster.startCopy('a', npc);
      npc.character.combat.spendMana(4);

      final combat = roster.copyOf(token('a'))!.character.combat;
      expect(combat.currentMana, 16);
      expect(combat.isInEncounter, isFalse);
      expect(combat.effects, isEmpty);
    });

    test('get the new most Mana of the NPC and keep what they spent', () {
      final changed = roster.copyOf(token('a'))!;
      changed.character.combat.spendMana(5);
      roster.updateCopy('a', changed);

      (int?, int?) manaOf(String id) {
        final combat = roster.copyOf(token(id))!.character.combat;
        return (combat.currentMana, combat.maxMana);
      }

      void setMana(int? maxMana) => roster.update(
        roster.npcs.single.withHealthAndMana(maxHealth: 60, maxMana: maxMana),
      );

      expect(manaOf('b'), (20, 20));
      // As it is typed, digit by digit.
      setMana(3);
      setMana(30);
      expect(manaOf('a'), (25, 30));
      expect(manaOf('b'), (30, 30));

      setMana(null);
      expect(manaOf('a'), (null, null));
    });

    test('of an NPC that had no Mana get all of its new one', () {
      final npc = Npc(id: 'warden')
          .withHealthAndMana(maxHealth: 60, maxMana: null);
      roster
        ..update(npc)
        ..startCopy('a', npc)
        ..update(npc.withHealthAndMana(maxHealth: 60, maxMana: 20));

      final combat = roster.copyOf(token('a'))!.character.combat;
      expect((combat.currentMana, combat.maxMana), (20, 20));
    });

    test('a changed copy changes nothing until it is kept', () {
      roster.copyOf(token('a'))!.character.combat.spendMana(5);

      expect(roster.copyOf(token('a'))!.character.combat.currentMana, 20);
    });

    test('have the Health of their tokens', () {
      final combat = roster.copyOf(token('a', health: 7))!.character.combat;

      expect((combat.currentHealth, combat.maxHealth), (7, 60));
    });

    test('are not here without their NPC', () {
      roster.remove('warden');

      expect(roster.copyOf(token('a')), isNull);
    });
  });
}
