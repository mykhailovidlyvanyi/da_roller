//lib/widgets/character/character_controller.dart

import 'dart:math';

import 'package:collection/collection.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/turn_runner.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/actions/spent_action.dart';
import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/data/l10n/resistance/resistance_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:uuid/uuid.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_target.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/table/cast_test.dart';
import 'package:da_roller/services/magic_mishap_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/services/action_reach_service.dart';
import 'package:da_roller/services/active_spell_service.dart';

import 'package:da_roller/screens/level_up_screen.dart';
import 'package:da_roller/services/character_spell_service.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/dual_weapon_service.dart';
import 'package:da_roller/services/equipment_slot_service.dart';
import 'package:da_roller/services/character_level_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/recovery_service.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/expert_strike_service.dart';
import 'package:da_roller/services/character_background_service.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/shield_defence_service.dart';
import 'package:da_roller/services/armor_penalty_service.dart';
import 'package:da_roller/services/target_stats_service.dart';
import 'package:da_roller/services/spent_action_service.dart';
import 'package:da_roller/widgets/character/actions_section/actions_section.dart';
import 'package:da_roller/widgets/character/actions_section/awaited_actions.dart';
import 'package:da_roller/widgets/character/actions_section/turn_controls.dart';
import 'package:da_roller/widgets/battle_map/initiative_strip.dart';
import 'package:da_roller/widgets/character/attributes/compact_attributes_panel.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';
import 'package:da_roller/widgets/character/spells/grimoire_panel.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';

// The hero as they are now and their turn for the battle map: the folded
// attributes column of the sheet, without the arrow, the buttons of the turn, the roll that
// joins the fight on the map and the end and the rewind of the turn in it, the lists of the actions as they are on the sheet, which tell the
// zones their highlighted action reaches, see ActionReachService and
// ActionsSection.onHighlight, and take only the actions that reach the
// target, the turn they are in, how far the hero can walk,
// null out of an encounter, what to do once they walked, and whether the
// grimoire is open over the map, so Back closes it and not the map.
typedef HeroTurn = ({
  Character character,
  ValueChanged<CharacterCombat> onCombatChanged,
  Widget attributes,
  Widget controls,
  InitiativeButton? initiative,
  TurnEnd? onEndTurn,
  TurnRewind? onRewind,
  ActionPanelBuilder actionList,
  int turnNumber,
  MoveAllowance? moveAllowance,
  ValueChanged<int> onWalked,
  bool isGrimoireOpen,
});

class CharacterController extends StatefulWidget {
  final Character character;
  final ValueChanged<Character> onCharacterChanged;
  final RollDice onRoll;

  // Called when the player leaves the level up screen with Level up.
  final VoidCallback? onLeveledUp;

  // Whether the attributes column is folded into the narrow panel, and how
  // to fold or unfold it. Kept above the sheet: overlays need the width.
  final bool attributesFolded;
  final ValueChanged<bool>? onAttributesFoldedChanged;

  // Height of the bottom of the sheet that the dice panel covers. The
  // grimoire stays above it.
  final double coveredHeight;

  // Lays the sheet out together with the battle map, which needs the turn of
  // the hero. Only the sheet when null.
  final Widget Function(Widget sheet, HeroTurn turn)? layoutBuilder;

  // Called when the grimoire over the battle map opens or closes, for what the
  // screen shows above it.
  final ValueChanged<bool>? onMapGrimoireChanged;

  const CharacterController({
    super.key,
    required this.character,
    required this.onCharacterChanged,
    required this.onRoll,
    this.onLeveledUp,
    this.attributesFolded = false,
    this.onAttributesFoldedChanged,
    this.coveredHeight = 0,
    this.layoutBuilder,
    this.onMapGrimoireChanged,
    this.header,
    this.abilitiesExtra,
    this.extraSpells = const [],
    this.defenceOverride,
    this.speedOverride,
    this.armorRatingOverride,
    this.statsOf,
    this.isTargetHere,
    this.asksForHit,
    this.onAskForHit,
    this.answerTo,
    this.onTargetHit,
    this.testHighlight = TestHighlight.none,
    this.onRequestTest,
    this.castTestOf,
    this.castSecondaryTestsOf,
    this.onSpellTestsClosed,
    this.onTargetsHit,
    this.onTurnReset,
    this.onEncounterEnd,
    this.turnRolls,
    this.sharedTurn,
    this.isTargetDown,
    this.canCancelCast,
    this.awaitedTargetsOf,
    this.onRollCancelled,
    this.onAttackMoved,
    this.actorCell,
    this.onReturnToken,
  });

  // What was rolled this turn, when it outlives this sheet, as for the copies
  // of an NPC. The sheet keeps its own when null.
  final TurnRolls? turnRolls;

  // The turn in the fight on the battle map, see EncounterTurnsController. Null
  // when the character counts the turns by themselves.
  final SharedTurn? sharedTurn;

  // What the tests against the hero ask them to roll, lit in the folded
  // attributes column.
  final TestHighlight testHighlight;

  // Asks [target], a hero or an NPC, for the test of [spell], cast with [spellpower]
  // and [castDragonDie], and returns the id of the request, or null when none
  // was made. A secondary target, see Spell.secondaryTargets, is asked apart
  // from the first one.
  final String? Function(
    Spell spell,
    RollTarget target,
    int spellpower,
    int? castDragonDie, {
    bool isSecondary,
  })?
  onRequestTest;

  // The test the target of the last cast of a spell, by its id, was asked
  // for, or null. It outlives this sheet, which a switch to another hero of
  // the device closes, so the damage of the cast still waits for the test
  // when the hero comes back.
  final CastTest? Function(String spellId)? castTestOf;

  // Like castTestOf, the tests of the secondary targets of
  // the last cast of a spell.
  final List<CastTest> Function(String spellId)? castSecondaryTestsOf;

  // The tests of the last cast of a spell, by its id, are over: the spell is
  // cast again (all of them), or the damage of its first target
  // ([secondary] false) or of the others (true) is rolled.
  final void Function(String spellId, {bool? secondary})? onSpellTestsClosed;

  // Called with the damage each of [hits] takes from one roll, as the
  // secondary targets of a spell share one, to take it off their Health.
  final void Function(List<TargetHit> hits, {required bool isPenetrating})?
  onTargetsHit;

  // A new turn of the hero: the tests of their casts that are settled are over.
  final VoidCallback? onTurnReset;

  // The end of the encounter: all the tests they asked for are given up.
  final VoidCallback? onEncounterEnd;

  // Whether the target of an attack is dead or gone, so the roll may go to
  // another one.
  final bool Function(RollTarget target)? isTargetDown;

  // Whether a cast, by the tests it asked for, may still be taken back, and the
  // names of the targets of the last cast of a spell who have to roll.
  final bool Function(List<String> testIds)? canCancelCast;
  final List<String> Function(String spellId)? awaitedTargetsOf;

  // An attack, with its TurnAttack.id, or a cast was taken back.
  final void Function(DiceRollResult result, {String? attackId})?
  onRollCancelled;

