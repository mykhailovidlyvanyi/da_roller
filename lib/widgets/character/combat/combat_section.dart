//lib/widgets/character/combat/combat_section.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/mounted_combat_service.dart';
import 'package:da_roller/services/recovery_service.dart';
import 'package:da_roller/services/shield_defence_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/combat/combat_column.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';
import 'package:da_roller/widgets/character/combat/dying_rounds_card.dart';
import 'package:da_roller/widgets/character/combat/recovery_action_card.dart';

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

  /// Mages see [armorStrain] in the armour column, and the Mana column even
  /// before their Mana is set. Others see Mana only when they have it.
  final bool isMage;

  /// Defence bonus of the equipped shield, with Weapon and Shield Style
  /// applied. 0 without a shield.
  final int shieldBonus;

  /// Whether a shield is equipped: only then the Shield active toggle shows.
  final bool hasShield;

  /// Whether the shield is put away for a bow, so it gives no bonus.
  final bool isShieldPutAway;

  /// Armor Rating of the equipped armour: taken off the damage.
  final int armorRating;

  /// Armor Rating against penetrating damage: half the rating with Armor
  /// Training Master, otherwise 0.
  final int penetratingArmorRating;

  /// Armour penalty to Speed.
  final int armorPenalty;

  /// Armour penalty to Dexterity, for a character not trained for the
  /// armour. Lowers Defence; Speed already has [armorPenalty].
  final int dexterityPenalty;

  /// Effects of actions that still last: they change Defence. The actions
  /// block lists them.
  final List<ActiveEffect> activeEffects;

  /// Spells that still last: they change Defence, armour and Speed.
  final List<SpellInEffect> spellsInEffect;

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
    this.isMage = false,
    this.shieldBonus = 0,
    this.hasShield = false,
    this.isShieldPutAway = false,
    this.armorRating = 0,
    this.penetratingArmorRating = 0,
    this.armorPenalty = 0,
    this.dexterityPenalty = 0,
    this.activeEffects = const [],
    this.spellsInEffect = const [],
    this.defenceOverride,
    this.speedOverride,
  });

  // Defence and Speed set by hand, as an NPC's stat block gives them. Null
  // works them out from the attributes and the equipment.
  final int? defenceOverride;
  final int? speedOverride;

  // TODO: Add a way to take the Pierce Armor stunt of an attacker: it halves
  // the Armor Rating of this character against that hit.

  int get _spellArmor => spellsInEffect.total((m) => m.armor);

  // Armour taken off the damage taken: none without Include armor, and
  // against penetrating damage only what Armor Training Master leaves.
  int get _armorAgainstDamage {
    if (!combat.includeArmor) return 0;
    return combat.penetratingDamage
        ? penetratingArmorRating
        : armorRating + _spellArmor;
  }

  // Why the shield gives the bonus it does.
  String _shieldBonusTooltip(AppLocalizations l10n) {
    if (isShieldPutAway) return l10n.shieldPutAwayTooltip;

    return switch (ShieldDefenceService.styleLevel(talents)) {
      null => l10n.shieldBonusUntrainedTooltip,
      TalentLevel.master => l10n.shieldBonusMasterTooltip,
      _ => l10n.shieldBonusFullTooltip,
    };
  }

  void _applyDamage(int? damageTaken) {
    if (damageTaken != null) {
      final damage = damageTaken - _armorAgainstDamage;

      combat.takeDamage(damage);
    }

    combat.damageTaken = null;
    onChanged(combat);
  }

  void _applyHealing(int? healing) {
    if (healing != null) combat.heal(healing);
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
    Color valueColor = AppColors.foreground,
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
      valueColor: valueColor,
      onValueChanged: onChanged,
    );
  }

  // Marks a number that effects changed.
  static Color _changedColor(int change) => change > 0
      ? AppColors.added
      : change < 0
      ? AppColors.removed
      : AppColors.foreground;

  @override
  Widget build(BuildContext context) {
    final effectDefence = activeEffects.fold(
      0,
      (sum, active) => sum + active.modifiers.defence,
    );
    final effectMeleeDefence = activeEffects.fold(
      0,
      (sum, active) => sum + active.modifiers.meleeDefence,
    );

    final baseDefence =
        defenceOverride ??
        combat.calculateDefence(
          dexterity - dexterityPenalty,
          shieldBonus: shieldBonus,
          mountedBonus: MountedCombatService.defenceBonus(
            isMounted: combat.isMounted,
            talents: talents,
          ),
        );
    // A spell that sets Defence does not stack with the ones that add to it:
    // the better counts. Actions such as Defend add to either.
    final spellDefence = max(
      baseDefence + spellsInEffect.total((m) => m.defence),
      spellsInEffect.shieldDefence ?? 0,
    );
    final defence = spellDefence + effectDefence;

    final speed =
        speedOverride ??
        combat.calculateSpeed(
              race: race,
              dexterity: dexterity,
              armorPenalty: armorPenalty,
            ) +
            spellsInEffect.total((m) => m.speed);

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
        Wrap(
          spacing: 12,
          runSpacing: 16,
          children: [
            CombatColumn(
              title: l10n.defense.toUpperCase(),
              children: [
                _stat(
                  key: const ValueKey('combat_defence'),
                  title: l10n.defence,
                  value: defence,
                  valueColor: _changedColor(defence - baseDefence),
                  tooltip: dexterityPenalty > 0
                      ? l10n.armorDexterityPenaltyTooltip(dexterityPenalty)
                      : null,
                  onChanged: (_) {},
                  editable: false,
                ),
                if (effectMeleeDefence != 0)
                  _stat(
                    key: const ValueKey('combat_melee_defence'),
                    title: l10n.meleeDefence,
                    value: defence + effectMeleeDefence,
                    valueColor: AppColors.added,
                    onChanged: (_) {},
                    editable: false,
                  ),
                _stat(
                  key: const ValueKey('combat_shield_bonus'),
                  title: l10n.shieldBonus,
                  value: shieldBonus,
                  tooltip: hasShield ? _shieldBonusTooltip(l10n) : null,
                  onChanged: (_) {},
                  editable: false,
                ),
                if (hasShield)
                  CombatStatCard(
                    key: const ValueKey('combat_shield_active'),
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
                  key: const ValueKey('combat_armor_rating'),
                  title: l10n.armor,
                  value: armorRating + _spellArmor,
                  valueColor: _changedColor(_spellArmor),
                  onChanged: (_) {},
                  editable: false,
                ),
                _stat(
                  key: const ValueKey('combat_armor_penalty'),
                  title: l10n.armorPenalty,
                  // In a web build -0 is the JavaScript number -0, which
                  // prints as "-0.0".
                  value: armorPenalty == 0 ? 0 : -armorPenalty,
                  tooltip: dexterityPenalty > 0
                      ? l10n.armorDexterityPenaltyTooltip(dexterityPenalty)
                      : null,
                  onChanged: (_) {},
                  editable: false,
                ),
                if (isMage)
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
                  valueColor: _changedColor(
                    spellsInEffect.total((m) => m.speed),
                  ),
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
                  valueColor: AppColors.health,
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
                  valueColor: AppColors.health,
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
                  valueColor: AppColors.health,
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
            if (isMage || maxMana != null)
              CombatColumn(
                title: l10n.mana.toUpperCase(),
                children: [
                  _stat(
                    valueColor: AppColors.mana,
                    title: l10n.maxMana,
                    value: combat.maxMana,
                    onChanged: (v) {
                      combat.maxMana = v;
                      onChanged(combat);
                    },
                  ),
                  _stat(
                    valueColor: AppColors.mana,
                    title: l10n.currentMana,
                    value: combat.currentMana,
                    onChanged: (v) {
                      combat.currentMana = v;
                      onChanged(combat);
                    },
                  ),
                  _stat(
                    valueColor: AppColors.mana,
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
                      title: l10n.restManaFull(
                        RecoveryService.fullManaRestHours,
                      ),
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
                      : !combat.includeArmor
                      ? l10n.damageTakenNoArmorTooltip
                      : !combat.penetratingDamage
                      ? l10n.damageTakenTooltip(armorRating + _spellArmor)
                      : penetratingArmorRating > 0
                      ? l10n.damageTakenPenetratingTooltip(
                          penetratingArmorRating,
                        )
                      : l10n.damageTakenPenetratingNoArmorTooltip,
                  onValueChanged: _applyDamage,
                ),
                CombatStatCard(
                  key: const ValueKey('combat_penetrating_damage'),
                  title: l10n.penetratingDamage,
                  isToggle: true,
                  toggleValue: combat.penetratingDamage,
                  onToggleChanged: (v) {
                    combat.penetratingDamage = v;
                    onChanged(combat);
                  },
                ),
                CombatStatCard(
                  key: const ValueKey('combat_include_armor'),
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
