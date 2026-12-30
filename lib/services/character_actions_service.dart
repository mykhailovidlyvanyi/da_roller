//lib/services/character_actions_service.dart

import 'dart:math';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/armor_penalty_service.dart';
import 'package:da_roller/services/character_spell_service.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/reload_cost_service.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

// Everything the character can do on its turn: the actions open to everyone
// and those of its weapons, talents, class powers and spells.
//
// An action the character does not have is left out. One it has but cannot
// take now is listed with the reason (see [ActionBlock]). What the app cannot
// know, such as whether an enemy is adjacent, is left to the player: the
// description tells the condition.
//
class CharacterActionsService {
  CharacterActionsService._();

  static const int healTargetNumber = 11;
  static const int mightyLanceMana = 2;
  static const int twoHandedPushDistance = 2;

  // [extraSpells] are those of an NPC the grimoire does not have, and
  // [speedOverride], here and below, the Speed its stat block sets.
  static List<GameAction> actions(
    Character character, {
    List<Spell> extraSpells = const [],
    int? speedOverride,
  }) {
    final speed = _speed(character, speedOverride);
    final actions = [
      ..._attacks(character, speed),
      ..._majorActions(character, speed),
      ..._minorActions(character, speed),
      ..._freeActions(character, speed),
      for (final spell in [
        ...CharacterSpellService.knownSpells(character),
        ...extraSpells,
      ])
        if (spell.castingTime == SpellCastingTime.majorAction) ofSpell(spell),
    ];

    if (!character.combat.isDying) return actions;

    return [for (final action in actions) _blocked(action, ActionBlock.dying)];
  }

  static List<GameAction> _attacks(Character character, int speed) {
    final melee = _meleeWeapon(character);
    final meleeBlock = _meleeBlock(character);
    final mainHandRanged = character.mainHandRangedWeapon;
    final pushDistance = _pushDistance(character, melee);
    final pushRankIds = _pushRankIds(pushDistance);

    return [
      GameAction(
        id: 'melee_attack',
        cost: ActionCost.major,
        block: meleeBlock,
        talentDescriptionIds: pushRankIds,
        attack: ActionAttack(weapon: melee, pushDistance: pushDistance),
      ),
      if (_offersImprovisedAttack(character))
        GameAction(
          id: 'improvised_attack',
          cost: ActionCost.major,
          attack: ActionAttack(weapon: EquipmentCatalog.improvisedWeapon),
        ),
      for (final weapon in _rangedWeapons(character))
        GameAction(
          id: _isInHands(character, weapon)
              ? 'ranged_attack'
              : 'put_away_ranged_attack',
          cost: ActionCost.major,
          block: _rangedBlock(character, weapon),
          attack: ActionAttack(weapon: weapon),
        ),
      GameAction(
        id: 'all_out_attack',
        cost: ActionCost.major,
        block: meleeBlock,
        talentDescriptionIds: pushRankIds,
        attack: ActionAttack(
          weapon: melee,
          damageBonus: 1,
          pushDistance: pushDistance,
        ),
        effects: const [CombatEffect(CombatEffectKind.allOutAttack)],
      ),
      GameAction(
        id: 'charge',
        cost: ActionCost.major,
        block: meleeBlock,
        talentDescriptionIds: pushRankIds,
        attack: ActionAttack(
          weapon: melee,
          attackBonus: 1,
          pushDistance: pushDistance,
        ),
        distance: character.combat.calculateCharge(speed),
      ),
      if (_hasPower(character, 'backstab'))
        GameAction(
          id: 'backstab',
          cost: ActionCost.major,
          openingTest: const ActionTest('dexterity_stealth'),
          block: meleeBlock,
          talentDescriptionIds: pushRankIds,
          isClassPower: true,
          attack: ActionAttack(
            weapon: melee,
            pushDistance: pushDistance,
            attackBonus: 2,
            extraDamageDice: 1,
            // The extra die is a d6, which cannot be rolled with a d3.
            rollsDamage: melee.damageDieSides == 6,
          ),
        ),
      if (_hasPower(character, 'rogue_dirty_fighting'))
        GameAction(
          id: 'rogue_dirty_fighting',
          cost: ActionCost.major,
          block: meleeBlock,
          talentDescriptionIds: pushRankIds,
          isClassPower: true,
          attack: ActionAttack(
            weapon: melee,
            rollsDamage: false,
            pushDistance: pushDistance,
          ),
        ),
      if (mainHandRanged != null &&
          mainHandRanged.id == EquipmentCatalog.arcaneLanceId &&
          _hasPower(character, 'mage_mighty_lance'))
        GameAction(
          id: 'mage_mighty_lance',
          cost: ActionCost.major,
          isClassPower: true,
          block:
              _rangedBlock(character, mainHandRanged) ??
              (character.combat.availableMana < mightyLanceMana
                  ? ActionBlock.notEnoughMana
                  : null),
          attack: ActionAttack(
            weapon: mainHandRanged,
            extraDamageDice: 1,
            manaCost: mightyLanceMana,
          ),
        ),
    ];
  }

