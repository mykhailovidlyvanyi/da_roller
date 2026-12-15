//test/services/active_spell_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/spells/spell_durations.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/character_equipment_service.dart';

void main() {
  final sword = CharacterEquipmentService.createMeleeWeapon(
    EquipmentCatalog.meleeWeapons.firstWhere((w) => w.name == 'Shortsword'),
  );
  final bow = CharacterEquipmentService.createRangedWeapon(
    EquipmentCatalog.rangedWeapons.firstWhere((w) => w.name == 'Longbow'),
  );

  Character mage({
    int magic = 4,
    List<ActiveSpell> spells = const [],
    bool wearsArmor = false,
    int mana = 30,
  }) {
    final armor = CharacterEquipmentService.createArmor(
      EquipmentCatalog.armors.first,
    );

    return Character(
      level: 1,
      info: const CharacterInfo(characterClassId: 'mage'),
      attributes: [
        for (final attribute in Character(level: 1).attributes)
          attribute.name == 'MAGIC'
              ? CharacterAttribute(name: 'MAGIC', baseValue: magic)
              : attribute,
      ],
      inventory: CharacterInventory(armors: [armor]),
      equipment: CharacterEquipment(
        equippedArmorId: wearsArmor ? armor.id : null,
      ),
      combat: CharacterCombat(maxMana: 30, currentMana: mana, spells: spells),
    );
  }

  DiceRollResult cast(String spellId, {int step = 0, int die = 6}) =>
      DiceRollResult(
        roll: DiceRoll(
          type: DiceRollType.spellcasting,
          diceCount: 3,
          targetNumber: 10,
          subject: SpellcastingRollSubject(spellId, step: step),
        ),
        diceResults: [die, die, die],
      );

  ActiveSpell active(
    String spellId, {
    int step = 0,
    Character? character,
    int die = 6,
  }) => ActiveSpellService.fromCastingRoll(
    cast(spellId, step: step, die: die),
    character ?? mage(),
  )!;

  SpellModifiers modifiers(Character character) =>
      ActiveSpellService.spellsInEffect(character).first.modifiers;

  test('every duration is of a spell in the catalog', () {
    expect(
      spellDurations.keys.where((id) => findSpellById(id) == null),
      isEmpty,
    );
  });

  test('only a successful cast of a spell that lasts stays in effect', () {
    ActiveSpell? result(DiceRollResult roll) =>
        ActiveSpellService.fromCastingRoll(roll, mage());

    expect(result(cast('haste')), isNotNull);
    expect(result(cast('haste', die: 1)), isNull);
    expect(result(cast('fireball')), isNull);
  });

  test('rounds come from Magic, the dragon die and the Mana paid', () {
    expect(active('heroic_defense', character: mage(magic: 5)).roundsLeft, 2);
    expect(active('heroic_defense', character: mage(magic: 0)).roundsLeft, 1);
    expect(active('death_hex').roundsLeft, 4);
    expect(active('arcane_shield', step: 3).roundsLeft, 4);
    expect(active('weakness', die: 5).roundsLeft, 5);
    expect(active('rock_armor', step: 2).roundsLeft, isNull);
  });

  group('turns', () {
    List<int?> rounds(CharacterCombat combat) => [
      for (final spell in combat.spells) spell.roundsLeft,
    ];

    test('a spell without upkeep ends with its last round', () {
      final combat = mage(spells: [active('arcane_shield', step: 1)]).combat;

      combat.startTurn();
      expect(rounds(combat), [1]);
      combat.startTurn();
      expect(rounds(combat), isEmpty);
    });

    test('a spell with upkeep waits a turn for its Mana', () {
      final combat = mage(spells: [active('haste')]).combat;

      combat.startTurn();
      expect(rounds(combat), [0]);
      expect(combat.extendSpell(combat.spells.single), isTrue);
      expect(rounds(combat), [1]);
      expect(combat.currentMana, 20);

      combat
        ..startTurn()
        ..startTurn();
      expect(rounds(combat), isEmpty);
    });

    test('is not extended without the Mana', () {
      final combat = mage(spells: [active('haste')], mana: 9).combat
        ..startTurn();

      expect(combat.extendSpell(combat.spells.single), isFalse);
      expect(rounds(combat), [0]);
      expect(combat.currentMana, 9);
    });

    test('Inferno is extended once, on the cast or later', () {
      final later = mage(spells: [active('inferno')]).combat..startTurn();
      later
        ..extendSpell(later.spells.single)
        ..startTurn();
      expect(rounds(later), isEmpty);

      final atOnce = mage(spells: [active('inferno', step: 1)]).combat
        ..startTurn();
      expect(rounds(atOnce), [1]);
      atOnce.startTurn();
      expect(rounds(atOnce), isEmpty);
    });

    test('spells of minutes and hours outlast the encounter', () {
      final combat = mage(
        spells: [active('haste'), active('heroic_aura'), active('rock_armor')],
      ).combat..endEncounter();

      expect(combat.spells.single.spellId, 'rock_armor');
    });
  });

  group('a new cast', () {
    List<String> after(List<ActiveSpell> spells, String spellId) {
      final character = mage(spells: spells);
      ActiveSpellService.start(active(spellId), character);

      return [for (final spell in character.combat.spells) spell.spellId];
    }

    test('replaces the same spell on the same target only', () {
      final aura = active('heroic_aura');

      expect(after([aura], 'heroic_aura'), hasLength(1));
      expect(
        after([aura.copyWith(onSelf: false)], 'heroic_aura'),
        hasLength(2),
      );
      expect(after([active('death_hex')], 'death_hex'), hasLength(2));
    });

    test('of Death Syphon ends Death Magic', () {
      expect(after([active('death_magic')], 'death_syphon'), ['death_syphon']);
    });
  });

  group('modifiers', () {
    test('Rock Armor does nothing for a mage in armour', () {
      final spells = [active('rock_armor')];

      expect(modifiers(mage(spells: spells)).armor, 4);
      expect(modifiers(mage(spells: spells, wearsArmor: true)).armor, 0);
    });

    test('a spell on someone else or not paid for changes nothing', () {
      final haste = active('haste');

      expect(modifiers(mage(spells: [haste])).speed, 10);
      expect(modifiers(mage(spells: [haste.copyWith(onSelf: false)])).speed, 0);
      expect(modifiers(mage(spells: [haste.copyWith(roundsLeft: 0)])).speed, 0);
    });

    test('shields follow the spellpower other spells raise', () {
      final shield = active('arcane_shield');

      expect(modifiers(mage(spells: [shield])).shieldDefence, 14);
      expect(
        modifiers(mage(spells: [shield, active('spell_wisp')])).shieldDefence,
        15,
      );
      expect(
        modifiers(mage(spells: [active('fade_shield')])).shieldDefence,
        16,
      );
    });
  });

  group('rolls', () {
    DiceRoll damage(
      String spellId, {
      Weapon? weapon,
      String? rolledSpellId,
      bool isHealing = false,
    }) => ActiveSpellService.applyTo(
      DiceRoll(
        type: DiceRollType.damage,
        diceCount: 1,
        subject: weapon != null
            ? DamageRollSubject(weaponName: weapon.name, weapon: weapon)
            : SpellEffectRollSubject(
                spellId: rolledSpellId!,
                isHealing: isHealing,
              ),
      ),
      character: mage(spells: [active(spellId)]),
      nameOf: (spell) => spell.id,
    );

    test('weapon spells add to melee weapons, not to bows or fists', () {
      final fist = mage().unarmedWeapon;

      expect(damage('frost_weapons', weapon: sword).totalModifier, 2);
      expect(damage('telekinetic_weapons', weapon: sword).totalModifier, 4);
      expect(damage('flaming_weapons', weapon: sword).diceCount, 2);
      expect(damage('frost_weapons', weapon: bow).totalModifier, 0);
      expect(damage('frost_weapons', weapon: fist).totalModifier, 0);
      expect(damage('aura_of_might', weapon: fist).totalModifier, 2);
    });

    test('Elemental Mastery adds to primal attacks only', () {
      int bonus(String spellId) =>
          damage('elemental_mastery', rolledSpellId: spellId).totalModifier;

      expect(bonus('lightning'), 2);
      expect(bonus('arcane_bolt'), 0);
    });
  });
}
