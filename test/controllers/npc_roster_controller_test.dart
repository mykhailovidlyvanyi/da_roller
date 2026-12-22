//test/controllers/npc_roster_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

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
}