  static List<GameAction> _majorActions(Character character, int speed) {
    return [
      GameAction(
        id: 'run',
        cost: ActionCost.major,
        block: character.combat.isProne ? ActionBlock.prone : null,
        distance: character.combat.calculateRun(speed),
      ),
      const GameAction(
        id: 'defend',
        cost: ActionCost.major,
        effects: [CombatEffect(CombatEffectKind.defend)],
      ),
      _heal(character),
      if (_hasTalent(character, 'command', TalentLevel.novice))
        GameAction(
          id: 'heroic_gesture',
          cost: ActionCost.major,
          effects: const [CombatEffect(CombatEffectKind.heroicGesture)],
          talentDescriptionIds: [_rankId('command', TalentLevel.novice)],
        ),
    ];
  }

  static List<GameAction> _minorActions(Character character, int speed) {
    final melee = _meleeWeapon(character);
    final meleeBlock = _meleeBlock(character);
    final pushDistance = _pushDistance(character, melee);
    final pushRankIds = _pushRankIds(pushDistance);
    final ranged = character.rangedWeaponInHands ?? character.equippedBow;

    return [
      GameAction(
        id: 'aim',
        cost: ActionCost.minor,
        effects: const [CombatEffect(CombatEffectKind.aim)],
        talentDescriptionIds: [
          if (ranged?.weaponGroup == WeaponGroup.bows &&
              _hasTalent(character, 'archery_style', TalentLevel.novice))
            _rankId('archery_style', TalentLevel.novice),
        ],
      ),
      ..._move(character, speed),
      if (_hasPower(character, 'warrior_quick_strike'))
        GameAction(
          id: 'warrior_quick_strike',
          cost: ActionCost.minor,
          block: meleeBlock,
          talentDescriptionIds: pushRankIds,
          isClassPower: true,
          attack: ActionAttack(
            weapon: melee,
            pushDistance: pushDistance,
            attackBonus: -2,
            damageBonus: -2,
            allowsExpertStrike: false,
          ),
        ),
      if (ranged != null && _hasPower(character, 'rogue_quick_shot'))
        GameAction(
          id: 'rogue_quick_shot',
          cost: ActionCost.minor,
          isClassPower: true,
          block: _rangedBlock(character, ranged),
          attack: ActionAttack(
            weapon: ranged,
            attackBonus: -2,
            damageBonus: -2,
          ),
        ),
      ..._offHandAttack(character),
      if (_hasPower(character, 'rogue_feint'))
        const GameAction(
          id: 'rogue_feint',
          cost: ActionCost.minor,
          isClassPower: true,
          test: ActionTest('communication_deception'),
        ),
      for (final weapon in _rangedWeapons(character))
        ..._reload(character, weapon),
      ..._fightingStyles(character),
      const GameAction(id: 'activate', cost: ActionCost.minor),
      const GameAction(
        id: 'guard_up',
        cost: ActionCost.minor,
        isBeforeMajorAction: true,
        effects: [
          CombatEffect(CombatEffectKind.guardUp),
          CombatEffect(CombatEffectKind.guardUp, amount: 2),
        ],
      ),
      const GameAction(
        id: 'stand_firm',
        cost: ActionCost.minor,
        effects: [CombatEffect(CombatEffectKind.standFirm)],
      ),
      const GameAction(
        id: 'press_the_attack',
        cost: ActionCost.minor,
        effects: [CombatEffect(CombatEffectKind.pressTheAttack)],
      ),
      _prepare(character),
      const GameAction(id: 'draw', cost: ActionCost.minor),
      // One action for everything in both hands, to keep the turn simple.
      if (character.equippedBow != null)
        character.isBowInHands
            ? const GameAction(
                id: 'put_bow_away',
                cost: ActionCost.minor,
                drawsBow: false,
              )
            : const GameAction(
                id: 'draw_bow',
                cost: ActionCost.minor,
                drawsBow: true,
              ),
      if (_hasTalent(character, 'spirit_magic', TalentLevel.novice))
        GameAction(
          id: 'sense_emotions',
          cost: ActionCost.minor,
          talentDescriptionIds: [_rankId('spirit_magic', TalentLevel.novice)],
        ),
    ];
  }

