//lib/widgets/character/combat/combat_section.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/services/mounted_combat_service.dart';
import 'package:da_roller/services/recovery_service.dart';
import 'package:da_roller/widgets/character/combat/combat_column.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';
import 'package:da_roller/widgets/character/combat/dying_rounds_card.dart';
import 'package:da_roller/widgets/character/combat/recovery_action_card.dart';
import 'package:da_roller/widgets/character/common/section_title.dart';

class CombatSection extends StatelessWidget {
  final CharacterCombat combat;
  final int dexterity;

  /// Sets how many rounds a dying character lives (Constitution + 2) and
  /// how much Health a breather and sleep restore.
  final int constitution;

  /// Adds to the Health a breather and sleep restore.
  final int level;

  /// Added to the 1d6 of an hour of rest for Mana. Shown in its tooltip.
  final int magic;
  final String race;
  final ValueChanged<CharacterCombat> onChanged;

  /// Talents of the character, for the Defence bonus while mounted.
  final List<CharacterTalent> talents;

  /// Rolls one hour of rest for Mana (1d6 + Magic) on the dice panel. Null
  /// while the character cannot roll.
  final VoidCallback? onRestManaHour;

  /// Strain of the equipped armour: extra Mana for each spell.
  final int armorStrain;

  /// Whether the armour column shows [armorStrain]: only for Mages.
  final bool showArmorStrain;

  const CombatSection({
    super.key,
    required this.combat,
    required this.dexterity,
    required this.constitution,
    required this.level,
    required this.magic,
    required this.race,
    required this.onChanged,
    this.talents = const [],
    this.onRestManaHour,
    this.armorStrain = 0,
    this.showArmorStrain = false,
  });

  void _applyDamage(int? damageTaken) {
    if (damageTaken != null) {
      final damage = combat.includeArmor
          ? damageTaken - combat.armor
          : damageTaken;

      combat.takeDamage(damage);
    }

    combat.damageTaken = null;
    onChanged(combat);
  }

  void _applyHealing(int? healing) {
    if (healing != null) combat.heal(healing);
    onChanged(combat);
  }

