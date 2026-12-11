//lib/models/character/character_combat.dart

// TODO: Rework Defence and Speed calculations when implementing talents.
//
// - Apply Armor Training when calculating armor penalties.
// - Calculate Speed from race, Dexterity, and the applicable armor penalty.
// - Calculate Defence from Dexterity and the equipped shield bonus.
// - Derive Armor Rating and Armor Penalty from equipped armor.
// - Derive Shield Bonus from the equipped shield.
// - Reconsider storing armor and shield stats as editable CharacterCombat fields.
// - Add tests for trained and untrained armor usage.

class CharacterCombat {
  int shieldBonus;
  bool shieldActive;

  int armor;
  int armorPenalty;

  int _maxHealth;
  int _currentHealth;

  int? _maxMana;
  int? _currentMana;

  int _bonusHealth;
  int _bonusMana;

  int? damageTaken;
  bool includeArmor;

  int _dyingRoundsPassed;

  /// Whether the character rides a horse or another mount.
  bool isMounted;

  CharacterCombat({
    this.shieldBonus = 0,
    this.shieldActive = false,
    this.armor = 0,
    this.armorPenalty = 0,
    int maxHealth = 30,
    int currentHealth = 30,
    int? maxMana,
    int? currentMana,
    int bonusHealth = 0,
    int bonusMana = 0,
    this.damageTaken,
    this.includeArmor = true,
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

  /// [mountedBonus] is the Defence talents add while mounted (see
  /// MountedCombatService.defenceBonus).
  int calculateDefence(int dexterity, {int mountedBonus = 0}) {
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

  int calculateSpeed({required String race, required int dexterity}) {
    return calculateBaseSpeed(race) + dexterity - armorPenalty;
  }

  int calculateCharge(int speed) => speed ~/ 2;

  int calculateRun(int speed) => speed * 2;
}