  // The Move and what can be done in place of half of it, unless a talent makes
  // that a free action.
  static List<GameAction> _move(Character character, int speed) {
    return [
      GameAction(
        id: 'move',
        cost: ActionCost.minor,
        movePart: MovePart.whole,
        distance: character.combat.hasHalfMoveLeft
            ? speed - _halfMove(speed)
            : speed,
      ),
      if (!_dropsFreely(character)) _dropOrStand(character, speed),
      if (!_mountsFreely(character)) _mountOrDismount(character, speed),
    ];
  }

  // How far the character can walk on the battle map now. Null out of an
  // encounter, where nobody counts.
  static MoveAllowance? moveAllowance(
    Character character, {
    int? speedOverride,
  }) {
    final combat = character.combat;
    if (!combat.isInEncounter) return null;
    final spells = ActiveSpellService.spellsInEffect(character);
    if (combat.isDying) return const MoveAllowance(move: 0, run: 0);

    final hasNoMajorAction = spells.forbiddingMajorActions.isNotEmpty;
    final speed = max(0, _speed(character, speedOverride));
    if (spells.forbiddingMoves.isNotEmpty) {
      // What is paid for already was allowed by the game master.
      return MoveAllowance(
        left: combat.metersLeft + _restOfHalfMove(combat, speed),
        leftOfRun: combat.runMetersLeft,
        move: 0,
        run: 0,
      );
    }
    final run = combat.isProne || spells.forbiddingRuns.isNotEmpty
        ? 0
        : max(0, combat.calculateRun(speed));

    final runInstead =
        !hasNoMajorAction &&
            combat.canMoveBecomeRun &&
            combat.majorActionsUsed == 0
        ? max(0, run - speed)
        : 0;

    return MoveAllowance(
      left: combat.metersLeft + _restOfHalfMove(combat, speed),
      leftOfRun: combat.runMetersLeft,
      move: speed,
      run: run,
      // The minor action comes back from a Move that becomes a Run. Once it
      // went on something else, walking takes the major one first.
      canMove: hasNoMajorAction
          ? combat.hasMinorAction && combat.minorActionsUsed == 0
          : runInstead > 0
          ? combat.minorActionsUsed <= 1
          : combat.hasMinorAction &&
                (run == 0 ||
                    combat.minorActionsUsed == 0 ||
                    combat.majorActionsUsed > 0),
      canRun: combat.hasMajorAction && !hasNoMajorAction,
      runInstead: runInstead,
    );
  }

  // The metres paid for this turn and how many of them are left to walk. Null
  // before any are, and out of an encounter.
  static ({int left, int paid})? metersThisTurn(
    Character character, {
    int? speedOverride,
  }) {
    final combat = character.combat;
    final rest = _restOfHalfMove(combat, _speed(character, speedOverride));
    final paid = combat.metersPaid + rest;
    if (!combat.isInEncounter || paid <= 0) return null;

    return (left: combat.metersLeft + rest, paid: paid);
  }

  // The other half went on standing up, mounting and the like.
  static int _restOfHalfMove(CharacterCombat combat, int speed) =>
      combat.hasHalfMoveLeft ? max(0, speed - _halfMove(speed)) : 0;

  static int _halfMove(int speed) => speed ~/ 2;

  static bool _dropsFreely(Character character) =>
      _hasTalent(character, 'quick_reflexes', TalentLevel.expert);

  static bool _mountsFreely(Character character) =>
      _hasTalent(character, 'riding', TalentLevel.novice);

  // The two take turns, as drawing the bow and putting it away do.
  static GameAction _dropOrStand(Character character, int speed) {
    final isFree = _dropsFreely(character);
    final isProne = character.combat.isProne;

    return GameAction(
      id: isProne ? 'stand_up' : 'drop_prone',
      cost: isFree ? ActionCost.free : ActionCost.minor,
      block: character.combat.isMounted ? ActionBlock.mounted : null,
      dropsProne: !isProne,
      movePart: isFree ? null : MovePart.half,
      distance: isFree ? null : _halfMove(speed),
      talentDescriptionIds: [
        if (isFree) _rankId('quick_reflexes', TalentLevel.expert),
      ],
    );
  }