  // Spends nothing and says why when Mana is not enough.
  void _castSpell(BuildContext context, int? cost) {
    if (cost == null) return;

    if (!combat.spendMana(cost, armorStrain: armorStrain)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.notEnoughManaForSpell(
              cost + armorStrain,
              combat.availableMana,
            ),
          ),
        ),
      );
      return;
    }

    onChanged(combat);
  }

  void _heal(int amount) {
    combat.heal(amount);
    onChanged(combat);
  }

  void _restoreAllMana() {
    combat.restoreAllMana();
    onChanged(combat);
  }

  Widget _stat({
    Key? key,
    required String title,
    required int? value,
    required ValueChanged<int?> onChanged,
    bool editable = true,
    String? tooltip,
    VoidCallback? onClear,
    bool hasClearButton = false,
    String? clearTooltip,
  }) {
    return CombatStatCard(
      key: key,
      title: title,
      value: value,
      isEditable: editable,
      tooltip: tooltip,
      hasClearButton: hasClearButton,
      onClear: onClear,
      clearTooltip: clearTooltip,
      onValueChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final defence = combat.calculateDefence(
      dexterity,
      mountedBonus: MountedCombatService.defenceBonus(
        isMounted: combat.isMounted,
        talents: talents,
      ),
    );

    final speed = combat.calculateSpeed(race: race, dexterity: dexterity);

    final charge = combat.calculateCharge(speed);
    final run = combat.calculateRun(speed);
    final l10n = context.l10n;

    final breatherHealing = RecoveryService.breatherHealing(
      constitution: constitution,
      level: level,
    );
    final sleepHealing = RecoveryService.sleepHealing(
      constitution: constitution,
      level: level,
    );
    // Rests show what they really restore: never more than is missing.
    final missingHealth = combat.maxHealth - combat.currentHealth;
    final breatherGain = min(breatherHealing, missingHealth);
    final sleepGain = min(sleepHealing, missingHealth);
    final maxMana = combat.maxMana;
    final missingMana = maxMana == null
        ? 0
        : maxMana - (combat.currentMana ?? 0);

    // Why a rest is off, or null while it can restore something. A dying
    // character needs someone else's healing.
    String? healthRestBlock() {
      if (combat.isDying) return l10n.dyingRestTooltip;
      if (missingHealth <= 0) return l10n.healthFullTooltip;
      return null;
    }

    String? manaRestBlock() {
      if (combat.isDying) return l10n.dyingRestTooltip;
      if (missingMana <= 0) return l10n.manaFullTooltip;
      return null;
    }

    final healthBlock = healthRestBlock();
    // A dying character has no Health left to lose and gets no bonuses.
    final canTakeDamage = combat.currentHealth > 0;
    final canGetBonus = !combat.isDying;
    final manaBlock = manaRestBlock();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: l10n.combat.toUpperCase(),
          subtitle: l10n.combatStatistics,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 16,
          children: [
            CombatColumn(
              title: l10n.defense.toUpperCase(),
              children: [
                _stat(
                  title: l10n.defence,
                  value: defence,
                  onChanged: (_) {},
                  editable: false,
                ),
                _stat(
                  title: l10n.shieldBonus,
                  value: combat.shieldBonus,
                  onChanged: (v) {
                    if (v != null) {
                      combat.shieldBonus = v;
                      onChanged(combat);
                    }
                  },
                ),
                CombatStatCard(
                  title: l10n.shieldActive,
                  isToggle: true,
                  toggleValue: combat.shieldActive,
                  onToggleChanged: (v) {
                    combat.shieldActive = v;
                    onChanged(combat);
                  },
                ),
              ],
            ),
            CombatColumn(
              title: l10n.armor.toUpperCase(),
              children: [
                _stat(
                  title: l10n.armor,
                  value: combat.armor,
                  onChanged: (v) {
                    if (v != null) {
                      combat.armor = v;
                      onChanged(combat);
                    }
                  },
                ),
                _stat(
                  title: l10n.armorPenalty,
                  value: combat.armorPenalty,
                  onChanged: (v) {
                    if (v != null) {
                      combat.armorPenalty = v;
                      onChanged(combat);
                    }
                  },
                ),
                if (showArmorStrain)
                  _stat(
                    key: const ValueKey('combat_armor_strain'),
                    title: l10n.armorStrain,
                    value: armorStrain,
                    tooltip: l10n.armorStrainTooltip(armorStrain),
                    onChanged: (_) {},
                    editable: false,
                  ),
              ],
            ),
            CombatColumn(
              title: l10n.movement.toUpperCase(),
              children: [
                _stat(
                  key: const ValueKey('combat_speed'),
                  title: l10n.speed,
                  value: speed,
                  onChanged: (_) {},
                  editable: false,
                ),
                _stat(
                  title: l10n.charge,
                  value: charge,
                  onChanged: (_) {},
                  editable: false,
                ),
                _stat(
                  title: l10n.run,
                  value: run,
                  onChanged: (_) {},
                  editable: false,
                ),
                CombatStatCard(
                  key: const ValueKey('combat_mounted'),
                  title: l10n.mounted,
                  isToggle: true,
                  toggleValue: combat.isMounted,
                  onToggleChanged: (v) {
                    combat.isMounted = v;
                    onChanged(combat);
                  },
                ),
              ],
            ),
            CombatColumn(
              title: l10n.health.toUpperCase(),
              children: [
                _stat(
                  title: l10n.maxHealth,
                  value: combat.maxHealth,
                  onChanged: (v) {
                    if (v != null) {
                      combat.maxHealth = v;
                      onChanged(combat);
                    }
                  },
                ),
                _stat(
                  title: l10n.currentHealth,
                  value: combat.currentHealth,
                  onChanged: (v) {
                    if (v != null) {
                      combat.currentHealth = v;
                      onChanged(combat);
                    }
                  },
                ),
                _stat(
                  key: const ValueKey('combat_bonus_health'),
                  title: l10n.bonusHealth,
                  value: combat.bonusHealth,
                  editable: canGetBonus,
                  tooltip: canGetBonus
                      ? l10n.bonusHealthTooltip
                      : l10n.bonusBlockedTooltip,
                  hasClearButton: true,
                  clearTooltip: l10n.clearBonusHealth,
                  onClear: combat.bonusHealth > 0
                      ? () {
                          combat.bonusHealth = 0;
                          onChanged(combat);
                        }
                      : null,
                  onChanged: (v) {
                    if (v != null) {
                      combat.bonusHealth = v;
                      onChanged(combat);
                    }
                  },
                ),
                if (combat.isDying)
                  DyingRoundsCard(
                    rounds: CharacterCombat.dyingRounds(constitution),
                    roundsPassed: combat.dyingRoundsPassed,
                    onRoundsPassedChanged: (v) {
                      combat.dyingRoundsPassed = v;
                      onChanged(combat);
                    },
                  ),
                RecoveryActionCard(
                  key: const ValueKey('recovery_breather'),
                  title: l10n.breather(RecoveryService.breatherMinutes),
                  value: '+$breatherGain',
                  color: RecoveryActionCard.healthColor,
                  tooltip:
                      healthBlock ??
                      l10n.breatherTooltip(
                        RecoveryService.breatherBase,
                        constitution,
                        level,
                        breatherHealing,
                        breatherGain,
                      ),
                  onTap: healthBlock != null
                      ? null
                      : () => _heal(breatherHealing),
                ),
                RecoveryActionCard(
                  key: const ValueKey('recovery_sleep'),
                  title: l10n.sleep(RecoveryService.sleepHours),
                  value: '+$sleepGain',
                  color: RecoveryActionCard.healthColor,
                  tooltip:
                      healthBlock ??
                      l10n.sleepTooltip(
                        RecoveryService.sleepHours,
                        RecoveryService.sleepBase,
                        constitution,
                        level,
                        sleepHealing,
                        sleepGain,
                      ),
                  onTap: healthBlock != null ? null : () => _heal(sleepHealing),
                ),
              ],
            ),
            CombatColumn(
              title: l10n.mana.toUpperCase(),
              children: [
                _stat(
                  title: l10n.maxMana,
                  value: combat.maxMana,
                  onChanged: (v) {
                    combat.maxMana = v;
                    onChanged(combat);
                  },
                ),
                _stat(
                  title: l10n.currentMana,
                  value: combat.currentMana,
                  onChanged: (v) {
                    combat.currentMana = v;
                    onChanged(combat);
                  },
                ),
                _stat(
                  key: const ValueKey('combat_bonus_mana'),
                  title: l10n.bonusMana,
                  value: combat.bonusMana,
                  editable: canGetBonus,
                  tooltip: canGetBonus
                      ? l10n.bonusManaTooltip
                      : l10n.bonusBlockedTooltip,
                  hasClearButton: true,
                  clearTooltip: l10n.clearBonusMana,
                  onClear: combat.bonusMana > 0
                      ? () {
                          combat.bonusMana = 0;
                          onChanged(combat);
                        }
                      : null,
                  onChanged: (v) {
                    if (v != null) {
                      combat.bonusMana = v;
                      onChanged(combat);
                    }
                  },
                ),
                if (maxMana != null) ...[
                  CombatStatCard(
                    key: const ValueKey('combat_spell_cost'),
                    title: l10n.spellCost,
                    isAlwaysEditing: true,
                    isEditable: combat.availableMana > 0,
                    tooltip: combat.availableMana > 0
                        ? l10n.spellCostTooltip(armorStrain)
                        : l10n.spellBlockedTooltip,
                    autofocus: false,
                    onValueChanged: (cost) => _castSpell(context, cost),
                  ),
                  RecoveryActionCard(
                    key: const ValueKey('recovery_mana_hour'),
                    title: l10n.restManaHour,
                    value: '🎲',
                    color: RecoveryActionCard.manaColor,
                    tooltip:
                        manaBlock ??
                        l10n.restManaHourTooltip(
                          magic,
                          // Never more than is missing.
                          min(
                            RecoveryService.maxRestManaPerHour(magic),
                            missingMana,
                          ),
                        ),
                    onTap: manaBlock != null ? null : onRestManaHour,
                  ),
                  RecoveryActionCard(
                    key: const ValueKey('recovery_mana_full'),
                    title: l10n.restManaFull(RecoveryService.fullManaRestHours),
                    value: '+$missingMana',
                    color: RecoveryActionCard.manaColor,
                    tooltip:
                        manaBlock ??
                        l10n.restManaFullTooltip(
                          RecoveryService.fullManaRestHours,
                          missingMana,
                        ),
                    onTap: manaBlock != null ? null : _restoreAllMana,
                  ),
                ],
              ],
            ),
            CombatColumn(
              title: l10n.damage.toUpperCase(),
              children: [
                CombatStatCard(
                  key: const ValueKey('combat_damage_taken'),
                  title: l10n.damageTaken,
                  value: combat.damageTaken,
                  isAlwaysEditing: true,
                  isEditable: canTakeDamage,
                  tooltip: !canTakeDamage
                      ? l10n.damageBlockedTooltip
                      : combat.includeArmor
                      ? l10n.damageTakenTooltip(combat.armor)
                      : l10n.damageTakenNoArmorTooltip,
                  onValueChanged: _applyDamage,
                ),
                CombatStatCard(
                  title: l10n.includeArmor,
                  isToggle: true,
                  toggleValue: combat.includeArmor,
                  onToggleChanged: (v) {
                    combat.includeArmor = v;
                    onChanged(combat);
                  },
                ),
                CombatStatCard(
                  key: const ValueKey('combat_healing_received'),
                  title: l10n.healingReceived,
                  isAlwaysEditing: true,
                  isEditable: missingHealth > 0,
                  tooltip: missingHealth > 0
                      ? l10n.healingReceivedTooltip(missingHealth)
                      : l10n.healingBlockedTooltip,
                  autofocus: false,
                  onValueChanged: _applyHealing,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
