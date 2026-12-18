//test/services/combat_effect_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';

void main() {
  final sword = CharacterEquipmentService.createMeleeWeapon(
    EquipmentCatalog.meleeWeapons.firstWhere((w) => w.name == 'Shortsword'),
  );
  final dagger = CharacterEquipmentService.createMeleeWeapon(
    EquipmentCatalog.meleeWeapons.firstWhere((w) => w.name == 'Dagger'),
  );
  final bow = CharacterEquipmentService.createRangedWeapon(
    EquipmentCatalog.rangedWeapons.firstWhere((w) => w.name == 'Longbow'),
  );

  Character character(
    CombatEffect effect, {
    String? talentId,
    TalentLevel level = TalentLevel.novice,
    String classId = 'warrior',
    int characterLevel = 1,
    bool hasOffHand = false,
  }) {
    return Character(
      level: characterLevel,
      info: CharacterInfo(characterClassId: classId),
      inventory: CharacterInventory(meleeWeapons: [sword, dagger]),
      equipment: CharacterEquipment(
        equippedMeleeWeaponId: sword.id,
        equippedOffHandWeaponId: hasOffHand ? dagger.id : null,
      ),
      talents: [
        if (talentId != null)
          CharacterTalent(
            talentId: talentId,
            level: level,
            source: const CharacterTalentSource(
              type: CharacterTalentSourceType.other,
              id: 'test',
            ),
          ),
      ],
      combat: CharacterCombat(effects: [effect]),
    );
  }

  int bonus(
    Character character, {
    DiceRollType type = DiceRollType.attack,
    Weapon? weapon,
  }) => CombatEffectService.applyTo(
    DiceRoll(
      type: type,
      diceCount: 3,
      subject: weapon == null
          ? null
          : AttackRollSubject(weaponName: weapon.name, weapon: weapon),
    ),
    character: character,
    nameOf: (_) => 'Effect',
  ).totalModifier;

  ActiveEffect active(Character character) =>
      CombatEffectService.activeEffects(character).single;

  test('Aim of an archer tells the bonus of the bow in the hands', () {
    final archer = character(
      const CombatEffect(CombatEffectKind.aim),
      talentId: 'archery_style',
    );
    final shooting = archer.copyWith(
      inventory: CharacterInventory(rangedWeapons: [bow]),
      equipment: CharacterEquipment(
        equippedRangedWeaponId: bow.id,
        isBowInHands: true,
      ),
    );

    expect(active(archer).modifiers.attack, 1);
    expect(active(shooting).modifiers.attack, 2);
  });

  test('Aim gives an archer +2 with a bow only', () {
    const aim = CombatEffect(CombatEffectKind.aim);
    final archer = character(aim, talentId: 'archery_style');

    expect(bonus(character(aim), weapon: bow), 1);
    expect(bonus(archer, weapon: bow), 2);
    expect(bonus(archer, weapon: sword), 1);
    expect(bonus(archer, type: DiceRollType.attribute), 0);
    expect(bonus(archer, type: DiceRollType.damage), 0);
  });

  test('Guard Up lowers every test but not damage', () {
    final hero = character(
      const CombatEffect(CombatEffectKind.guardUp, amount: 2),
    );

    expect(active(hero).modifiers.defence, 2);
    expect(bonus(hero, weapon: sword), -2);
    expect(bonus(hero, type: DiceRollType.attribute), -2);
    expect(bonus(hero, type: DiceRollType.spellcasting), -2);
    expect(bonus(hero, type: DiceRollType.damage), 0);
  });

  test('Single Weapon Style grows with the rank', () {
    const style = CombatEffect(CombatEffectKind.singleWeapon);
    int defence(
      TalentLevel level, {
      String classId = 'rogue',
      int characterLevel = 1,
    }) => active(
      character(
        style,
        talentId: 'single_weapon_style',
        level: level,
        classId: classId,
        characterLevel: characterLevel,
      ),
    ).modifiers.defence;

    expect(defence(TalentLevel.novice), 1);
    expect(defence(TalentLevel.expert), 2);
    expect(defence(TalentLevel.master), 2);
    expect(defence(TalentLevel.master, characterLevel: 20), 3);
    expect(
      defence(TalentLevel.master, classId: 'warrior', characterLevel: 20),
      2,
    );
  });

  test('a style does nothing with the wrong weapons', () {
    final single = active(
      character(
        const CombatEffect(CombatEffectKind.singleWeapon),
        talentId: 'single_weapon_style',
        hasOffHand: true,
      ),
    );

    expect(single.isWorking, isFalse);
    expect(single.modifiers.defence, 0);
  });

  test('a style waits while the bow is in the hands', () {
    final hero = character(
      const CombatEffect(CombatEffectKind.singleWeapon),
      talentId: 'single_weapon_style',
    );
    final archer = hero.copyWith(
      inventory: hero.inventory.copyWith(rangedWeapons: [bow]),
      equipment: hero.equipment.copyWith(
        equippedRangedWeaponId: bow.id,
        isBowInHands: true,
      ),
    );

    expect(active(hero).isWorking, isTrue);
    expect(active(archer).isWorking, isFalse);
    expect(active(archer).modifiers.defence, 0);
  });

  test('Dual Weapon Style adds to melee attacks only', () {
    final hero = character(
      const CombatEffect(CombatEffectKind.dualWeaponAttack),
      talentId: 'dual_weapon_style',
      hasOffHand: true,
    );

    expect(bonus(hero, weapon: sword), 1);
    expect(bonus(hero, weapon: bow), 0);
  });

  group('turn', () {
    CharacterCombat combat() => CharacterCombat(
      effects: [
        for (final kind in [
          CombatEffectKind.aim,
          CombatEffectKind.guardUp,
          CombatEffectKind.defend,
          CombatEffectKind.singleWeapon,
        ])
          CombatEffect(kind),
      ],
    );
    List<CombatEffectKind> kinds(CharacterCombat combat) =>
        combat.effects.map((effect) => effect.kind).toList();

    test('has a major and a minor action, or two minor ones', () {
      final major = CharacterCombat(isInEncounter: true)
        ..useAction(ActionCost.major);
      expect((major.hasMajorAction, major.hasMinorAction), (false, true));
      major.useAction(ActionCost.minor);
      expect((major.hasMajorAction, major.hasMinorAction), (false, false));

      final minor = CharacterCombat(isInEncounter: true)
        ..useAction(ActionCost.minor);
      expect((minor.hasMajorAction, minor.hasMinorAction), (true, true));
      minor.useAction(ActionCost.minor);
      expect((minor.hasMajorAction, minor.hasMinorAction), (false, false));
    });

    test('counts actions only during an encounter', () {
      final combat = CharacterCombat()..useAction(ActionCost.major);
      expect(combat.hasMajorAction, isTrue);

      combat
        ..startEncounter()
        ..useAction(ActionCost.major);
      expect(combat.hasMajorAction, isFalse);

      combat.endEncounter();
      expect(combat.hasMajorAction, isTrue);
    });

    test('effects end when their time is over', () {
      expect(kinds(combat()..useAction(ActionCost.minor)), [
        CombatEffectKind.guardUp,
        CombatEffectKind.defend,
        CombatEffectKind.singleWeapon,
      ]);
      expect(kinds(combat()..useAction(ActionCost.free)), hasLength(4));
      expect(kinds(combat()..endRound()), [
        CombatEffectKind.aim,
        CombatEffectKind.defend,
        CombatEffectKind.singleWeapon,
      ]);
      expect(kinds(combat()..startTurn()), [
        CombatEffectKind.aim,
        CombatEffectKind.singleWeapon,
      ]);
      expect(kinds(combat()..endEncounter()), isEmpty);
    });

    test('a new choice of the same action replaces the old one', () {
      final combat = CharacterCombat()
        ..addEffect(const CombatEffect(CombatEffectKind.dualWeaponAttack))
        ..addEffect(const CombatEffect(CombatEffectKind.dualWeaponDefence));

      expect(kinds(combat), [CombatEffectKind.dualWeaponDefence]);
    });
  });

  group('Stay Aware', () {
    const stayAware = CombatEffect(CombatEffectKind.stayAware);

    test('adds 1 to every test but not to damage', () {
      final hero = character(stayAware);

      expect(bonus(hero), 1);
      expect(bonus(hero, type: DiceRollType.attribute), 1);
      expect(bonus(hero, type: DiceRollType.spellcasting), 1);
      expect(bonus(hero, type: DiceRollType.damage), 0);
    });

    test('does not stack with a bonus, but does with a penalty', () {
      Character withEffect(CombatEffect other) =>
          character(stayAware)..combat.addEffect(other);

      expect(bonus(withEffect(const CombatEffect(CombatEffectKind.aim))), 1);
      expect(
        bonus(
          withEffect(const CombatEffect(CombatEffectKind.guardUp, amount: 2)),
        ),
        -1,
      );

      final inCloud = character(stayAware)
        ..combat.addSpell(const ActiveSpell(spellId: 'entropic_cloud'));
      expect(bonus(inCloud), 0);

      final accurate = CombatEffectService.applyTo(
        const DiceRoll(
          type: DiceRollType.attack,
          diceCount: 3,
          bonusModifier: 1,
          bonusModifierLabel: 'Weapon',
        ),
        character: character(stayAware),
        nameOf: (_) => 'Effect',
      );
      expect(accurate.totalModifier, 1);
    });

    test('lasts through the next turn', () {
      final combat = character(stayAware).combat..startTurn();
      expect(combat.effects.single.kind, CombatEffectKind.stayAware);

      combat.startTurn();
      expect(combat.effects, isEmpty);
    });
  });
}
