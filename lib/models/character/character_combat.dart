//lib/models/character/character_combat.dart

import 'dart:math';

import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/models/spells/active_spell.dart';

// Armour and shield stats come from the equipped items (see
// ArmorPenaltyService and ShieldDefenceService), so they are not stored here.

class CharacterCombat {
  /// Whether the equipped shield counts for Defence. On by default; the
  /// player turns it off while the shield does not protect, such as when it
  /// hangs on the back.
  bool shieldActive;

  int _maxHealth;
  int _currentHealth;

  int? _maxMana;
  int? _currentMana;

  int _bonusHealth;
  int _bonusMana;

  int? damageTaken;
  bool includeArmor;

  /// Whether the damage taken is penetrating: armour does not protect
  /// against it, except half of it with Armor Training Master.
  bool penetratingDamage;

  int _dyingRoundsPassed;

  bool _isMounted;
  bool _isProne;

  List<CombatEffect> _effects;
  List<ActiveSpell> _spells;
  Set<String> _unloadedWeaponIds;
  Map<CombatStat, int> _customValues;

  /// Whether an encounter goes on: from the initiative roll to its end. Turns
  /// and the actions of a turn count only then.
  bool isInEncounter;

  /// Actions taken this turn. A turn has a major and a minor action, or two
  /// minor ones.
  int majorActionsUsed;
  int minorActionsUsed;

  /// Whether a Move of this turn has half the Speed left: the other half went
  /// on dropping prone, standing up, mounting or dismounting. Other actions
  /// may come in between.
  bool hasHalfMoveLeft;

  /// Metres left to walk of the Moves, Runs and Charges of this turn. Other
  /// actions may come in between, only the turn ends it.
  int metersLeft;

  /// How many of them are of a Run or a Charge. These are walked first.
  int runMetersLeft;

  /// All the metres they gave this turn, the walked ones included.
  int metersPaid;

  /// How many of these a Run or a Charge gave.
  int runMetersPaid;

  /// Whether a whole Move was taken this turn, which becomes a Run when the
  /// character walks on.
  bool canMoveBecomeRun;

  /// The spells on the token of the character on the battle map, whoever cast
  /// them. Null without a token: then only the spells of their own count. Not
  /// saved, as the map keeps them, see SpellEffectsController.
  List<TokenEffect>? tokenEffects;

  /// How many times damage took Health away, to tell that it has just done so: it wakes
  /// those a spell put to sleep. It is not saved.
  int hitsTaken;

  /// The casts the player has ended themselves, see [endSpell]. Not saved.
  Set<String> endedCastIds;

  CharacterCombat({
    this.shieldActive = true,
    int maxHealth = 30,
    int currentHealth = 30,
    int? maxMana,
    int? currentMana,
    int bonusHealth = 0,
    int bonusMana = 0,
    this.damageTaken,
    this.includeArmor = true,
    this.penetratingDamage = false,
    bool isMounted = false,
    bool isProne = false,
    int dyingRoundsPassed = 0,
    List<CombatEffect> effects = const [],
    List<ActiveSpell> spells = const [],
    this.isInEncounter = false,
    this.majorActionsUsed = 0,
    this.minorActionsUsed = 0,
    this.hasHalfMoveLeft = false,
    this.metersLeft = 0,
    this.runMetersLeft = 0,
    this.metersPaid = 0,
    this.runMetersPaid = 0,
    this.canMoveBecomeRun = false,
    this.tokenEffects,
    this.hitsTaken = 0,
    this.endedCastIds = const {},
    Set<String> unloadedWeaponIds = const {},
    Map<CombatStat, int> customValues = const {},
  }) : _isMounted = isMounted,
       _isProne = isProne && !isMounted,
       _effects = List.unmodifiable(effects),
       _spells = List.unmodifiable(spells),
       _unloadedWeaponIds = Set.unmodifiable(unloadedWeaponIds),
       _customValues = Map.unmodifiable(customValues),
       _maxHealth = maxHealth < 0 ? 0 : maxHealth,
       _currentHealth = currentHealth.clamp(0, maxHealth < 0 ? 0 : maxHealth),
       _bonusHealth = bonusHealth < 0 ? 0 : bonusHealth,
       _bonusMana = bonusMana < 0 ? 0 : bonusMana,
       _dyingRoundsPassed = 0 {
    this.maxMana = maxMana;
    this.currentMana = currentMana;
    if (isDying) _bonusHealth = 0;
    this.dyingRoundsPassed = dyingRoundsPassed;
  }