  // The attack of [result] was moved to another target and asks for a new
  // answer.
  final void Function(DiceRollResult result, AttackRolled attack)?
  onAttackMoved;

  // Where the token of the hero stands on the battle map, and what puts it back
  // there and tells whether it went.
  final HexCell? Function()? actorCell;
  final void Function(HexCell cell, void Function(bool isBack) onSettled)?
  onReturnToken;

  // What protects the token an attack is made against, see TargetStats. An
  // attack on a target with no stats, such as a hero, is left to the GM: it
  // may always hit.
  final TargetStats? Function(RollTarget target)? statsOf;

  // Whether another device has to tell if an attack on the target hits: then
  // the attack goes to [onAskForHit], and the answer comes from [answerTo].
  final bool Function(RollTarget target)? asksForHit;
  final ValueChanged<AttackRolled>? onAskForHit;
  final ({bool? isHit})? Function(String attackId)? answerTo;

  // The damage button skips the attacks on those who have left the map.
  final IsTargetHere? isTargetHere;

  // Called with the damage of a hit or of a cast that hit, rolled against
  // the target of the roll, to take it off the Health of the target.
  // [attackId] is TurnAttack.id, null for a spell.
  final void Function(
    DiceRollResult damage, {
    required bool isPenetrating,
    String? attackId,
  })?
  onTargetHit;

  // What a game master's NPC changes on the sheet, see CharacterSheet: its
  // own header and powers, its custom spells, and the Defence, Speed and
  // Armor Rating of its stat block when they are set by hand.
  final Widget? header;
  final Widget? abilitiesExtra;
  final List<Spell> extraSpells;
  final int? defenceOverride;
  final int? speedOverride;
  final int? armorRatingOverride;

  @override
  State<CharacterController> createState() => _CharacterControllerState();
}

class _CharacterControllerState extends State<CharacterController> {
  late Character _character;

  late final TurnRolls _rolls = widget.turnRolls ?? TurnRolls();

  // The open grimoire and the spell it opened on, null for the first one. It
  // is over the sheet or over the battle map, wherever it was opened.
  ({String? spellId, bool isOverMap})? _grimoire;

  // The resistance the player turned on for the next test, by its id.
  String? _activeResistanceId;

  RollEffect? get _resistanceEffect {
    final resistance = CharacterBackgroundService.resistances(_character)
        .where((resistance) => resistance.id == _activeResistanceId)
        .firstOrNull;
    if (resistance == null) return null;

    final languageCode = Localizations.localeOf(context).languageCode;

    return (
      name: context.l10n.resistanceTo(
        getResistanceName(resistance.id, languageCode),
      ),
      bonus: resistance.bonus,
      extraDice: 0,
    );
  }

  // Attacks, spellcasting and initiative resist nothing.
  static bool _canResist(DiceRoll roll) =>
      roll.subject is AttributeRollSubject || roll.subject is FocusRollSubject;

