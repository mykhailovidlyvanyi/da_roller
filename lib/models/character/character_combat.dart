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
    this.damageTaken,
    this.includeArmor = true,
    this.isMounted = false,
    int dyingRoundsPassed = 0,
  }) : _maxHealth = maxHealth < 0 ? 0 : maxHealth,
       _currentHealth = currentHealth.clamp(0, maxHealth < 0 ? 0 : maxHealth),
       _dyingRoundsPassed = 0 {
    this.maxMana = maxMana;
    this.currentMana = currentMana;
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
    if (!isDying) _dyingRoundsPassed = 0;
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
