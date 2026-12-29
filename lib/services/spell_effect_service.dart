//lib/services/spell_effect_service.dart

import 'dart:math';

import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_modifiers.dart';

// What the spells on the tokens of the battle map do. Every device works it out
// from the same map, so all of them have the same.
class SpellEffectService {
  SpellEffectService._();

  static const String elementalMasteryId = 'elemental_mastery';

  // The spells [rule] and the numbers of the cast give, without those of anything
  // else.
  static SpellModifiers modifiersOf(
    SpellEffectRule rule, {
    required int magic,
    required int spellpower,
    bool isResisted = false,
    int failures = 0,
  }) {
    final given = isResisted ? rule.resisted : rule.modifiers;
    if (given == null) return const SpellModifiers();

    final perFailure = rule.turn?.speedPerFailure ?? 0;
    final modifiers = failures == 0 || perFailure == 0
        ? given
        : given.copyWith(speed: given.speed + failures * perFailure);

    final bonus = max(0, magic);
    return switch (rule.magicBonus) {
      SpellMagicBonus.none => modifiers,
      SpellMagicBonus.armor => modifiers.copyWith(
        armor: modifiers.armor + bonus,
      ),
      SpellMagicBonus.meleeDamage => modifiers.copyWith(
        meleeDamage: modifiers.meleeDamage + bonus,
      ),
      SpellMagicBonus.shieldDefence => modifiers.copyWith(
        shieldDefence: spellpower + modifiers.spellpower,
      ),
    };
  }

  // All the spells that work on the token [tokenId] or wait there for their
  // upkeep, those that reach it from the tokens around it included.
  static List<TokenEffect> effectsOn(BattleMap map, String tokenId) {
    final token = map.tokenById(tokenId);
    if (token == null || map.effects.isEmpty) return const [];

    final found = <TokenEffect>[
      for (final effect in map.effects)
        if (spellEffectRules[effect.spellId] case final rule?
            when _reaches(map, effect, rule, token))
          _resolve(map, effect, rule, token),
    ];

    return [
      for (final one in found)
        if (found.any((other) => _overrules(other, one)))
          TokenEffect(
            effect: one.effect,
            modifiers: const SpellModifiers(),
            casterName: one.casterName,
            roundsLeft: one.roundsLeft,
            isFromAura: one.isFromAura,
            isOverruled: true,
          )
        else
          one,
    ];
  }

  static bool _reaches(
    BattleMap map,
    SpellEffect effect,
    SpellEffectRule rule,
    BattleMapToken token,
  ) {
    if (effect.targetId == token.id) return true;

    final radius = rule.auraRadius;
    final center = map.tokenById(effect.targetId);
    return radius != null &&
        center != null &&
        center.kind == token.kind &&
        BattleMap.metersBetween(center.cell, token.cell) <= radius;
  }

  static TokenEffect _resolve(
    BattleMap map,
    SpellEffect effect,
    SpellEffectRule rule,
    BattleMapToken token,
  ) {
    final roundsLeft = map.roundsLeftOf(effect);

    return TokenEffect(
      effect: effect,
      modifiers: roundsLeft == 0
          ? const SpellModifiers()
          : withPrimalBonus(
              effect.spellId,
              modifiersOf(
                rule,
                magic: effect.magic,
                spellpower: effect.spellpower,
                isResisted: effect.isResisted,
                failures: effect.failures,
              ),
              masteryBonus(map, effect.casterId),
            ),
      casterName: map.tokenById(effect.casterId)?.label,
      roundsLeft: roundsLeft,
      isFromAura: effect.targetId != token.id,
    );
  }

  // The damage a primal spell adds to melee weapons, raised by [bonus], see
  // SpellModifiers.primalDamage. The rest of [modifiers] stays.
  static SpellModifiers withPrimalBonus(
    String spellId,
    SpellModifiers modifiers,
    int bonus,
  ) {
    final isPenetrating = modifiers.penetratingMeleeDamage > 0;
    final addsDamage =
        isPenetrating ||
        modifiers.meleeDamage > 0 ||
        modifiers.meleeDamageDice > 0;
    if (bonus == 0 ||
        !addsDamage ||
        findSpellById(spellId)?.school != SpellSchool.primal) {
      return modifiers;
    }

    return isPenetrating
        ? modifiers.copyWith(
            penetratingMeleeDamage: modifiers.penetratingMeleeDamage + bonus,
          )
        : modifiers.copyWith(meleeDamage: modifiers.meleeDamage + bonus);
  }

  // Elemental Mastery works on the weapons others got from the caster too, while it
  // lasts itself.
  static int masteryBonus(BattleMap map, String casterId) =>
      map.effects.any(
        (effect) =>
            effect.spellId == elementalMasteryId &&
            effect.targetId == casterId &&
            map.roundsLeftOf(effect) != 0,
      )
      ? spellEffectRules[elementalMasteryId]!.modifiers!.primalDamage
      : 0;

  // One spell of several casters does not add up: the stronger one works, or that of
  // the stronger caster, and of two alike the one with the lesser id, the same one on
  // every device.
  static bool _overrules(TokenEffect other, TokenEffect one) {
    if (identical(other, one) ||
        other.effect.spellId != one.effect.spellId ||
        other.needsUpkeep ||
        one.needsUpkeep) {
      return false;
    }

    final differences = [
      other.modifiers.weight - one.modifiers.weight,
      other.effect.magic - one.effect.magic,
      other.effect.spellpower - one.effect.spellpower,
      one.effect.id.compareTo(other.effect.id),
    ];
    return differences.firstWhere((one) => one != 0, orElse: () => 0) > 0;
  }
}