  // The two take turns too. The rulebook gives no cost for dismounting, so it
  // is that of mounting.
  static GameAction _mountOrDismount(Character character, int speed) {
    final isFree = _mountsFreely(character);
    final isMounted = character.combat.isMounted;

    return GameAction(
      id: isMounted ? 'dismount' : 'mount',
      cost: isFree ? ActionCost.free : ActionCost.minor,
      block: character.combat.isProne ? ActionBlock.prone : null,
      mounts: !isMounted,
      movePart: isFree ? null : MovePart.half,
      distance: isFree ? null : _halfMove(speed),
      talentDescriptionIds: [
        if (isFree && !isMounted) _rankId('riding', TalentLevel.novice),
      ],
    );
  }

  static List<GameAction> _freeActions(Character character, int speed) {
    GameAction talentAction(String id, String talentId, TalentLevel level) {
      return GameAction(
        id: id,
        cost: ActionCost.free,
        talentDescriptionIds: [_rankId(talentId, level)],
      );
    }

    return [
      ..._offHandStuntAttack(character),
      ..._lightningAttacks(character),
      if (_dropsFreely(character)) _dropOrStand(character, speed),
      if (_mountsFreely(character)) _mountOrDismount(character, speed),
      if (_hasTalent(character, 'creation_magic', TalentLevel.novice))
        talentAction('light_orb', 'creation_magic', TalentLevel.novice),
      if (_hasTalent(character, 'primal_magic', TalentLevel.novice))
        talentAction('small_flame', 'primal_magic', TalentLevel.novice),
    ];
  }

  // Surgery makes it a minor action (Novice) that restores more (Expert and
  // Master).
  static GameAction _heal(Character character) {
    final surgery = CharacterTalentService.highestLevel(
      character.talents,
      'surgery',
    );

    return GameAction(
      id: 'heal',
      cost: surgery == null ? ActionCost.major : ActionCost.minor,
      test: ActionTest(
        'cunning_healing',
        targetNumber: healTargetNumber,
        healingMultiplier: switch (surgery) {
          TalentLevel.expert => 2,
          TalentLevel.master => 3,
          TalentLevel.novice || null => 1,
        },
      ),
      talentDescriptionIds: [if (surgery != null) _rankId('surgery', surgery)],
    );
  }

  // Free once per round with Quick Reflexes.
  static GameAction _prepare(Character character) {
    final isFree = _hasTalent(character, 'quick_reflexes', TalentLevel.novice);

    return GameAction(
      id: 'prepare',
      cost: isFree ? ActionCost.free : ActionCost.minor,
      isBeforeMajorAction: true,
      effects: const [CombatEffect(CombatEffectKind.prepare)],
      talentDescriptionIds: [
        if (isFree) _rankId('quick_reflexes', TalentLevel.novice),
      ],
    );
  }

  static List<GameAction> _offHandAttack(Character character) {
    if (!_hasTalent(character, 'dual_weapon_style', TalentLevel.master)) {
      return const [];
    }

    final weapon = character.equippedOffHandWeapon;

    return [
      GameAction(
        id: 'off_hand_attack',
        cost: ActionCost.minor,
        block: weapon == null
            ? ActionBlock.wrongWeapons
            : _offHandBlock(character, weapon),
        attack: weapon == null
            ? null
            : ActionAttack(
                weapon: weapon,
                halvesDamageAttribute: true,
                givesStuntPoints: false,
              ),
        talentDescriptionIds: [
          _rankId('dual_weapon_style', TalentLevel.master),
        ],
      ),
    ];
  }

  // The second attack of a stunt such as Lightning Attack. The stunt points
  // pay for it, so it takes nothing out of the turn, and it adds all of the
  // Strength, unlike the minor action above.
  static List<GameAction> _offHandStuntAttack(Character character) {
    final weapon = character.equippedOffHandWeapon;
    if (weapon == null) return const [];

    return [
      GameAction(
        id: 'off_hand_stunt_attack',
        cost: ActionCost.free,
        block: _offHandBlock(character, weapon),
        attack: ActionAttack(weapon: weapon, givesStuntPoints: false),
        talentDescriptionIds: [
          if (_hasTalent(character, 'dual_weapon_style', TalentLevel.expert))
            _rankId('dual_weapon_style', TalentLevel.expert),
        ],
      ),
    ];
  }

