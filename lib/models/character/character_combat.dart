//lib/models/character/character_combat.dart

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

  /// Whether the character rides a horse or another mount.
  bool isMounted;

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
    this.isMounted = false,
    int dyingRoundsPassed = 0,
  }) : _maxHealth = maxHealth < 0 ? 0 : maxHealth,
       _currentHealth = currentHealth.clamp(0, maxHealth < 0 ? 0 : maxHealth),
       _bonusHealth = bonusHealth < 0 ? 0 : bonusHealth,
       _bonusMana = bonusMana < 0 ? 0 : bonusMana,
       _dyingRoundsPassed = 0 {
    this.maxMana = maxMana;
    this.currentMana = currentMana;
    if (isDying) _bonusHealth = 0;
    this.dyingRoundsPassed = dyingRoundsPassed;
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

    final fromBonus = amount < _bonusHealth ? amount : _bonusHealth;
    _bonusHealth -= fromBonus;
    currentHealth = _currentHealth - (amount - fromBonus);
  }

  /// Adds [amount] Health, up to max Health. Healing a dying character
  /// ends the dying rounds.
  void heal(int amount) {
    if (amount <= 0) return;
    currentHealth = _currentHealth + amount;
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

  // TODO: Add the Defence bonuses of fighting styles without a shield. Each
  // needs an "activated" toggle and a check of the equipment:
  // - Single Weapon Style: +1 (Novice) or +2 (Expert) after the Activate
  //   action, with one weapon and no shield.
  // - Rogue Evasive (rogue, level 12): +3 instead while Single Weapon Style
  //   is at Master.
  // - Dual Weapon Style Novice: +1 Defence against melee attacks after the
  //   Activate action (or +1 to attack instead), with two weapons and no
  //   shield.
  // TODO: Add +1 Defence from Creation Magic Master.
  // TODO: Add the temporary armour and Defence bonuses of spells, such as
  // Heroic Defense (+5 Defence, +2 Armor), Rock Armor and Arcane Shield.

  /// Defence: 10 + Dexterity + [shieldBonus] while [shieldActive] +
  /// [mountedBonus].
  ///
  /// [shieldBonus] is the bonus of the equipped shield (see
  /// ShieldDefenceService.bonus). [mountedBonus] is the Defence talents add
  /// while mounted (see MountedCombatService.defenceBonus).
  int calculateDefence(
    int dexterity, {
    int shieldBonus = 0,
    int mountedBonus = 0,
  }) {
    return 10 + dexterity + (shieldActive ? shieldBonus : 0) + mountedBonus;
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
  /// ArmorPenaltyService.speedPenalty).
  int calculateSpeed({
    required String race,
    required int dexterity,
    int armorPenalty = 0,
  }) {
    return calculateBaseSpeed(race) + dexterity - armorPenalty;
  }

  int calculateCharge(int speed) => speed ~/ 2;

  int calculateRun(int speed) => speed * 2;
}
