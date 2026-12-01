//lib/widgets/character/combat/combat_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/widgets/character/combat/combat_column.dart';
import 'package:da_roller/widgets/character/combat/combat_stat_card.dart';
import 'package:da_roller/widgets/character/common/section_title.dart';

class CombatSection extends StatelessWidget {
  final CharacterCombat combat;
  final int dexterity;
  final String race;
  final ValueChanged<CharacterCombat> onChanged;

  const CombatSection({
    super.key,
    required this.combat,
    required this.dexterity,
    required this.race,
    required this.onChanged,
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
    final defence = combat.calculateDefence(dexterity);

    final speed = combat.calculateSpeed(race: race, dexterity: dexterity);

    final charge = combat.calculateCharge(speed);
    final run = combat.calculateRun(speed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'COMBAT', subtitle: 'Combat statistics'),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 16,
          children: [
            CombatColumn(
              title: 'DEFENSE',
              children: [
                _stat(
                  title: 'Defence',
                  value: defence,
                  onChanged: (_) {},
                  editable: false,
                ),
                _stat(
                  title: 'Shield bonus',
                  value: combat.shieldBonus,
                  onChanged: (v) {
                    if (v != null) {
                      combat.shieldBonus = v;
                      onChanged(combat);
                    }
                  },
                ),
                CombatStatCard(
                  title: 'Shield active',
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
              title: 'ARMOR',
              children: [
                _stat(
                  title: 'Armor',
                  value: combat.armor,
                  onChanged: (v) {
                    if (v != null) {
                      combat.armor = v;
                      onChanged(combat);
                    }
                  },
                ),
                _stat(
                  title: 'Armor penalty',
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
              title: 'MOVEMENT',
              children: [
                _stat(
                  key: const ValueKey('combat_speed'),
                  title: 'Speed',
                  value: speed,
                  onChanged: (_) {},
                  editable: false,
                ),
                _stat(
                  title: 'Charge',
                  value: charge,
                  onChanged: (_) {},
                  editable: false,
                ),
                _stat(
                  title: 'Run',
                  value: run,
                  onChanged: (_) {},
                  editable: false,
                ),
              ],
            ),
            CombatColumn(
              title: 'HEALTH',
              children: [
                _stat(
                  title: 'Max health',
                  value: combat.maxHealth,
                  onChanged: (v) {
                    if (v != null) {
                      combat.maxHealth = v;
                      onChanged(combat);
                    }
                  },
                ),
                _stat(
                  title: 'Current health',
                  value: combat.currentHealth,
                  onChanged: (v) {
                    if (v != null) {
                      combat.currentHealth = v;
                      onChanged(combat);
                    }
                  },
                ),
              ],
            ),
            CombatColumn(
              title: 'MANA',
              children: [
                _stat(
                  title: 'Max mana',
                  value: combat.maxMana,
                  onChanged: (v) {
                    combat.maxMana = v;
                    onChanged(combat);
                  },
                ),
                _stat(
                  title: 'Current mana',
                  value: combat.currentMana,
                  onChanged: (v) {
                    combat.currentMana = v;
                    onChanged(combat);
                  },
                ),
              ],
            ),
            CombatColumn(
              title: 'DAMAGE',
              children: [
                CombatStatCard(
                  title: 'Damage taken',
                  value: combat.damageTaken,
                  isAlwaysEditing: true,
                  onValueChanged: _applyDamage,
                ),
                CombatStatCard(
                  title: 'Include armor',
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