  // The second attack of Lightning Attack while Haste lets it be bought several
  // times a round, see SpellModifiers.lightningAttackCost.
  static List<GameAction> _lightningAttacks(Character character) {
    final isHasted = ActiveSpellService.spellsInEffect(character)
        .any((one) => one.modifiers.lightningAttackCost != null);
    if (!isHasted) return const [];

    final ranged = character.rangedWeaponInHands;
    final melee = _meleeWeapon(character);

    return [
      GameAction(
        id: 'lightning_attack',
        cost: ActionCost.free,
        block: ranged == null
            ? _meleeBlock(character)
            : _rangedBlock(character, ranged),
        attack: ActionAttack(weapon: ranged ?? melee, givesStuntPoints: false),
      ),
    ];
  }

  static ActionBlock? _offHandBlock(Character character, MeleeWeapon weapon) {
    if (character.isBowInHands) return ActionBlock.weaponNotDrawn;

    return _isUsable(character, weapon) ? null : ActionBlock.weaponNotUsable;
  }

  static List<GameAction> _reload(Character character, RangedWeapon weapon) {
    final reloadCost = ReloadCostService.of(weapon, character.talents);
    if (reloadCost == null) return const [];

    final talentId = reloadCost.talentId;

    return [
      GameAction(
        id: _isInHands(character, weapon) ? 'reload' : 'put_away_reload',
        cost: reloadCost.cost,
        reloads: weapon,
        block: !_isInHands(character, weapon)
            ? ActionBlock.weaponNotDrawn
            : _isLoaded(character, weapon)
            ? ActionBlock.alreadyLoaded
            : _hasAmmunition(character, weapon)
            ? null
            : ActionBlock.noAmmunition,
        talentDescriptionIds: [
          if (talentId != null) _rankId(talentId, ReloadCostService.fasterFrom),
        ],
      ),
    ];
  }

  // Styles turned on with the Activate action.
  static List<GameAction> _fightingStyles(Character character) {
    final singleWeapon = CharacterTalentService.highestLevel(
      character.talents,
      'single_weapon_style',
    );

    GameAction style(
      String id,
      List<String> descriptionIds, {
      required List<CombatEffectKind> kinds,
      required bool fits,
    }) {
      return GameAction(
        id: id,
        cost: ActionCost.minor,
        block: fits ? null : ActionBlock.wrongWeapons,
        effects: kinds.map(CombatEffect.new).toList(),
        talentDescriptionIds: descriptionIds,
      );
    }

    return [
      if (singleWeapon != null)
        style(
          'single_weapon_stance',
          [
            _rankId('single_weapon_style', TalentLevel.novice),
            if (singleWeapon != TalentLevel.novice)
              _rankId('single_weapon_style', TalentLevel.expert),
          ],
          kinds: const [CombatEffectKind.singleWeapon],
          fits: CombatEffectService.fitsSingleWeapon(character),
        ),
      if (_hasTalent(character, 'dual_weapon_style', TalentLevel.novice))
        style(
          'dual_weapon_stance',
          [_rankId('dual_weapon_style', TalentLevel.novice)],
          kinds: const [
            CombatEffectKind.dualWeaponAttack,
            CombatEffectKind.dualWeaponDefence,
          ],
          fits: CombatEffectService.fitsDualWeapon(character),
        ),
      if (_hasTalent(character, 'polearm_style', TalentLevel.expert))
        style(
          'polearm_stance',
          [_rankId('polearm_style', TalentLevel.expert)],
          kinds: const [CombatEffectKind.polearm],
          fits: CombatEffectService.fitsPolearm(character),
        ),
    ];
  }

  // SpellCasting tells whether the Mana is enough, as the cost depends on the
  // power step.
  static GameAction ofSpell(Spell spell) =>
      GameAction(id: 'spell.${spell.id}', cost: ActionCost.major, spell: spell);

  static GameAction _blocked(GameAction action, ActionBlock block) {
    return GameAction(
      id: action.id,
      cost: action.cost,
      block: block,
      attack: action.attack,
      test: action.test,
      openingTest: action.openingTest,
      spell: action.spell,
      reloads: action.reloads,
      effects: action.effects,
      drawsBow: action.drawsBow,
      mounts: action.mounts,
      dropsProne: action.dropsProne,
      movePart: action.movePart,
      distance: action.distance,
      isBeforeMajorAction: action.isBeforeMajorAction,
      isClassPower: action.isClassPower,
      talentDescriptionIds: action.talentDescriptionIds,
    );
  }

