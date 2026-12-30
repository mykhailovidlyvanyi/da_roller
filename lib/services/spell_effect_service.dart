//lib/services/spell_effect_service.dart

import 'dart:math';

import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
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
    final onFailure = failures == 0 ? null : rule.turn?.onFailure;
    final given = isResisted ? rule.resisted : onFailure ?? rule.modifiers;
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
  // upkeep, those that reach it from the tokens around it and the zones it stands in
  // included.
  static List<TokenEffect> effectsOn(BattleMap map, String tokenId) {
    final token = map.tokenById(tokenId);
    if (token == null || map.effects.isEmpty && map.zones.isEmpty) {
      return const [];
    }

    final found = <TokenEffect>[
      for (final effect in map.effects)
        if (spellEffectRules[effect.ruleId] case final rule?
            when _reaches(map, effect, rule, token))
          _resolve(map, effect, rule, token),
      for (final zone in map.zones)
        if (_givenIn(map, zone, token) case final modifiers?)
          _inZone(map, zone, token, modifiers),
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
            isFromZone: one.isFromZone,
            isOverruled: true,
          )
        else
          one,
    ];
  }

  // What [zone] changes for the token while it stands there. Null for nothing.
  static SpellModifiers? _givenIn(
    BattleMap map,
    SpellZone zone,
    BattleMapToken token,
  ) {
    final rule = spellZoneRules[zone.spellId];
    if (rule == null ||
        !map.isInZone(zone, token.cell) ||
        map.isShieldedFrom(zone, token.id)) {
      return null;
    }
    if (token.side == zone.casterSide) return rule.onAllies;

    return rule.testsStay && !zone.failedIds.contains(token.id)
        ? null
        : rule.onEnemies;
  }

  // Whether [zone] does something to the token now: changes anything for them there, or
  // waits for a roll because of them.
  static bool isUnder(BattleMap map, SpellZone zone, BattleMapToken token) =>
      map.zoneEvents.any((event) => event.isOfZone(zone, token.id)) ||
      map.roundsLeftOf(zone) != 0 && _givenIn(map, zone, token) != null;

  static TokenEffect _inZone(
    BattleMap map,
    SpellZone zone,
    BattleMapToken token,
    SpellModifiers modifiers,
  ) {
    final roundsLeft = map.roundsLeftOf(zone);

    return TokenEffect(
      effect: SpellEffect(
        castId: zone.castId,
        spellId: zone.spellId,
        step: zone.step,
        casterId: zone.casterId,
        targetId: token.id,
        magic: zone.magic,
        spellpower: zone.spellpower,
        span: zone.span,
        rounds: zone.rounds,
        endRound: zone.endRound,
        hasUpkeep: zone.hasUpkeep,
      ),
      modifiers: roundsLeft == 0 ? const SpellModifiers() : modifiers,
      casterName: map.tokenById(zone.casterId)?.label,
      roundsLeft: roundsLeft,
      isFromZone: true,
    );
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
        center.side == token.side &&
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

  // The auras of several casters may lie over each other, but one spell counts once:
  // the one on the token itself, or else the one with the lesser id, the same one on
  // every device. The help of an ally and the harm of an enemy both count.
  static bool _overrules(TokenEffect other, TokenEffect one) {
    if (identical(other, one) ||
        other.effect.spellId != one.effect.spellId ||
        other.needsUpkeep ||
        one.needsUpkeep ||
        other.modifiers.isOppositeOf(one.modifiers)) {
      return false;
    }

    return other.isFromAura == one.isFromAura
        ? other.effect.id.compareTo(one.effect.id) < 0
        : one.isFromAura;
  }
}