  @override
  void initState() {
    super.initState();
    _character = widget.character;
    _rolls.onTokenBack = _takeTokensBack;
    if (_rolls.tokensBack.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _takeTokensBack());
    }
  }

  @override
  void dispose() {
    // The next sheet of the hero may be there already.
    if (_rolls.onTokenBack == _takeTokensBack) _rolls.onTokenBack = null;
    super.dispose();
  }

  // Gives the actions of the cancelled Charges back.
  void _takeTokensBack() {
    if (!mounted || _rolls.tokensBack.isEmpty) return;

    final combat = _character.combat;
    for (final spent in _rolls.tokensBack) {
      SpentActionService.refundAction(combat, spent, _rolls, isBack: true);
    }
    _rolls.tokensBack.clear();
    _updateCombat(combat);
  }

  @override
  void didUpdateWidget(covariant CharacterController oldWidget) {
    super.didUpdateWidget(oldWidget);

    // A new character, or one the screen changed itself, such as the Mana a
    // magic mishap takes.
    if (!identical(oldWidget.character, widget.character)) {
      _character = widget.character;
    }
  }

  void _updateCharacter(Character character) {
    setState(() {
      _character = character;
    });

    widget.onCharacterChanged(_character);
  }

  void _updateCharacterInfo(CharacterInfo info) {
    _updateCharacter(_character.copyWith(info: info));
  }

  // The level up screen saves nothing itself: it returns the raised
  // character on Level up and null otherwise.
  Future<void> _openLevelUp() async {
    final start = _character;
    final raised = await LevelUpScreen.open(context, character: start);

    if (raised == null || !mounted) return;

    _updateCharacter(
      CharacterLevelService.withLevelsOf(_character, raised, start: start),
    );
    widget.onLeveledUp?.call();
  }

  void _updateAttributes(List<CharacterAttribute> attributes) {
    _updateCharacter(
      DualWeaponService.freeBlockedOffHand(
        _character.copyWith(attributes: attributes),
      ),
    );
  }

  // An edited weapon may now exclude the shield or the off-hand weapon, or
  // belong in another slot, so all are checked.
  void _updateInventory(CharacterInventory inventory) {
    _updateCharacter(
      DualWeaponService.freeBlockedOffHand(
        CharacterEquipmentService.takeOffShieldBlockedByWeapon(
          CharacterEquipmentService.takeOffMisplacedWeapons(
            _character.copyWith(inventory: inventory),
          ),
        ),
      ),
    );
  }

  void _updateEquipment(CharacterEquipment equipment) {
    _updateCharacter(_character.copyWith(equipment: equipment));
  }

  // An equipped weapon that leaves no hand free takes the shield off.
  void _updateWeaponEquipment(CharacterEquipment equipment) {
    _updateCharacter(
      CharacterEquipmentService.takeOffShieldBlockedByWeapon(
        _character.copyWith(equipment: equipment),
      ),
    );
  }

  void _updateMoney(CharacterMoney money) {
    _updateCharacter(_character.copyWith(money: money));
  }

  void _updateCombat(CharacterCombat combat) {
    _updateCharacter(_character.copyWith(combat: combat));
  }

  // One hour of rest or meditation: 1d6 + Magic Mana, rolled on the dice
  // panel.
  Future<void> _restManaForHour() async {
    if (_character.combat.maxMana == null) return;

    final result = await widget.onRoll(
      DiceRoll(
        type: DiceRollType.simple1d6roll,
        diceCount: CharacterMana.diceCount,
        targetDieIndex: 0,
        subject: const RestManaRollSubject(),
        modifier: CharacterLevelService.attributeValue(
          _character,
          CharacterMana.attributeName,
        ),
        // The modifier is Magic, so the panel names it, not Mana.
        modifierLabel: getAttributeName(
          CharacterMana.attributeName,
          Localizations.localeOf(context).languageCode,
        ),
      ),
    );

    if (result == null || !mounted) return;

    // The character may have changed during the roll.
    final combat = _character.combat;
    combat.restoreMana(RecoveryService.restManaPerHour(result.total));
    _updateCombat(combat);
  }

  void _updateAmmunitionStorage(AmmunitionStorage storage) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final equippedAmmunitionId = equipment.equippedAmmunitionId;

    final shouldUnequipAmmunition =
        equippedAmmunitionId != null &&
        !storage.stacks.any((stack) => stack.id == equippedAmmunitionId);

    _updateCharacter(
      _character.copyWith(
        inventory: inventory.copyWith(ammunitionStorage: storage),
        equipment: shouldUnequipAmmunition
            ? equipment.copyWith(clearEquippedAmmunitionId: true)
            : equipment,
      ),
    );
  }

  // What the actions and the spells in effect add to [roll]. The sheet shows
  // the same.
  List<RollEffect> _effectsOn(DiceRoll roll) {
    final languageCode = Localizations.localeOf(context).languageCode;

    final resistance = _canResist(roll) ? _resistanceEffect : null;

    return [
      ?resistance,
      ...CombatEffectService.rollEffects(
        // Stay Aware looks at the other bonuses of the roll.
        roll.withEffects([?resistance]),
        character: _character,
        nameOf: (effect) => getCombatEffectName(effect.kind, languageCode),
      ),
      ...ActiveSpellService.rollEffects(
        roll,
        character: _character,
        nameOf: (spell) => getSpellName(spell, languageCode),
      ),
    ];
  }

  // Every roll of the sheet goes through here, so the effects of actions count
  // whichever block it was made from.
  // [onRolled] comes before the roll changes anything on the sheet.
  Future<DiceRollResult?> _roll(
    DiceRoll roll, {
    ValueChanged<DiceRollResult>? onRolled,
  }) async {
    final languageCode = Localizations.localeOf(context).languageCode;

    final result = await widget.onRoll(
      roll
          .withEffects(_effectsOn(roll))
          .withStuntPoints(
            OwnBonusService.stuntPoints(
              _character,
              roll,
              powerName: (id) => getClassPowerName(id, languageCode),
              spellName: (spell) => getSpellName(spell, languageCode),
            ),
          ),
    );

    // Nothing was rolled while other dice were still rolling.
    if (result == null || !mounted) return result;

    onRolled?.call(result);
    if (CombatEffectService.isTest(roll)) _rolls.testsMade++;

    if (_activeResistanceId != null && _canResist(roll)) {
      setState(() => _activeResistanceId = null);
    }

    if (CombatEffectService.isTest(roll)) {
      final combat = _character.combat..endNextTestEffects();
      if (CombatEffectService.isAction(roll)) combat.endNextActionEffects();
      final cast = ActiveSpellService.fromCastingRoll(result, _character);

      if (cast != null) ActiveSpellService.start(cast, _character);
      _updateCombat(combat);
    }

    return result;
  }

  // Takes an action of the actions block: makes its roll, if it has one, then
  // takes the action out of the turn and starts its effect.
  Future<DiceRollResult?> _performAction(
    GameAction action, {
    DiceRoll? roll,
    CombatEffect? effect,
    int manaCost = 0,
  }) async {
    if (manaCost > _character.combat.availableMana) return null;

    DiceRollResult? result;
    CharacterCombat? before;
    ({String? ammunitionId, String? unloadedWeaponId})? shot;
    TurnAttack Function(SpentAction spent)? asked;

    if (roll != null) {
      final attack = action.attack;
      final expertStrike = attack != null && attack.takesExpertStrike
          ? _expertStrike ?? 0
          : 0;
      // An attack on a target with stats hits on its Defence.
      final target = roll.target;
      final askedId =
          attack != null &&
              target != null &&
              (widget.asksForHit?.call(target) ?? false)
          ? const Uuid().v4()
          : null;
      final made = attack == null
          ? roll
          : askedId != null
          ? roll.asAskedAttack(askedId)
          : roll.withTargetNumber(
              _statsOf(roll.target)
                  ?.defenceAgainst(isMelee: attack.weapon is MeleeWeapon),
              isHidden: true,
            );

      result = attack?.weapon is RangedWeapon
          ? await _rollRangedAttack(
              made,
              onRolled: (_) => before = _character.combat.copyWith(),
              onShot: (spent) => shot = spent,
            )
          : await _roll(
              made,
              onRolled: (_) => before = _character.combat.copyWith(),
            );

      if (result == null || !mounted) return result;
      if (askedId != null) {
        asked = (spent) => TurnAttack.asked(
          id: askedId,
          key: ActionsSection.attackKey(action),
          target: target,
          expertStrike: expertStrike,
          spent: spent,
          isMelee: attack!.weapon is MeleeWeapon,
        );
        widget.onAskForHit?.call(
          AttackRolled(
            attackId: askedId,
            target: target!,
            total: result.total,
            isMelee: attack!.weapon is MeleeWeapon,
          ),
        );
      } else if (attack != null) {
        _rolls.attacks.add(
          TurnAttack(
            key: ActionsSection.attackKey(action),
            target: roll.target,
            isHit: result.isSuccess,
            expertStrike: expertStrike,
          ),
        );
      }
    }

    final combat = _character.combat..spendMana(manaCost);
    if (action.movePart case final part?) {
      combat.useMove(part);
    } else {
      combat.useAction(action.cost);
    }
    // Walked on the battle map afterwards. Half of a Move is counted by itself.
    if (action.movePart != MovePart.half) {
      if (action.distance case final distance?) {
        combat.payMeters(distance, action.cost);
      }
    }
    if (action.reloads case final weapon?) combat.reloadWeapon(weapon.id);
    if (action.mounts case final isMounted?) combat.isMounted = isMounted;
    if (action.dropsProne case final isProne?) combat.isProne = isProne;
    if (CharacterActionsService.moveAllowance(
          _character,
          speedOverride: widget.speedOverride,
        )
        case final allowance?) {
      combat.settleMove(allowance);
    }
    // An object of its own: that of the action is the same for every attack, and
    // a cancelled one must not end the effect of the next, see
    // SpentActionService.
    if (effect != null) {
      combat.addEffect(CombatEffect(effect.kind, amount: effect.amount));
    }
    if (effect?.kind == CombatEffectKind.prepare) combat.endTurn();
    _rolls.actionsMade++;
    if (asked != null) {
      _rolls.attacks.add(
        asked(
          _spentOn(
            result!,
            before!,
            unloadedWeaponId: shot?.unloadedWeaponId,
            ammunitionId: shot?.ammunitionId,
            isCharge: action.distance != null,
          ),
        ),
      );
    }
    _updateCharacter(
      _character.copyWith(
        combat: combat,
        equipment: _character.equipment.copyWith(isBowInHands: action.drawsBow),
      ),
    );

    return result;
  }

  // What the action of [result] took, now that it is done.
  SpentAction _spentOn(
    DiceRollResult result,
    CharacterCombat before, {
    String? unloadedWeaponId,
    String? ammunitionId,
    bool isCharge = false,
    List<String> testIds = const [],
  }) => SpentAction(
    result: result,
    before: before,
    after: _character.combat.copyWith(),
    turnNumber: _rolls.turnNumber,
    roundsPassed: _rolls.roundsPassed,
    actionsMade: _rolls.actionsMade,
    testsMade: _rolls.testsMade,
    unloadedWeaponId: unloadedWeaponId,
    ammunitionId: ammunitionId,
    isCharge: isCharge,
    testIds: testIds,
    cell: widget.actorCell?.call(),
  );

  // Takes back an attack that has no answer yet. One that hit an earlier target
  // gives nothing back.
  void _cancelAttack(TurnAttack attack, {bool returnsToken = true}) {
    _settleAttacks();
    final spent = attack.spent;
    if (spent == null || !_rolls.attacks.cancel(attack)) return;

    if (attack.wasAnswered) {
      widget.onRollCancelled?.call(spent.result, attackId: attack.id);
      return;
    }
    _refund(spent, attackId: attack.id, returnsToken: returnsToken);
  }

  bool _canCancelCast(SpentAction cast) =>
      widget.canCancelCast?.call(cast.testIds) ?? false;

  // Takes back the last cast of [spellId] while no target has rolled. False when
  // it is too late.
  bool _cancelCast(String spellId) {
    final spent = _rolls.casts[spellId];
    if (spent == null || !_canCancelCast(spent)) return false;

    widget.onSpellTestsClosed?.call(spellId);
    _rolls.forgetCast(spellId);
    _refund(spent);
    return true;
  }

  void _refund(
    SpentAction spent, {
    String? attackId,
    bool returnsToken = true,
  }) {
    widget.onRollCancelled?.call(spent.result, attackId: attackId);

    final combat = _character.combat;
    final cell = spent.cell;
    final cellNow = widget.actorCell?.call();
    final isAway = cell != null && cellNow != null && cellNow != cell;
    final walksBack =
        returnsToken &&
        cell != null &&
        widget.onReturnToken != null &&
        SpentActionService.canWalkBack(combat, spent, _rolls, isAway: isAway);

    final refunded = SpentActionService.refund(_character, spent, _rolls);
    if (!walksBack) {
      SpentActionService.refundAction(combat, spent, _rolls, isAway: isAway);
    }
    _updateCharacter(refunded);
    if (!walksBack) return;

    var isRefunded = false;
    widget.onReturnToken!(cell, (isBack) {
      if (!isBack || isRefunded) return;

      isRefunded = true;
      _rolls.addTokenBack(spent);
    });
  }

  // The encounter is over, so nobody waits any more. The tokens stay.
  void _cancelAwaited() {
    for (final attack in _rolls.attacks.awaited) {
      _cancelAttack(attack, returnsToken: false);
    }
    _rolls.casts.keys.toList().forEach(_cancelCast);
    widget.onEncounterEnd?.call();
  }

  void _moveAttack(TurnAttack attack, RollTarget target) {
    final spent = attack.spent;
    final moved = _rolls.attacks.move(attack, target);
    if (spent == null || moved == null) return;

    setState(() {});
    widget.onAttackMoved?.call(
      spent.result,
      AttackRolled(
        attackId: moved.id,
        target: target,
        total: spent.result.total,
        isMelee: moved.isMelee,
        replacedIds: moved.replacedIds,
      ),
    );
  }

  // Whose answer the attacks and the casts wait for.
  List<AwaitedAction> _awaitedActions(List<Spell> spells) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    String nameOf(String spellId) =>
        switch (spells.firstWhereOrNull((spell) => spell.id == spellId)) {
          final spell? => getSpellName(spell, languageCode),
          null => spellId,
        };

    return [
      for (final attack in _rolls.attacks.awaited)
        if (attack.target case final target?)
          (
            id: attack.id,
            text: target.characterId == null
                ? l10n.attackAwaitsGm(target.name)
                : l10n.attackAwaitsPlayer(target.name),
            onCancel: attack.wasAnswered ? null : () => _cancelAttack(attack),
          ),
      for (final MapEntry(key: spellId, value: spent) in _rolls.casts.entries)
        if ((
              widget.awaitedTargetsOf?.call(spellId) ?? const <String>[],
              _canCancelCast(spent),
            )
            case (final names, final canCancel)
            when names.isNotEmpty || canCancel)
          (
            id: spent.result.id,
            text: names.isEmpty
                ? l10n.castTargetGone(nameOf(spellId))
                : l10n.castAwaitsTests(nameOf(spellId), names.join(', ')),
            onCancel: canCancel ? () => _cancelCast(spellId) : null,
          ),
    ];
  }

  // The only way a spell is cast, whichever block it was made from. A failed
  // cast spends the Mana and the action too.
  Future<void> _cast(
    Spell spell, {
    RollTarget? target,
    List<RollTarget> secondaries = const [],
  }) async {
    final l10n = context.l10n;

    // On the map the power step pays for the secondary targets that are
    // there, no more, see Spell.secondaryTargets.
    if (spell.secondaryTargets != null && target != null) {
      final maxStep = spell.maxStep;
      _rolls.spellSteps[spell.id] = maxStep == null
          ? secondaries.length
          : min(secondaries.length, maxStep);
    }

    final casting = _casting;
    if (casting.blockOf(spell) != null) return;

    // What the cast pays for. The targets may change while the dice roll.
    final manaCost = casting.costOf(spell);
    final hasSecondaries =
        spell.secondaryTargets != null && casting.stepOf(spell) > 0;
    final arcs = hasSecondaries
        ? secondaries.take(casting.stepOf(spell)).toList()
        : const <RollTarget>[];
    CharacterCombat? before;
    final result = await _roll(
      casting
          .castingRoll(
            spell,
            attributeLabel: l10n.attribute,
            focusLabel: l10n.focus,
          )
          .withTarget(target),
      onRolled: (_) {
        // This cast takes the place of the one before, which may still wait.
        _cancelCast(spell.id);
        before = _character.combat.copyWith();
      },
    );

    // Nothing was cast while other dice were still rolling.
    if (result == null || !mounted) return;

    _setTarget(_rolls.spellTargets, spell.id, target);
    final isCast = result.isSuccess ?? true;
    final dragonDie = MagicMishapService.dragonDieOf(result);
    if (isCast && dragonDie != null) {
      _rolls.castDragonDice[spell.id] = dragonDie;
    } else {
      _rolls.castDragonDice.remove(spell.id);
    }
    _rolls.spellStages[spell.id] = isCast
        ? EffectRollStage.ready
        : EffectRollStage.failed;

    if (hasSecondaries) {
      _rolls.spellSecondaries[spell.id] = arcs;
    } else {
      _rolls.spellSecondaries.remove(spell.id);
    }

    widget.onSpellTestsClosed?.call(spell.id);
    _rolls.casts.remove(spell.id);
    final testIds = <String?>[];
    if (isCast && spell.test?.isAskedOnCast == true) {
      final spellpower =
          casting.spellpower(spell) + spell.test!.spellpowerModifier;
      final dragonDie = _rolls.castDragonDice[spell.id];
      if (target != null) {
        testIds.add(
          widget.onRequestTest?.call(spell, target, spellpower, dragonDie),
        );
      }
      for (final arc in arcs) {
        testIds.add(
          widget.onRequestTest?.call(
            spell,
            arc,
            spellpower,
            dragonDie,
            isSecondary: true,
          ),
        );
      }
    }
    final combat = _character.combat..spendMana(manaCost);
    if (casting.takesMajorAction(spell)) combat.useAction(ActionCost.major);
    _rolls.actionsMade++;
    if (testIds.nonNulls.toList() case final testIds when testIds.isNotEmpty) {
      _rolls.casts[spell.id] = _spentOn(result, before!, testIds: testIds);
    }
    _updateCombat(combat);
  }

  Future<void> _rollSpellEffect(Spell spell) async {
    final l10n = context.l10n;
    final casting = _casting;
    if (casting.effectBlockOf(spell) != null) return;

    // A cast made before this sheet was opened again, see castTestOf. The
    // secondary targets are known then by their tests.
    final castTest = widget.castTestOf?.call(spell.id);
    final secondaryTests =
        widget.castSecondaryTestsOf?.call(spell.id) ?? const <CastTest>[];
    if ((castTest != null || secondaryTests.isNotEmpty) &&
        _rolls.spellStages[spell.id] == null) {
      _rolls.spellStages[spell.id] = EffectRollStage.ready;
      _setTarget(_rolls.spellTargets, spell.id, castTest?.target);
      _rolls.spellSecondaries[spell.id] = [
        for (final test in secondaryTests) test.target,
      ];
    }

    final roll = casting.effectRoll(
      spell,
      attributeLabel: l10n.attribute,
      bonusLabel: l10n.spellBonus,
      dragonDieLabel: l10n.dragonDie,
    );
    if (roll == null) return;

    final spellRoll = casting.effectOf(spell);
    final isDamage = spellRoll?.kind == SpellRollKind.damage;
    final isPenetrating = spellRoll?.isPenetrating ?? false;
    final secondary = spell.secondaryTargets;
    final result = await _rollEffect(
      roll.withTarget(_rolls.spellTargets[spell.id]),
      _rolls.spellStages,
      spell.id,
      // The targets of a spell with secondary targets take their share of
      // the roll below.
      damage: isDamage && secondary == null
          ? (isPenetrating: isPenetrating)
          : null,
    );
    if (result == null) return;

    if (isDamage && secondary != null) {
      _hitAll(
        spell,
        result,
        first: castTest,
        firstTarget: _rolls.spellTargets[spell.id],
        secondaryTests: secondaryTests,
        isPenetrating: isPenetrating,
      );
    }

    // The tests are used up with the damage they changed.
    _rolls.casts.remove(spell.id);
    if (castTest != null || secondaryTests.isNotEmpty) {
      widget.onSpellTestsClosed?.call(spell.id);
    }
  }

  // One roll for every target of a spell with secondary targets, such as
  // Chain Lightning: the first target takes all its dice, a secondary one as
  // many as Spell.secondaryTargets rolls, and one who passed the test leaves
  // out one die more, see OneDieLess.
  void _hitAll(
    Spell spell,
    DiceRollResult result, {
    required CastTest? first,
    required RollTarget? firstTarget,
    required List<CastTest> secondaryTests,
    required bool isPenetrating,
  }) {
    final passed = {
      if (first?.stage == TargetTestStage.passed) first!.target.tokenId,
      for (final test in secondaryTests)
        if (test.stage == TargetTestStage.passed) test.target.tokenId,
    };
    final secondaryDice =
        spell.secondaryTargets?.roll.diceCount ?? result.diceResults.length;

    TargetHit hit(RollTarget target, int dice) => (
      target: target,
      damage: SpellRollService.damageOfFirstDice(
        result,
        passed.contains(target.tokenId) ? dice - 1 : dice,
      ),
    );

    final hits = [
      if (firstTarget != null) hit(firstTarget, result.diceResults.length),
      for (final target
          in _rolls.spellSecondaries[spell.id] ?? const <RollTarget>[])
        hit(target, secondaryDice),
    ];
    if (hits.isNotEmpty) {
      widget.onTargetsHit?.call(hits, isPenetrating: isPenetrating);
    }
  }

  void _settleAttacks() {
    if (widget.answerTo case final answerTo?) _rolls.attacks.settle(answerTo);
  }

  // Damage rolled before the attack, or after a miss, does not count: the hit
  // still waits for its own.
  Future<void> _rollDamage(GameAction action, DiceRoll roll) async {
    _settleAttacks();
    final attack = _rolls.attacks.currentOf(
      ActionsSection.attackKey(action),
      isTargetHere: widget.isTargetHere,
    );
    final result = await _roll(roll.withTarget(attack?.target));
    if (result == null || !mounted || attack == null) return;
    if (!_rolls.attacks.finish(attack)) return;

    setState(() {});
    if (attack.target != null) {
      widget.onTargetHit?.call(
        result,
        isPenetrating: false,
        attackId: attack.id,
      );
    }
  }

  // The trade of Expert Strike, null without the power.
  int? get _expertStrike =>
      ExpertStrikeService.isAvailable(_character) ? _rolls.expertStrike : null;

  TargetStats? _statsOf(RollTarget? target) =>
      target == null ? null : widget.statsOf?.call(target);

  static void _setTarget(
    Map<String, RollTarget> targets,
    String key,
    RollTarget? target,
  ) {
    if (target == null) {
      targets.remove(key);
    } else {
      targets[key] = target;
    }
  }

  // Rolls the damage or healing of a spell and marks it as done. One rolled
  // before its cast, or after a failed one, still waits for it. [damage] is
  // null for healing; damage goes to [CharacterController.onTargetHit].
  // The result of the roll, or null when it did not count: nothing rolled,
  // or it was not the time of the effect.
  Future<DiceRollResult?> _rollEffect(
    DiceRoll roll,
    Map<String, EffectRollStage> stages,
    String key, {
    ({bool isPenetrating})? damage,
  }) async {
    final result = await _roll(roll);
    if (result == null || !mounted) return null;
    if (stages[key] != EffectRollStage.ready) return null;

    setState(() => stages[key] = EffectRollStage.done);

    if (damage != null && roll.target != null) {
      widget.onTargetHit?.call(result, isPenetrating: damage.isPenetrating);
    }
    return result;
  }

  SpellCasting get _casting => SpellCasting(
    attributes: _character.attributes,
    combat: _character.combat,
    armorStrain: _character.armorStrain,
    cheaperSchools: OwnBonusService.cheaperSchools(_character),
    spellsInEffect: ActiveSpellService.spellsInEffect(_character),
    effectsOn: _effectsOn,
    steps: _rolls.spellSteps,
    effectStages: _rolls.spellStages,
    secondaryTestsOf: (spell) => [
      for (final test
          in widget.castSecondaryTestsOf?.call(spell.id) ?? const <CastTest>[])
        test.stage,
    ],
    castDragonDieOf: (spell) =>
        _rolls.castDragonDice[spell.id] ??
        widget.castTestOf?.call(spell.id)?.castDragonDie,
    targetTestOf: (spell) => widget.castTestOf?.call(spell.id)?.stage,
    onStepChanged: (spell, step) {
      _rolls.spellSteps[spell.id] = step;
      // The battle map tells the picked targets even after this copy of an
      // NPC has left it.
      if (mounted) setState(() {});
    },
    onCast: _cast,
    onRollEffect: _rollSpellEffect,
  );

  void _resetTurnRolls({bool passesRound = true}) {
    setState(
      () => TurnRunner.resetRolls(
        _rolls,
        passesRound: passesRound,
        onTurnReset: widget.onTurnReset,
        canCancelCast: widget.canCancelCast,
        awaitedTargetsOf: widget.awaitedTargetsOf,
      ),
    );
  }

  // The encounter starts with its initiative roll.
  Future<void> _rollInitiative(DiceRoll roll) async {
    final result = await _roll(roll);
    if (result == null || !mounted) return;

    _resetTurnRolls(passesRound: false);
    _updateCombat(_character.combat..startEncounter());
  }

  // The hero walked on the battle map in the turn [turnNumber]. The table may
  // hear of it later, when that turn is over and its actions with it.
  void _walk(int meters, {required int turnNumber}) {
    if (!mounted || turnNumber != _rolls.turnNumber) return;

    final allowance = CharacterActionsService.moveAllowance(
      _character,
      speedOverride: widget.speedOverride,
    );
    if (allowance == null) return;

    final combat = _character.combat;
    _rolls.countWalk(combat, () => combat.walk(meters, allowance));
    _updateCombat(combat);
  }

  ValueChanged<int> _walkerOf(int turnNumber) =>
      (meters) => _walk(meters, turnNumber: turnNumber);

  void _openGrimoire(String? spellId) {
    setState(() => _grimoire = (spellId: spellId, isOverMap: false));
  }

  void _openGrimoireOverMap() {
    setState(() => _grimoire = (spellId: null, isOverMap: true));
    widget.onMapGrimoireChanged?.call(true);
  }

  void _closeGrimoire() {
    final wasOverMap = _grimoire?.isOverMap ?? false;
    setState(() => _grimoire = null);
    if (wasOverMap) widget.onMapGrimoireChanged?.call(false);
  }

  // [onShot] hears what the shot took.
  Future<DiceRollResult?> _rollRangedAttack(
    DiceRoll roll, {
    ValueChanged<DiceRollResult>? onRolled,
    ValueChanged<({String? ammunitionId, String? unloadedWeaponId})>? onShot,
  }) async {
    final weapon = _character.rangedWeaponInHands;

    if (weapon == null) return null;

    final needsReload = weapon.reload != ReloadAction.none;
    if (needsReload && !weapon.isLoaded(_character.combat.unloadedWeaponIds)) {
      return null;
    }

    final ammunitionId = _character.equipment.equippedAmmunitionId;
    final ammunition = _character.inventory.ammunitionStorage.stacks
        .where((stack) => stack.id == ammunitionId)
        .firstOrNull;
    if (!weapon.canShoot(ammunition)) return null;

    final result = await _roll(roll, onRolled: onRolled);

    // Nothing was shot while other dice were still rolling.
    if (result == null || !mounted) return result;

    if (weapon.ammunitionType != null) _spendAmmunition(ammunitionId);
    if (needsReload) {
      _rolls.lastShots[weapon.id] = result.id;
      _updateCombat(_character.combat..unloadWeapon(weapon.id));
    }
    onShot?.call((
      ammunitionId: weapon.ammunitionType == null ? null : ammunitionId,
      unloadedWeaponId: needsReload ? weapon.id : null,
    ));

    return result;
  }

  // Takes one unit out of the stack. The sheet may have changed while the dice
  // were rolling, so the stack is read again.
  void _spendAmmunition(String? stackId) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        ammunitionStorage: AmmunitionStorage(
          stacks: [
            for (final stack in inventory.ammunitionStorage.stacks)
              if (stack.id == stackId && stack.quantity > 0)
                AmmunitionStack(
                  id: stack.id,
                  ammunition: stack.ammunition,
                  quantity: stack.quantity - 1,
                )
              else
                stack,
          ],
        ),
      ),
    );
  }

  void _addRangedWeapon(RangedWeapon weapon) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(rangedWeapons: [...inventory.rangedWeapons, weapon]),
    );
  }

  void _updateRangedWeapon(RangedWeapon updatedWeapon) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        rangedWeapons: inventory.rangedWeapons.map((weapon) {
          return weapon.id == updatedWeapon.id ? updatedWeapon : weapon;
        }).toList(),
      ),
    );
  }

  void _removeRangedWeapon(String weaponId) {
    final inventory = _character.inventory;

    // An equipped weapon is taken off with it.
    _updateInventory(
      inventory.copyWith(
        rangedWeapons: inventory.rangedWeapons
            .where((weapon) => weapon.id != weaponId)
            .toList(),
      ),
    );
  }

  void _addMeleeWeapon(MeleeWeapon weapon) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(meleeWeapons: [...inventory.meleeWeapons, weapon]),
    );
  }

  void _updateMeleeWeapon(MeleeWeapon updatedWeapon) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        meleeWeapons: inventory.meleeWeapons.map((weapon) {
          return weapon.id == updatedWeapon.id ? updatedWeapon : weapon;
        }).toList(),
      ),
    );
  }

  void _removeMeleeWeapon(String weaponId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedMeleeWeaponId == weaponId
        ? equipment.copyWith(clearEquippedMeleeWeaponId: true)
        : equipment;

    _updateCharacter(
      DualWeaponService.freeBlockedOffHand(
        _character.copyWith(
          inventory: inventory.copyWith(
            meleeWeapons: inventory.meleeWeapons
                .where((weapon) => weapon.id != weaponId)
                .toList(),
          ),
          equipment: updatedEquipment,
        ),
      ),
    );
  }

  void _addMiscellaneousItem(MiscellaneousItem item) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        miscellaneousItems: [...inventory.miscellaneousItems, item],
      ),
    );
  }

  void _updateMiscellaneousItem(MiscellaneousItem updatedItem) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        miscellaneousItems: inventory.miscellaneousItems.map((item) {
          return item.id == updatedItem.id ? updatedItem : item;
        }).toList(),
      ),
    );
  }

  void _removeMiscellaneousItem(String itemId) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        miscellaneousItems: inventory.miscellaneousItems
            .where((item) => item.id != itemId)
            .toList(),
      ),
    );
  }

  void _setEquippedMeleeWeapon(String? weaponId) {
    _updateWeaponEquipment(
      DualWeaponService.equipMainWeapon(_character, weaponId).equipment,
    );
  }

  // Taking a weapon in the off hand takes the shield off.
  void _setEquippedOffHandWeapon(String? weaponId) {
    _updateCharacter(
      DualWeaponService.equipOffHandWeapon(_character, weaponId),
    );
  }

  // Equipping a bow or a crossbow also equips ammunition it shoots.
  void _setEquippedBow(String? weaponId) {
    _updateCharacter(CharacterEquipmentService.equipBow(_character, weaponId));
  }

  void _setEquippedThrownWeapon(String? weaponId) {
    _updateCharacter(
      CharacterEquipmentService.equipThrownWeapon(_character, weaponId),
    );
  }

  void _setSlot(EquipmentSlot slot, Object? item) {
    _updateCharacter(
      item == null
          ? EquipmentSlotService.unequip(_character, slot)
          : EquipmentSlotService.equip(_character, slot, item),
    );
  }

  void _changeEquippedAmmunition(int change) => _updateCharacter(
    EquipmentSlotService.changeAmmunition(_character, change),
  );

  // Outside the actions block this takes no action of the turn.
  void _setBowInHands(bool isBowInHands) {
    _updateEquipment(_character.equipment.copyWith(isBowInHands: isBowInHands));
  }

  void _setEquippedAmmunition(String? stackId) {
    final equipment = _character.equipment;

    _updateEquipment(
      equipment.copyWith(
        equippedAmmunitionId: stackId,
        clearEquippedAmmunitionId: stackId == null,
      ),
    );
  }

  void _setEquippedArmor(String? armorId) {
    final equipment = _character.equipment;

    _updateEquipment(
      equipment.copyWith(
        equippedArmorId: armorId,
        clearEquippedArmorId: armorId == null,
      ),
    );
  }

  // Equipping a shield takes off a weapon that leaves no hand free for it.
  void _setEquippedShield(String? shieldId) {
    _updateCharacter(
      CharacterEquipmentService.equipShield(_character, shieldId),
    );
  }

  void _addArmor(Armor armor) {
    final inventory = _character.inventory;

    _updateInventory(inventory.copyWith(armors: [...inventory.armors, armor]));
  }

  void _addShield(Shield shield) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(shields: [...inventory.shields, shield]),
    );
  }

  void _updateArmor(Armor updatedArmor) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        armors: inventory.armors.map((armor) {
          return armor.id == updatedArmor.id ? updatedArmor : armor;
        }).toList(),
      ),
    );
  }

  void _updateShield(Shield updatedShield) {
    final inventory = _character.inventory;

    _updateInventory(
      inventory.copyWith(
        shields: inventory.shields.map((shield) {
          return shield.id == updatedShield.id ? updatedShield : shield;
        }).toList(),
      ),
    );
  }

  void _removeArmor(String armorId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedArmorId == armorId
        ? equipment.copyWith(clearEquippedArmorId: true)
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: inventory.copyWith(
          armors: inventory.armors
              .where((armor) => armor.id != armorId)
              .toList(),
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  void _removeShield(String shieldId) {
    final inventory = _character.inventory;
    final equipment = _character.equipment;

    final updatedEquipment = equipment.equippedShieldId == shieldId
        ? equipment.copyWith(clearEquippedShieldId: true)
        : equipment;

    _updateCharacter(
      _character.copyWith(
        inventory: inventory.copyWith(
          shields: inventory.shields
              .where((shield) => shield.id != shieldId)
              .toList(),
        ),
        equipment: updatedEquipment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _settleAttacks();
    final isGrimoireOverMap = _grimoire?.isOverMap ?? false;
    final casting = _casting;
    final spells = [
      ...CharacterSpellService.knownSpells(_character),
      ...widget.extraSpells,
    ];

    final awaited = _awaitedActions(spells);
    final characterSheet = _buildSheet(
      spells: spells,
      casting: casting,
      awaited: awaited,
    );

    final sheet = _withGrimoire(
      characterSheet,
      isOpen: _grimoire != null && !isGrimoireOverMap,
      spells: spells,
      casting: casting,
    );

    final layoutBuilder = widget.layoutBuilder;
    if (layoutBuilder == null) return sheet;

    final layout = layoutBuilder(sheet, (
      character: _character,
      onCombatChanged: _updateCombat,
      attributes: SizedBox(
        width: CompactAttributesPanel.width,
        child: CompactAttributesPanel(
          attributes: _character.attributes,
          onRoll: _roll,
          bottomPadding: 0,
          canRoll: CharacterSheet.canRollAttributes(
            _character.combat,
            widget.testHighlight,
          ),
          testHighlight: widget.testHighlight,
          dexterityPenalty: ArmorPenaltyService.dexterityPenalty(_character),
          testEffects: CharacterSheet.testEffects(
            resistanceEffect: _resistanceEffect,
            activeEffects: CombatEffectService.activeEffects(_character),
            languageCode: Localizations.localeOf(context).languageCode,
          ),
        ),
      ),
      controls: _buildTurnControls(awaited, isOnMap: true),
      initiative: _initiativeOnMap,
      onEndTurn: widget.sharedTurn?.onEnd,
      onRewind: widget.sharedTurn?.onRewind,
      actionList: (cost, onReach, target) => Builder(
        builder: (context) => characterSheet.actionList(
          context,
          cost,
          onHighlight: (action) => onReach(
            action == null
                ? const []
                : ActionReachService.reachOf(
                    action,
                    _character,
                    speedOverride: widget.speedOverride,
                  ),
          ),
          onOpenGrimoire: _openGrimoireOverMap,
          target: target == null
              ? null
              : (
                  token: target.rollTarget,
                  meters: target.meters,
                  reachOf: (action) =>
                      ActionReachService.hasUnknownReach(action)
                      ? TargetReach.inReach
                      : target.reachOf(
                          ActionReachService.reachOf(
                            action,
                            _character,
                            speedOverride: widget.speedOverride,
                          ),
                        ),
                  secondaries: [
                    for (final secondary in target.secondaries)
                      (
                        token: secondary.rollTarget,
                        fromTarget: BattleMap.metersBetween(
                          target.cell,
                          secondary.cell,
                        ),
                      ),
                  ],
                  picking: target.picking,
                ),
        ),
      ),
      turnNumber: _rolls.turnNumber,
      moveAllowance: CharacterActionsService.moveAllowance(
        _character,
        speedOverride: widget.speedOverride,
      ),
      onWalked: _walkerOf(_rolls.turnNumber),
      isGrimoireOpen: isGrimoireOverMap,
    ));

    // The sheet is hidden under the map, and its grimoire with it.
    return _withGrimoire(
      layout,
      isOpen: isGrimoireOverMap,
      spells: spells,
      casting: casting,
    );
  }

  // Back closes an open grimoire before it leaves the screen.
  Widget _withGrimoire(
    Widget child, {
    required bool isOpen,
    required List<Spell> spells,
    required SpellCasting casting,
  }) {
    return PopScope(
      canPop: !isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isOpen) _closeGrimoire();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeFocus(excluding: isOpen, child: child),
          if (isOpen)
            Positioned.fill(
              bottom: widget.coveredHeight,
              child: GrimoirePanel(
                spells: spells,
                initialSpellId: _grimoire?.spellId,
                casting: casting,
                onClose: _closeGrimoire,
              ),
            ),
        ],
      ),
    );
  }

  // The buttons of the turn, with what waits for the others under them.
  // As rolls use them, the armour penalty included.
  List<CharacterAttribute> get _rollAttributes => CharacterSheet.rollAttributes(
    _character.attributes,
    dexterityPenalty: ArmorPenaltyService.dexterityPenalty(_character),
  );

  // For the top bar of the battle map. Null once the hero has rolled, and while
  // they have no token there.
  InitiativeButton? get _initiativeOnMap {
    final shared = widget.sharedTurn;
    if (shared?.stage == SharedTurnStage.away ||
        !TurnControls.canRollInitiative(_character.combat, shared)) {
      return null;
    }

    final (:roll, :tooltip) = TurnControls.initiativeOf(
      context,
      attributes: _rollAttributes,
      effectsOn: _effectsOn,
    );
    return (tooltip: tooltip, onRoll: () => _rollInitiative(roll));
  }

  Widget _buildTurnControls(
    List<AwaitedAction> awaited, {
    bool isOnMap = false,
  }) {
    final controls = TurnControls(
      attributes: _rollAttributes,
      combat: _character.combat,
      meters: CharacterActionsService.metersThisTurn(
        _character,
        speedOverride: widget.speedOverride,
      ),
      onCombatChanged: _updateCombat,
      effectsOn: _effectsOn,
      onRollInitiative: _rollInitiative,
      onTurnReset: _resetTurnRolls,
      onEncounterEnd: _cancelAwaited,
      sharedTurn: widget.sharedTurn,
      isOnMap: isOnMap,
    );
    final alignment = isOnMap
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        controls,
        AwaitedActions(actions: awaited, alignment: alignment),
      ],
    );
  }

  CharacterSheet _buildSheet({
    required List<Spell> spells,
    required SpellCasting casting,
    required List<AwaitedAction> awaited,
  }) {
    return CharacterSheet(
      attributesFolded: widget.attributesFolded,
      onAttributesFoldedChanged: widget.onAttributesFoldedChanged,
      onRoll: _roll,
      casting: casting,
      onOpenGrimoire: _openGrimoire,
      info: _character.info,
      onInfoChanged: _updateCharacterInfo,
      level: _character.level,
      onLevelUp: CharacterLevelService.canLevelUp(_character)
          ? _openLevelUp
          : null,
      inventory: _character.inventory,
      equipment: _character.equipment,
      money: _character.money,
      onMoneyChanged: _updateMoney,
      onAddMeleeWeapon: _addMeleeWeapon,
      onUpdateMeleeWeapon: _updateMeleeWeapon,
      onRemoveMeleeWeapon: _removeMeleeWeapon,
      onAmmunitionStorageChanged: _updateAmmunitionStorage,
      onAddRangedWeapon: _addRangedWeapon,
      onUpdateRangedWeapon: _updateRangedWeapon,
      onRemoveRangedWeapon: _removeRangedWeapon,
      onAddMiscellaneousItem: _addMiscellaneousItem,
      onUpdateMiscellaneousItem: _updateMiscellaneousItem,
      onRemoveMiscellaneousItem: _removeMiscellaneousItem,
      onEquipMeleeWeapon: _setEquippedMeleeWeapon,
      onEquipOffHandWeapon: _setEquippedOffHandWeapon,
      offHandBlockOf: DualWeaponService.canUseOffHand(_character)
          ? (weapon) => DualWeaponService.offHandBlock(_character, weapon)
          : null,
      onEquipBow: _setEquippedBow,
      onEquipThrownWeapon: _setEquippedThrownWeapon,
      rangedWeaponInHands: _character.rangedWeaponInHands,
      isBowInHands: _character.isBowInHands,
      onBowInHandsChanged: _setBowInHands,
      character: _character,
      onSlotChanged: _setSlot,
      onAmmunitionChanged: _changeEquippedAmmunition,
      onEquipAmmunition: _setEquippedAmmunition,
      onEquipArmor: _setEquippedArmor,
      onEquipShield: _setEquippedShield,
      onAddArmor: _addArmor,
      onAddShield: _addShield,
      onUpdateArmor: _updateArmor,
      onUpdateShield: _updateShield,
      onRemoveArmor: _removeArmor,
      onRemoveShield: _removeShield,
      onRangedAttack: _rollRangedAttack,
      attributes: _character.attributes,
      onAttributesChanged: _updateAttributes,
      combat: _character.combat,
      onCombatChanged: _updateCombat,
      onRestManaHour: _restManaForHour,
      weaponProficiencies: _character.weaponGroups,
      talents: _character.talents,
      onTalentFocusesChanged: _updateCharacter,
      languages: _character.languages,
      classPowers: ClassLevelPowerService.sheetPowers(_character),
      classSelection: _character.classSelection,
      resistances: CharacterBackgroundService.resistances(_character),
      activeResistanceId: _activeResistanceId,
      onActiveResistanceChanged: (id) =>
          setState(() => _activeResistanceId = id),
      resistanceEffect: _resistanceEffect,
      hasArcaneLance: _character.hasArcaneLance,
      unarmedWeapon: _character.unarmedWeapon,
      armorStrain: _character.equippedArmor?.strain ?? 0,
      health: _character.health,
      mana: _character.mana,
      shieldBonus: ShieldDefenceService.bonus(
        shield: _character.shieldInHands,
        talents: _character.talents,
      ),
      hasShield: _character.equippedShield != null,
      armorRating:
          widget.armorRatingOverride ??
          ArmorPenaltyService.armorRating(_character),
      penetratingArmorRating:
          widget.armorRatingOverride ??
          ArmorPenaltyService.penetratingArmorRating(_character),
      armorPenalty: ArmorPenaltyService.speedPenalty(_character),
      dexterityPenalty: ArmorPenaltyService.dexterityPenalty(_character),
      spells: spells,
      actions: CharacterActionsService.actions(
        _character,
        extraSpells: widget.extraSpells,
        speedOverride: widget.speedOverride,
      ),
      activeEffects: CombatEffectService.activeEffects(_character),
      spellsInEffect: casting.spellsInEffect,
      effectsOn: _effectsOn,
      onPerformAction: _performAction,
      onRollDamage: _rollDamage,
      attacks: _rolls.attacks,
      isTargetHere: widget.isTargetHere,
      movableAttackOf: (action) => switch (widget.isTargetDown) {
        final isTargetDown? => _rolls.attacks.movableOf(
          ActionsSection.attackKey(action),
          isTargetDown: isTargetDown,
        ),
        null => null,
      },
      onMoveAttack: _moveAttack,
      testHighlight: widget.testHighlight,
      turnControls: _buildTurnControls(awaited),
      turnNumber: _rolls.turnNumber,
      expertStrike: _expertStrike,
      onExpertStrikeChanged: (value) =>
          setState(() => _rolls.expertStrike = value),
      header: widget.header,
      abilitiesExtra: widget.abilitiesExtra,
      defenceOverride: widget.defenceOverride,
      speedOverride: widget.speedOverride,
    );
  }
}
