//lib/widgets/character/spells/spells_section.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/widgets/character/common/header_cell.dart';
import 'package:da_roller/widgets/character/spells/spell_cast_buttons.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';
import 'package:da_roller/widgets/character/spells/spell_list_details.dart';
import 'package:da_roller/widgets/character/spells/spell_power_stepper.dart';

// The spells of the character on the sheet: one row per spell with its
// short stats, the power step, the casting button, which spends the Mana and
// the action and rolls, and the damage or healing roll. The Grimoire button
// and a tap on a spell name open the full descriptions.
class SpellsSection extends StatelessWidget {
  static const double _rowHeight = 64;

  final List<Spell> spells;
  final SpellCasting casting;

  // Opens the grimoire on a spell, or on the first one for null.
  final ValueChanged<String?> onOpenGrimoire;

  const SpellsSection({
    super.key,
    required this.spells,
    required this.casting,
    required this.onOpenGrimoire,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      key: const ValueKey('spells-section'),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Center(
                    child: Text(
                      l10n.itemName.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                for (final (label, flex) in [
                  (l10n.mana.toUpperCase(), 2),
                  (l10n.spellTargetNumberShort, 1),
                  (l10n.spellResist.toUpperCase(), 3),
                  (l10n.spellPower.toUpperCase(), 3),
                  (l10n.spellEffect.toUpperCase(), 2),
                ])
                  HeaderCell(text: label, flex: flex),
                const Spacer(flex: 2),
              ],
            ),
          ),
          for (final spell in spells)
            SizedBox(height: _rowHeight, child: _buildRow(context, spell)),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Tooltip(
              message: l10n.openGrimoireTooltip,
              child: TextButton.icon(
                key: const ValueKey('open-grimoire'),
                onPressed: spells.isEmpty ? null : () => onOpenGrimoire(null),
                icon: const Icon(Icons.auto_stories_outlined, size: 18),
                label: Text(l10n.grimoire),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.action,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, Spell spell) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Container(
      key: ValueKey('spell-row-${spell.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: InkWell(
              onTap: () => onOpenGrimoire(spell.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      getSpellName(spell, languageCode),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${spellSchoolAndType(spell, languageCode)} - '
                      '${getSpellText(spell.castingTime.nameId, languageCode)}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(flex: 2, child: _buildMana(spell, l10n)),
          Expanded(
            flex: 1,
            child: Text(
              '${spell.targetNumber}',
              textAlign: TextAlign.center,
              style: _valueStyle,
            ),
          ),
          Expanded(flex: 3, child: _buildResist(spell, languageCode, l10n)),
          Expanded(flex: 3, child: _buildPower(spell)),
          Expanded(flex: 2, child: _buildEffect(spell, l10n)),
          Expanded(
            flex: 2,
            child: Center(
              child: SpellCastButtons(
                spell: spell,
                casting: casting,
                keyPrefix: 'spell',
                keepsRollRoom: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _valueStyle = TextStyle(
    color: AppColors.foreground,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  // The cost of the step and, in armor, the strain paid on top.
  Widget _buildMana(Spell spell, AppLocalizations l10n) {
    final strain = casting.extraCost;
    final isTooMuch = casting.costOf(spell) > casting.combat.availableMana;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${spell.manaCostAt(casting.stepOf(spell))}',
          key: ValueKey('spell-cost-${spell.id}'),
          style: isTooMuch
              ? _valueStyle.copyWith(color: AppColors.error)
              : _valueStyle,
        ),
        if (strain > 0) ...[
          const SizedBox(width: 4),
          Tooltip(
            message: casting.spellsCost == 0
                ? l10n.armorStrainTooltip(strain)
                : l10n.extraManaTooltip(strain),
            child: Text(
              '+$strain',
              style: const TextStyle(color: AppColors.warning, fontSize: 11),
            ),
          ),
        ],
      ],
    );
  }

  // "Constitution (Stamina) vs 17": the test of the targets against the
  // spellpower, or the spellpower alone for a spell without a test.
  Widget _buildResist(Spell spell, String languageCode, AppLocalizations l10n) {
    final power = casting.spellpower(spell);

    if (!spell.hasTest) {
      return Tooltip(
        message: l10n.spellNoResist(power),
        child: const Text(
          '-',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      );
    }

    final attribute = focuses
        .firstWhereOrNull((focus) => focus.id == spell.testFocusIds.first)
        ?.attribute;
    final focusNames = spell.testFocusIds
        .map((id) => getCharacterFocusName(id, languageCode))
        .join(' / ');
    final test = attribute == null
        ? focusNames
        : '${getAttributeShortName(attribute, languageCode)} ($focusNames)';

    return Text(
      l10n.spellResistAgainst(test, power),
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: AppColors.foreground, fontSize: 12),
    );
  }

  Widget _buildPower(Spell spell) {
    if (spell.scaling == null) {
      return const Text(
        '-',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.muted, fontSize: 13),
      );
    }

    return SpellPowerStepper(
      spell: spell,
      casting: casting,
      keyPrefix: 'spell',
    );
  }

  // The damage or healing of the step, such as 2d6 + 3 pen.
  Widget _buildEffect(Spell spell, AppLocalizations l10n) {
    final roll = casting.effectOf(spell);

    if (roll == null) {
      return const Text(
        '-',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.muted, fontSize: 13),
      );
    }

    final isHealing = roll.kind == SpellRollKind.healing;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          casting.effectText(spell)!,
          key: ValueKey('spell-effect-${spell.id}'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isHealing ? AppColors.health : AppColors.foreground,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (roll.isPenetrating)
          Tooltip(
            message: l10n.spellPenetratingTooltip,
            child: Text(
              l10n.spellPenetratingShort,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ),
      ],
    );
  }
}
