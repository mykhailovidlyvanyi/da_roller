//test/widgets/battle_map/character_status_card_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/widgets/battle_map/character_status_card.dart';
import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';

void main() {
  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> pump(WidgetTester tester, Character character) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: CharacterStatusCard.of(character),
            ),
          ),
        ),
      );

  Character hero({String classId = 'warrior', int? maxMana}) => Character(
    level: 1,
    info: CharacterInfo(name: 'Aria', characterClassId: classId),
    combat: CharacterCombat(maxMana: maxMana, currentMana: maxMana),
  );

  testWidgets('without Mana Defence is beside Health and armour beside the '
      'actions', (tester) async {
    await pump(tester, hero());

    final avatar = tester.getRect(find.byIcon(Icons.person));
    final health = tester.getRect(key('status-health'));
    final actions = tester.getRect(key('status-actions'));
    expect(key('status-mana'), findsNothing);
    expect(find.text('Aria'), findsOneWidget);
    expect(avatar.right, lessThan(health.left));
    expect(health.height, moreOrLessEquals(actions.height));

    final defence = tester.getCenter(key('status-defence'));
    final armor = tester.getCenter(key('status-armor'));
    expect(defence.dx, greaterThan(health.right));
    expect(defence.dy, inInclusiveRange(health.top, health.bottom));
    expect(armor.dy, inInclusiveRange(actions.top, actions.bottom));
  });

  testWidgets('with Mana three equal bars share the height', (tester) async {
    // An NPC may have Mana without being a mage.
    await pump(tester, hero(maxMana: 12));

    final heights = [
      for (final bar in ['status-health', 'status-mana', 'status-actions'])
        tester.getSize(key(bar)).height,
    ];
    expect(heights.toSet(), hasLength(1));

    await pump(tester, hero(classId: 'mage'));
    expect(key('status-mana'), findsOneWidget);
  });

  testWidgets('Defence and armour are those of the combat block', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final armor = CharacterEquipmentService.createArmor(
      EquipmentCatalog.armors.firstWhere(
        (a) => a.catalogId == 'light_mail_armour',
      ),
    );
    final shield = CharacterEquipmentService.createShield(
      EquipmentCatalog.shields.last,
    );

    for (final spells in [
      const <ActiveSpell>[],
      const [ActiveSpell(spellId: 'arcane_shield', step: 3, roundsLeft: 4)],
      const [ActiveSpell(spellId: 'rock_armor', step: 2)],
    ]) {
      final character = Character(
        level: 1,
        inventory: CharacterInventory(armors: [armor], shields: [shield]),
        equipment: CharacterEquipment(
          equippedArmorId: armor.id,
          equippedShieldId: shield.id,
        ),
        combat: CharacterCombat(
          isInEncounter: true,
          effects: const [CombatEffect(CombatEffectKind.defend)],
          spells: spells,
          customValues: const {
            CombatStat.defence: 1,
            CombatStat.armorRating: 2,
          },
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CharacterController(
              key: UniqueKey(),
              character: character,
              onCharacterChanged: (_) {},
              onRoll: (_) async => null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      int shown(String name) => tester.widget<CombatStatCard>(key(name)).value!;

      expect(
        CharacterStatusService.defence(character),
        shown('combat_defence'),
      );
      expect(
        CharacterStatusService.armor(character),
        shown('combat_armor_rating'),
      );
    }
  });
}