  // The melee weapon of the main hand, put away or not. One that cannot be
  // used now counts as an improvised weapon, as in the slots of the hero, and
  // so does a ranged weapon the character hits with.
  static MeleeWeapon _meleeWeapon(Character character) {
    final weapon = character.equippedMeleeWeapon;
    final hitsWithRanged =
        character.equippedThrownWeapon != null ||
        (character.isBowInHands && weapon.id == character.unarmedWeapon.id);

    return _isUsable(character, weapon) && !hitsWithRanged
        ? weapon
        : EquipmentCatalog.improvisedWeapon;
  }

  // Not when the melee attack is always made with an improvised weapon. With
  // empty hands it is there whether the bow is drawn or not, so that the list
  // keeps its length when the sets change over.
  static bool _offersImprovisedAttack(Character character) =>
      character.equippedThrownWeapon == null &&
      _isUsable(character, character.equippedMeleeWeapon);

  // Two-Handed Style (Novice) moves the target of a hit. The player moves it:
  // the app only reminds of it.
  static int? _pushDistance(Character character, MeleeWeapon weapon) =>
      weapon.isTwoHanded &&
          _hasTalent(character, 'two_handed_style', TalentLevel.novice)
      ? twoHandedPushDistance
      : null;

  static List<String> _pushRankIds(int? pushDistance) => [
    if (pushDistance != null) _rankId('two_handed_style', TalentLevel.novice),
  ];

  // An improvised weapon is always at hand.
  static ActionBlock? _meleeBlock(Character character) =>
      character.isBowInHands &&
          _meleeWeapon(character).id != EquipmentCatalog.improvisedWeaponId
      ? ActionBlock.weaponNotDrawn
      : null;

  static bool _isUsable(Character character, Weapon weapon) =>
      weapon.isUsable(isMounted: character.combat.isMounted);

  // Those of both sets, the main hand first. The one put away stays in the
  // lists too, blocked: they keep their length when the sets change over, so
  // that the sheet does not jump.
  static List<RangedWeapon> _rangedWeapons(Character character) => [
    ?character.mainHandRangedWeapon,
    ?character.equippedBow,
  ];

  static bool _isInHands(Character character, RangedWeapon weapon) =>
      weapon.id == character.rangedWeaponInHands?.id;

  static ActionBlock? _rangedBlock(Character character, RangedWeapon weapon) {
    if (!_isInHands(character, weapon)) return ActionBlock.weaponNotDrawn;
    if (!_isUsable(character, weapon)) return ActionBlock.weaponNotUsable;
    if (!_hasAmmunition(character, weapon)) return ActionBlock.noAmmunition;

    return _isLoaded(character, weapon) ? null : ActionBlock.notLoaded;
  }

  static bool _isLoaded(Character character, RangedWeapon weapon) =>
      weapon.isLoaded(character.combat.unloadedWeaponIds);

  static bool _hasAmmunition(Character character, RangedWeapon weapon) {
    final ammunitionId = character.equipment.equippedAmmunitionId;
    final ammunition = character.inventory.ammunitionStorage.stacks
        .where((stack) => stack.id == ammunitionId)
        .firstOrNull;

    return weapon.canShoot(ammunition);
  }

  // The same Speed as in the combat block.
  static int _speed(Character character, int? override) {
    final combat = character.combat;
    final spells = ActiveSpellService.spellsInEffect(character);
    final custom = combat.customValue(CombatStat.speed);
    final dexterity = character.attributes
        .firstWhere((attribute) => attribute.name == 'DEXTERITY')
        .value;
    final base = override != null
        ? override + spells.total((m) => m.attribute('DEXTERITY'))
        : combat.calculateSpeed(
                race: character.info.race,
                dexterity: dexterity,
                armorPenalty: ArmorPenaltyService.speedPenalty(character),
              ) -
              custom;
    final speed = base + spells.total((m) => m.speed);

    return spells
            .speedChanges(speed, dexterity: dexterity)
            .fold(speed, (sum, one) => sum + one.change) +
        custom;
  }

  static bool _hasTalent(
    Character character,
    String talentId,
    TalentLevel level,
  ) => CharacterTalentService.hasLevel(character.talents, talentId, level);

  static bool _hasPower(Character character, String powerId) =>
      ClassLevelPowerService.sheetPowers(character)
          .any((power) => power.id == powerId);

  static String _rankId(String talentId, TalentLevel level) =>
      'talent.$talentId.${level.name}';
}