  /// The same state in an object of its own: this one is changed in place.
  /// [mana] replaces both numbers of the Mana, null in it for none.
  CharacterCombat copyWith({
    int? maxHealth,
    int? currentHealth,
    ({int? max, int? current})? mana,
    Map<CombatStat, int>? customValues,
  }) => CharacterCombat(
    maxHealth: maxHealth ?? this.maxHealth,
    currentHealth: currentHealth ?? this.currentHealth,
    maxMana: mana == null ? maxMana : mana.max,
    currentMana: mana == null ? currentMana : mana.current,
    customValues: customValues ?? this.customValues,
    shieldActive: shieldActive,
    bonusHealth: bonusHealth,
    bonusMana: bonusMana,
    damageTaken: damageTaken,
    includeArmor: includeArmor,
    penetratingDamage: penetratingDamage,
    isMounted: isMounted,
    isProne: isProne,
    dyingRoundsPassed: dyingRoundsPassed,
    effects: effects,
    spells: spells,
    isInEncounter: isInEncounter,
    majorActionsUsed: majorActionsUsed,
    minorActionsUsed: minorActionsUsed,
    hasHalfMoveLeft: hasHalfMoveLeft,
    metersLeft: metersLeft,
    runMetersLeft: runMetersLeft,
    metersPaid: metersPaid,
    runMetersPaid: runMetersPaid,
    canMoveBecomeRun: canMoveBecomeRun,
    unloadedWeaponIds: unloadedWeaponIds,
    tokenEffects: tokenEffects,
    hitsTaken: hitsTaken,
    endedCastIds: endedCastIds,
  );

  /// Whether the character rides a horse or another mount. Nobody is mounted
  /// and prone at once, so either ends the other.
  bool get isMounted => _isMounted;

  set isMounted(bool value) {
    _isMounted = value;
    if (value) _isProne = false;
  }

  /// Whether the character lies on the ground.
  bool get isProne => _isProne;

  set isProne(bool value) {
    _isProne = value;
    if (value) _isMounted = false;
  }

  int get maxHealth => _maxHealth;

  set maxHealth(int value) {
    _maxHealth = value < 0 ? 0 : value;
    currentHealth = _currentHealth;
  }

  int get currentHealth => _currentHealth;

  set currentHealth(int value) {
    _currentHealth = value.clamp(0, _maxHealth);
    if (isDying) {
      // A dying character has no bonus Health left.
      _bonusHealth = 0;
    } else {
      _dyingRoundsPassed = 0;
    }
  }

  /// Extra Health on top of current Health, never below 0 and with no
  /// maximum. It is lost first and never restored by rest or healing.
  /// A dying character cannot get more.
  int get bonusHealth => _bonusHealth;

  set bonusHealth(int value) {
    _bonusHealth = _bonusValue(_bonusHealth, value);
  }

  /// Takes [amount] Health: bonus Health first, then current Health, never
  /// below 0.
  void takeDamage(int amount) {
    if (amount <= 0) return;

    noteHit();
    final fromBonus = amount < _bonusHealth ? amount : _bonusHealth;
    _bonusHealth -= fromBonus;
    currentHealth = _currentHealth - (amount - fromBonus);
  }

  void noteHit() => hitsTaken++;

  /// Adds [amount] Health, up to max Health. Healing a dying character
  /// ends the dying rounds.
  void heal(int amount) {
    if (amount <= 0) return;
    currentHealth = _currentHealth + amount;
  }

