//lib/models/character/character_combat.dart
class CharacterCombat {
  int shieldBonus;
  bool shieldActive;

  int armor;
  int armorPenalty;

  int _maxHealth;
  int _currentHealth;

  int? maxMana;
  int? currentMana;

  int? damageTaken;
  bool includeArmor;

  CharacterCombat({
    this.shieldBonus = 0,
    this.shieldActive = false,
    this.armor = 0,
    this.armorPenalty = 0,
    int maxHealth = 30,
    int currentHealth = 30,
    this.maxMana,
    this.currentMana,
    this.damageTaken,
    this.includeArmor = true,
  }) : _maxHealth = maxHealth < 0 ? 0 : maxHealth,
       _currentHealth = currentHealth.clamp(0, maxHealth < 0 ? 0 : maxHealth);

  int get maxHealth => _maxHealth;

  set maxHealth(int value) {
    _maxHealth = value < 0 ? 0 : value;
    _currentHealth = _currentHealth.clamp(0, _maxHealth);
  }

  int get currentHealth => _currentHealth;

  set currentHealth(int value) {
    _currentHealth = value.clamp(0, _maxHealth);
  }

  int calculateDefence(int dexterity) {
    return 10 + dexterity + (shieldActive ? shieldBonus : 0);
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
