//lib/services/own_bonus_service.dart

import 'dart:math';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/mounted_combat_service.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

// What gives a bonus: a talent or a class power, by its id.
typedef OwnBonus = ({String sourceId, bool isClassPower, int bonus});

// The bonuses a hero always has from talents and class powers. Unlike the
// effects of actions and spells they are a part of the usual numbers.
class OwnBonusService {
  OwnBonusService._();

  static const String thrownWeaponStyleId = 'thrown_weapon_style';
  static const String creationMagicId = 'creation_magic';
  static const String veteranId = 'warrior_veteran';
  static const String lethalityId = 'rogue_lethality';

  static List<OwnBonus> attackBonuses(Character character, Weapon weapon) => [
    if (weapon is RangedWeapon &&
        weapon.isThrown &&
        _hasTalent(character, thrownWeaponStyleId, TalentLevel.novice))
      (sourceId: thrownWeaponStyleId, isClassPower: false, bonus: 1),
  ];

  static List<OwnBonus> damageBonuses(Character character, Weapon weapon) {
    final attributes = character.attributes;

    return [
      (
        sourceId: MountedCombatService.mountedCombatStyleId,
        isClassPower: false,
        bonus: MountedCombatService.damageBonus(
          isMounted: character.combat.isMounted,
          talents: character.talents,
        ),
      ),
      // The focus of the weapon group counts for damage too.
      if (_hasPower(character, veteranId))
        (
          sourceId: veteranId,
          isClassPower: true,
          bonus: AttackRollService.focusBonus(
            weapon: weapon,
            attributes: attributes,
          ),
        ),
      // The rogue "can" add Cunning, so a negative one is left out.
      if (weapon is RangedWeapon && _hasPower(character, lethalityId))
        (
          sourceId: lethalityId,
          isClassPower: true,
          bonus: max(
            0,
            attributes
                .where((attribute) => attribute.name == 'CUNNING')
                .fold(0, (sum, attribute) => sum + attribute.value),
          ),
        ),
    ].where((bonus) => bonus.bonus != 0).toList();
  }

  // +1 Defence from Creation Magic (Master).
  static int defenceBonus(List<CharacterTalent> talents) =>
      CharacterTalentService.hasLevel(
        talents,
        creationMagicId,
        TalentLevel.master,
      )
      ? 1
      : 0;

  // The schools whose spells cost 1 Mana less, from their talents (Expert).
  static Set<SpellSchool> cheaperSchools(Character character) => {
    for (final school in SpellSchool.values)
      if (_hasTalent(character, talentOf(school), TalentLevel.expert)) school,
  };

  // What the talent of its school takes off the cost of [spell]. The spell never
  // becomes free. The cost of a custom one is typed as it is.
  static int manaDiscount(Spell spell, int step, Set<SpellSchool> schools) =>
      !spell.isCustom &&
          schools.contains(spell.school) &&
          spell.manaCostAt(step) > 1
      ? 1
      : 0;

  static String talentOf(SpellSchool school) => '${school.name}_magic';

  // What a stunt table of [roll] gets on top of the dragon die.
  static List<StuntPointBonus> stuntPoints(
    Character character,
    DiceRoll roll, {
    required String Function(String powerId) powerName,
    required String Function(Spell spell) spellName,
  }) {
    if (!roll.canGenerateStunts) return const [];

    final type = roll.type == DiceRollType.spellcasting ? 'spell' : 'combat';

    return [
      for (final power in ClassLevelPowerService.sheetPowers(character))
        if (power.type == ClassPowerType.stuntType &&
            character.classSelection.selectionsFor(power.id).contains(type))
          (name: powerName(power.id), bonus: 1),
      for (final inEffect in ActiveSpellService.spellsInEffect(character))
        if (inEffect.modifiers.stuntPoints != 0)
          (
            name: spellName(inEffect.spell),
            bonus: inEffect.modifiers.stuntPoints,
          ),
    ];
  }

  static bool _hasPower(Character character, String id) =>
      ClassLevelPowerService.sheetPowers(character)
          .any((power) => power.id == id);

  static bool _hasTalent(Character character, String id, TalentLevel level) =>
      CharacterTalentService.hasLevel(character.talents, id, level);
}