  /// How much of [amount] given back from damage that took [healthLost],
  /// [bonusLost] of it bonus Health, is bonus Health. The bonus went first, so
  /// it comes back last.
  static int bonusOfGivenBack(
    int amount, {
    required int healthLost,
    required int bonusLost,
  }) => (amount - (healthLost - bonusLost)).clamp(0, bonusLost);

  /// Gives back [amount] of the Health such damage took.
  void giveBack(int amount, {required int healthLost, required int bonusLost}) {
    final bonus = bonusOfGivenBack(
      amount,
      healthLost: healthLost,
      bonusLost: bonusLost,
    );
    // First the Health: a dying character gets no bonus.
    heal(amount - bonus);
    bonusHealth += bonus;
  }

  /// Null for characters without Mana.
  int? get maxMana => _maxMana;

  set maxMana(int? value) {
    _maxMana = value == null || value >= 0 ? value : 0;
    currentMana = _currentMana;
  }

  /// Kept between 0 and max Mana.
  int? get currentMana => _currentMana;

  set currentMana(int? value) {
    if (value == null) {
      _currentMana = null;
      return;
    }

    final max = _maxMana;
    _currentMana = value < 0
        ? 0
        : max != null && value > max
        ? max
        : value;
  }

  /// Extra Mana on top of current Mana, never below 0 and with no maximum.
  /// It is spent first and never restored by rest or meditation. A dying
  /// character keeps what they have but cannot get more.
  int get bonusMana => _bonusMana;

  set bonusMana(int value) {
    _bonusMana = _bonusValue(_bonusMana, value);
  }

  // A bonus never goes below 0 and never grows while dying.
  int _bonusValue(int current, int value) {
    if (value < 0) return 0;
    if (isDying && value > current) return current;
    return value;
  }

  /// Bonus Mana plus current Mana: all the Mana the character can spend.
  int get availableMana => _bonusMana + (_currentMana ?? 0);

  /// Spends [amount] Mana plus [armorStrain], the strain of the worn
  /// armour paid again for every spell: bonus Mana first, then current
  /// Mana. Spends nothing and returns false when [availableMana] is not
  /// enough.
  bool spendMana(int amount, {int armorStrain = 0}) {
    final total =
        (amount < 0 ? 0 : amount) + (armorStrain < 0 ? 0 : armorStrain);
    if (total > availableMana) return false;

    final fromBonus = total < _bonusMana ? total : _bonusMana;
    _bonusMana -= fromBonus;

    final current = _currentMana;
    if (current != null) currentMana = current - (total - fromBonus);
    return true;
  }

  /// Adds [amount] Mana, up to max Mana. Does nothing without Mana.
  void restoreMana(int amount) {
    if (amount <= 0 || _maxMana == null) return;
    currentMana = (_currentMana ?? 0) + amount;
  }

  /// Restores Mana to max Mana.
  void restoreAllMana() {
    if (_maxMana == null) return;
    currentMana = _maxMana;
  }

  /// A character whose Health dropped to 0 is dying: unless healed, they die
  /// after [dyingRounds] rounds.
  bool get isDying => _maxHealth > 0 && _currentHealth == 0;

  /// Rounds a dying character lives before death: Constitution + 2.
  static int dyingRounds(int constitution) {
    final rounds = constitution + 2;
    return rounds < 0 ? 0 : rounds;
  }

  /// Rounds already passed while dying. Resets once the character is healed.
  int get dyingRoundsPassed => _dyingRoundsPassed;

  set dyingRoundsPassed(int value) {
    _dyingRoundsPassed = isDying && value > 0 ? value : 0;
  }

  /// Effects of actions that still last (see CombatEffectService).
  List<CombatEffect> get effects => _effects;

  /// Spells the character cast that still last (see ActiveSpellService).
  List<ActiveSpell> get spells => _spells;

  /// Ids of the ranged weapons not reloaded since their last attack. Only the
  /// Reload action and the end of the encounter reload them.
  Set<String> get unloadedWeaponIds => _unloadedWeaponIds;

  void unloadWeapon(String id) =>
      _unloadedWeaponIds = Set.unmodifiable({..._unloadedWeaponIds, id});

