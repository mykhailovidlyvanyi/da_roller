//lib/widgets/character/combat/combat_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/services/mounted_combat_service.dart';
import 'package:da_roller/widgets/character/combat/combat_column.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';
import 'package:da_roller/widgets/character/combat/dying_rounds_card.dart';
import 'package:da_roller/widgets/character/common/section_title.dart';

class CombatSection extends StatelessWidget {
  final CharacterCombat combat;
  final int dexterity;

  /// Sets how many rounds a dying character lives (Constitution + 2).
  final int constitution;
  final String race;
  final ValueChanged<CharacterCombat> onChanged;

  /// Talents of the character, for the Defence bonus while mounted.
  final List<CharacterTalent> talents;

  const CombatSection({
    super.key,
    required this.combat,
    required this.dexterity,
    required this.constitution,
    required this.race,
    required this.onChanged,
    this.talents = const [],
  });

  void _applyDamage(int? damageTaken) {
    if (damageTaken != null) {
      final damage = combat.includeArmor
          ? damageTaken - combat.armor
          : damageTaken;

      combat.currentHealth -= damage.clamp(0, combat.currentHealth);
    }

    combat.damageTaken = null;
    onChanged(combat);
  }

  Widget _stat({
    Key? key,
    required String title,
    required int? value,
    required ValueChanged<int?> onChanged,
    bool editable = true,
  }) {
    return CombatStatCard(
      key: key,
      title: title,
      value: value,
      isEditable: editable,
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
                if (combat.isDying)
                  DyingRoundsCard(
                    rounds: CharacterCombat.dyingRounds(constitution),
                    roundsPassed: combat.dyingRoundsPassed,
                    onRoundsPassedChanged: (v) {
                      combat.dyingRoundsPassed = v;
                      onChanged(combat);
                    },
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
              ],
            ),
            CombatColumn(
              title: l10n.damage.toUpperCase(),
              children: [
                CombatStatCard(
                  title: l10n.damageTaken,
                  value: combat.damageTaken,
                  isAlwaysEditing: true,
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
              ],
            ),
          ],
        ),
      ],
    );
  }
}