  void reloadWeapon(String id) => _unloadedWeaponIds = Set.unmodifiable(
    _unloadedWeaponIds.where((other) => other != id),
  );

  /// What the player added by hand to the numbers the app works out. Only
  /// those changed are here.
  Map<CombatStat, int> get customValues => _customValues;

  int customValue(CombatStat stat) => _customValues[stat] ?? 0;

  void setCustomValue(CombatStat stat, int value) =>
      _customValues = Map.unmodifiable({
        for (final MapEntry(:key, value: other) in _customValues.entries)
          if (key != stat) key: other,
        if (value != 0) stat: value,
      });

  bool get hasMajorAction => majorActionsUsed == 0 && minorActionsUsed < 2;

  bool get hasMinorAction => minorActionsUsed < (majorActionsUsed == 0 ? 2 : 1);

  /// Starts [effect], in place of one of the same action.
  void addEffect(CombatEffect effect) {
    _keepEffects((other) => other.kind.actionId != effect.kind.actionId);
    _effects = List.unmodifiable([..._effects, effect]);
  }

  void removeEffect(CombatEffectKind kind) =>
      _keepEffects((effect) => effect.kind != kind);

  /// Knocked down by a spell, which may break the action prepared too.
  void fall({bool losesPrepared = false}) {
    isProne = true;
    if (losesPrepared) removeEffect(CombatEffectKind.prepare);
  }

  /// Takes an action of [cost] out of the turn. A free one takes nothing, and
  /// out of an encounter there is no turn to take it from.
  void useAction(ActionCost cost) {
    switch (cost) {
      case ActionCost.major:
        if (isInEncounter) majorActionsUsed++;
        // It may be the one prepared before.
        removeEffect(CombatEffectKind.prepare);
      case ActionCost.minor:
        if (isInEncounter) minorActionsUsed++;
      case ActionCost.free:
        return;
    }
    endNextActionEffects();
  }

  /// Takes [part] of a Move out of the turn. The second half goes with the
  /// action the first one took.
  void useMove(MovePart part) {
    if (hasHalfMoveLeft) {
      hasHalfMoveLeft = false;
      return;
    }

    useAction(ActionCost.minor);
    if (!isInEncounter || !_isWithinTurn(ActionCost.minor)) return;

    hasHalfMoveLeft = part == MovePart.half;
    if (part == MovePart.whole) canMoveBecomeRun = true;
  }

  /// Whether the turn had the last action of [cost]. The GM may allow more.
  bool _isWithinTurn(ActionCost cost) => switch (cost) {
    ActionCost.major => majorActionsUsed <= 1 && minorActionsUsed <= 1,
    ActionCost.minor => minorActionsUsed <= (majorActionsUsed > 0 ? 1 : 2),
    ActionCost.free => true,
  };

  /// Gives [meters] to walk, from an action of [cost] that was just taken. One
  /// beyond the turn gives nothing: how far it goes is up to the GM.
  void payMeters(int meters, ActionCost cost) {
    if (!isInEncounter || !_isWithinTurn(cost)) return;
    metersLeft += meters;
    metersPaid += meters;
    if (cost == ActionCost.major) {
      runMetersLeft += meters;
      runMetersPaid += meters;
    }
  }

  /// Takes a walk of [meters] out of the turn: first out of what is left of its
  /// Moves and Runs, then with the actions it still has. Further than that is
  /// up to the GM and takes nothing more. Out of an encounter walking is free.
  void walk(int meters, MoveAllowance allowance) {
    if (!isInEncounter || meters <= 0) return;

    // It is in what is left already.
    hasHalfMoveLeft = false;

    var limit = allowance.left;
    var runLimit = 0;
    var start = 0;

    for (final (:step, :end) in allowance.stretchesOf(meters)) {
      switch (step) {
        case MoveStep.runGoesOn || MoveStep.moveGoesOn || MoveStep.over:
          break;
        case MoveStep.runInstead:
          minorActionsUsed--;
          canMoveBecomeRun = false;
          useAction(ActionCost.major);
          // With what the Move gave before.
          runMetersPaid = metersPaid + end - metersLeft;
        case MoveStep.major:
          useAction(ActionCost.major);
          runMetersPaid += end - start;
        case MoveStep.minor:
          useMove(MovePart.whole);
      }
      if (step != MoveStep.over) limit = max(limit, end);
      if (step.isRun) runLimit = end;
      start = end;
    }

    metersPaid += max(0, limit - metersLeft);
    metersLeft = max(0, limit - meters);
    runMetersLeft = max(0, runLimit - meters);
  }

  /// Makes a Run of the Move of this turn once another minor action is taken,
  /// before or after it: the character walked with the major action then.
  void settleMove(MoveAllowance allowance) {
    if (minorActionsUsed < 2 || allowance.runInstead == 0) return;

    // Not a new action, so no effect ends.
    minorActionsUsed--;
    majorActionsUsed++;
    canMoveBecomeRun = false;
    payMeters(allowance.runInstead, ActionCost.major);
    runMetersLeft = metersLeft;
    runMetersPaid = metersPaid;
  }

  /// Ends the turn with actions left, as Prepare does.
  void endTurn() {
    if (!isInEncounter) return;
    hasHalfMoveLeft = false;
    metersLeft = 0;
    runMetersLeft = 0;
    metersPaid = 0;
    runMetersPaid = 0;
    canMoveBecomeRun = false;
    if (majorActionsUsed == 0) majorActionsUsed = 1;
    if (minorActionsUsed == 0) minorActionsUsed = 1;
  }

  /// Ends what lasts until the next action, such as Aim.
  void endNextActionEffects() => _endEffects(const {EffectDuration.nextAction});

  /// Ends what lasts until the next test, such as Stay Aware.
  void endNextTestEffects() => _endEffects(const {EffectDuration.nextTest});

  void endRound() => _endEffects(const {EffectDuration.round});

  /// Starts an encounter with a turn not used yet.
  void startEncounter() {
    isInEncounter = true;
    _resetTurn();
  }

  /// Starts the next turn of the character. The round Guard Up was taken in
  /// is over by then. The first turn of an encounter does not take a round off
  /// the spells.
  void startTurn({bool passesRound = true}) {
    _endEffects(const {EffectDuration.round, EffectDuration.nextTurn});
    _ageNextTestEffects();
    if (passesRound) _passSpellRound();
    _resetTurn();
  }

  /// Ends the effects of the encounter and reloads every weapon. Spells of
  /// minutes and hours go on, and those of the battle map end with their effects
  /// there.
  void endEncounter() {
    isInEncounter = false;
    _effects = const [];
    _unloadedWeaponIds = const {};
    _spells = List.unmodifiable(
      _spells.where(
        (spell) =>
            (spell.roundsLeft == null || spell.isOfMinutes) &&
            !spell.endsWithEncounter,
      ),
    );
    _resetTurn();
  }

  void addSpell(ActiveSpell spell) =>
      _spells = List.unmodifiable([..._spells, spell]);

  void removeSpell(ActiveSpell spell) => _spells = List.unmodifiable(
    _spells.where((other) => !identical(other, spell)),
  );

  /// The player ends [spell] before its time. It gives nothing for a death the game
  /// master has not confirmed yet, unlike one that is over by itself.
  void endSpell(ActiveSpell spell) {
    if (spell.castId case final castId?) {
      endedCastIds = Set.unmodifiable({...endedCastIds, castId});
    }
    removeSpell(spell);
  }

  /// Puts [spell] on the caster or on someone else.
  void setSpellOnSelf(ActiveSpell spell, {required bool onSelf}) =>
      _replaceSpell(spell, spell.copyWith(onSelf: onSelf));

  /// Pays the upkeep of [spell] for one more round. Does nothing and returns
  /// false when it cannot be extended or Mana is not enough. Armour strain is
  /// paid on a cast only. With [isPaid] the Mana was spent before.
  bool extendSpell(ActiveSpell spell, {bool isPaid = false}) {
    if (!spell.canExtend) return false;
    if (!isPaid && !spendMana(spell.upkeep!)) return false;

    final left = spell.extensionsLeft;
    _replaceSpell(
      spell,
      spell.copyWith(
        roundsLeft: (spell.roundsLeft ?? 0) + 1,
        extensionsLeft: left == null ? null : left - 1,
      ),
    );
    return true;
  }

  /// Its effects are on the battle map now, by [castId].
  void putSpellOnMap(ActiveSpell spell, String castId) =>
      _replaceSpell(spell, spell.copyWith(castId: castId, isOnMap: true));

  void _replaceSpell(ActiveSpell spell, ActiveSpell changed) =>
      _spells = List.unmodifiable([
        for (final other in _spells) identical(other, spell) ? changed : other,
      ]);

  // A round of every spell passes. One that can be extended stays at 0 for
  // the player to pay; one still not paid a turn later is over.
  void _passSpellRound() {
    _spells = List.unmodifiable([
      for (final spell in _spells)
        if (spell.roundsLeft case final rounds?) ...[
          if (rounds > 1 || (rounds == 1 && spell.canExtend))
            spell.copyWith(roundsLeft: rounds - 1),
        ] else
          spell,
    ]);
  }

  // An effect until the next test lasts through one more turn.
  void _ageNextTestEffects() {
    bool waits(CombatEffect effect) =>
        effect.kind.duration == EffectDuration.nextTest;

    _effects = List.unmodifiable([
      for (final effect in _effects)
        if (!waits(effect))
          effect
        else if (!effect.isFromEarlierTurn)
          CombatEffect(
            effect.kind,
            amount: effect.amount,
            isFromEarlierTurn: true,
          ),
    ]);
  }

  void _resetTurn() {
    majorActionsUsed = 0;
    minorActionsUsed = 0;
    hasHalfMoveLeft = false;
    metersLeft = 0;
    runMetersLeft = 0;
    metersPaid = 0;
    runMetersPaid = 0;
    canMoveBecomeRun = false;
  }

  void _endEffects(Set<EffectDuration> durations) =>
      _keepEffects((effect) => !durations.contains(effect.kind.duration));

  void _keepEffects(bool Function(CombatEffect effect) test) =>
      _effects = List.unmodifiable(_effects.where(test));

  /// Defence: 10 + Dexterity + [shieldBonus] while [shieldActive] +
  /// [mountedBonus] + [talentBonus] + [effectBonus].
  ///
  /// [shieldBonus] is the bonus of the equipped shield (see
  /// ShieldDefenceService.bonus). [mountedBonus] is the Defence talents add
  /// while mounted (see MountedCombatService.defenceBonus), [talentBonus] the
  /// one they always add (see OwnBonusService.defenceBonus). [effectBonus] is
  /// that of the actions in effect (see CombatEffectService). The shield
  /// bonus includes its custom value; the one of Defence is not included.
  int calculateDefence(
    int dexterity, {
    int shieldBonus = 0,
    int mountedBonus = 0,
    int talentBonus = 0,
    int effectBonus = 0,
  }) {
    return 10 +
        dexterity +
        (shieldActive ? shieldBonus + customValue(CombatStat.shieldBonus) : 0) +
        mountedBonus +
        talentBonus +
        effectBonus;
  }

  int calculateBaseSpeed(String race) {
    switch (race.trim().toLowerCase()) {
      case 'dwarf':
        return 8;
      case 'elf':
        return 12;
      case 'human':
      case 'qunari':
        return 10;
      default:
        return 10;
    }
  }

  /// Speed: the base Speed of [race] + Dexterity - [armorPenalty] (see
  /// ArmorPenaltyService.speedPenalty), with the custom values of the
  /// penalty and of Speed.
  int calculateSpeed({
    required String race,
    required int dexterity,
    int armorPenalty = 0,
  }) {
    return calculateBaseSpeed(race) +
        dexterity -
        armorPenalty +
        customValue(CombatStat.armorPenalty) +
        customValue(CombatStat.speed);
  }

  int calculateCharge(int speed) => speed ~/ 2 + customValue(CombatStat.charge);

  int calculateRun(int speed) => speed * 2 + customValue(CombatStat.run);
}
