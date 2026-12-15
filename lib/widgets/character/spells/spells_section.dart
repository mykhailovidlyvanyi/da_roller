//lib/widgets/character/spells/spells_section.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/widgets/character/common/fold_toggle.dart';
import 'package:da_roller/widgets/character/common/header_cell.dart';
import 'package:da_roller/widgets/character/spells/grimoire_dialog.dart';
import 'package:da_roller/widgets/character/spells/spell_list_details.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// The spells of the character on the sheet: one row per spell with its
// short stats, the power step, the casting button, which spends the Mana
// and rolls, and the damage or healing roll. The Grimoire button and a tap
// on a spell name open the full descriptions.
class SpellsSection extends StatefulWidget {
  final List<Spell> spells;
  final List<CharacterAttribute> attributes;

  // Mana is spent from it, as with the spell cost of the combat section.
  final CharacterCombat combat;
  final ValueChanged<CharacterCombat> onCombatChanged;

  // Extra Mana every spell costs in the equipped armor.
  final int armorStrain;

  final ValueChanged<DiceRoll> onRoll;

  // False while the dice roll or the character cannot act.
  final bool canAct;

  // Whether the rows are shown. Only used with onToggleExpanded.
  final bool expanded;

  // Folds or unfolds the rows. Null hides the arrow in the header.
  final VoidCallback? onToggleExpanded;

  const SpellsSection({
    super.key,
    required this.spells,
    required this.attributes,
    required this.combat,
    required this.onCombatChanged,
    required this.armorStrain,
    required this.onRoll,
    this.canAct = true,
    this.expanded = true,
    this.onToggleExpanded,
  });

  @override
  State<SpellsSection> createState() => _SpellsSectionState();
}

class _SpellsSectionState extends State<SpellsSection> {
  static const double _rowHeight = 64;

  // The power step of each spell, by spell id. A spell not here is at its
  // weakest version.
  final Map<String, int> _steps = {};

  int _stepOf(Spell spell) {
    final highest = _highestStep(spell);
    final step = _steps[spell.id] ?? 0;

    // Mana spent since the step was raised can leave it out of reach.
    return step > highest ? highest : step;
  }

  int _highestStep(Spell spell) {
    return SpellRollService.highestStep(
      spell,
      availableMana: widget.combat.availableMana,
      armorStrain: widget.armorStrain,
    );
  }

  void _setStep(Spell spell, int step) {
    setState(() => _steps[spell.id] = step);
  }

  void _openGrimoire([String? spellId]) {
    GrimoireDialog.show(
      context,
      spells: widget.spells,
      initialSpellId: spellId ?? widget.spells.firstOrNull?.id,
    );
  }

  // Spends the Mana of the step and rolls the casting roll. Rolls nothing
  // and says why when Mana is not enough.
  void _cast(Spell spell) {
    final l10n = context.l10n;
    final step = _stepOf(spell);
    final cost = spell.manaCostAt(step);
    final combat = widget.combat;

    if (!combat.spendMana(cost, armorStrain: widget.armorStrain)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.notEnoughManaForSpell(
              cost + widget.armorStrain,
              combat.availableMana,
            ),
          ),
        ),
      );
      return;
    }

    widget.onCombatChanged(combat);
    widget.onRoll(
      SpellRollService.createCastingRoll(
        spell: spell,
        attributes: widget.attributes,
        attributeLabel: l10n.attribute,
        focusLabel: l10n.focus,
        step: step,
      ),
    );
  }

  void _rollEffect(Spell spell) {
    final l10n = context.l10n;
    final roll = SpellRollService.createEffectRoll(
      spell: spell,
      step: _stepOf(spell),
      attributes: widget.attributes,
      attributeLabel: l10n.attribute,
      bonusLabel: l10n.spellBonus,
    );

    if (roll != null) widget.onRoll(roll);
  }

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
          if (!widget.expanded)
            FoldedTableHeader(
              title: l10n.spells.toUpperCase(),
              onUnfold: widget.onToggleExpanded ?? () {},
            )
          else
            // One header row, as in the weapon tables: the title over the
            // spell names, the column labels, the fold arrow at the end.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: Text(
                        l10n.spells.toUpperCase(),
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
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: widget.onToggleExpanded == null
                          ? null
                          : FoldToggle(
                              expanded: widget.expanded,
                              onPressed: widget.onToggleExpanded!,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          if (widget.expanded) ...[
            for (final spell in widget.spells)
              SizedBox(height: _rowHeight, child: _buildRow(context, spell)),
            // At the bottom, where the weapon tables have Add Weapon.
            Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Tooltip(
                message: l10n.openGrimoireTooltip,
                child: TextButton.icon(
                  key: const ValueKey('open-grimoire'),
                  onPressed: widget.spells.isEmpty
                      ? null
                      : () => _openGrimoire(),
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
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, Spell spell) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final step = _stepOf(spell);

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
              onTap: () => _openGrimoire(spell.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      getSpellText(spell.nameId, languageCode),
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
          Expanded(flex: 2, child: _buildMana(spell, step, l10n)),
          Expanded(
            flex: 1,
            child: Text(
              '${spell.targetNumber}',
              textAlign: TextAlign.center,
              style: _valueStyle,
            ),
          ),
          Expanded(flex: 3, child: _buildResist(spell, languageCode, l10n)),
          Expanded(flex: 3, child: _buildPower(spell, step, l10n)),
          Expanded(flex: 2, child: _buildEffect(spell, step, l10n)),
          Expanded(flex: 2, child: _buildActions(spell, step, l10n)),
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
  Widget _buildMana(Spell spell, int step, AppLocalizations l10n) {
    final strain = widget.armorStrain;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${spell.manaCostAt(step)}',
          key: ValueKey('spell-cost-${spell.id}'),
          style: _valueStyle,
        ),
        if (strain > 0) ...[
          const SizedBox(width: 4),
          Tooltip(
            message: l10n.armorStrainTooltip(strain),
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
    final power = SpellRollService.spellpower(spell, widget.attributes);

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

  // What the power step gives, such as 3 hours, as the rows of a scaled
  // spell show it.
  String _stepLabel(Spell spell, int step, AppLocalizations l10n) {
    final amount = spell.amountAt(step);
    final unit = spell.scaling?.unit;

    if (amount == null || unit == null) return l10n.spellPowerStep(step + 1);

    final text = switch (unit) {
      SpellScalingUnit.round => l10n.spellRounds(amount),
      SpellScalingUnit.minute => l10n.spellMinutes(amount),
      SpellScalingUnit.hour => l10n.spellHours(amount),
      SpellScalingUnit.target => l10n.spellTargets(amount),
    };

    // Without a base amount the units are added to what an attribute gives.
    return spell.scaling!.baseAmount == null ? '+$text' : text;
  }

  // "-" and "+" around what the step gives. "-" is disabled at the weakest
  // version, "+" at the strongest one or when Mana does not pay for more.
  Widget _buildPower(Spell spell, int step, AppLocalizations l10n) {
    final scaling = spell.scaling;

    if (scaling == null) {
      return const Text(
        '-',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.muted, fontSize: 13),
      );
    }

    final highest = _highestStep(spell);
    final canWeaken = step > 0;
    final canStrengthen = step < highest;
    final isAtLimit = spell.maxStep != null && step >= spell.maxStep!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _stepButton(
          key: ValueKey('spell-weaken-${spell.id}'),
          icon: Icons.remove,
          tooltip: canWeaken
              ? l10n.spellWeaken(scaling.stepCost)
              : l10n.spellWeakest,
          onPressed: canWeaken ? () => _setStep(spell, step - 1) : null,
        ),
        Flexible(
          child: Text(
            _stepLabel(spell, step, l10n),
            key: ValueKey('spell-step-${spell.id}'),
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(color: AppColors.foreground, fontSize: 12),
          ),
        ),
        _stepButton(
          key: ValueKey('spell-strengthen-${spell.id}'),
          icon: Icons.add,
          tooltip: canStrengthen
              ? l10n.spellStrengthen(scaling.stepCost)
              : isAtLimit
              ? l10n.spellStrongest
              : l10n.spellNotEnoughManaToStrengthen,
          onPressed: canStrengthen ? () => _setStep(spell, step + 1) : null,
        ),
      ],
    );
  }

  Widget _stepButton({
    required Key key,
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      key: key,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 16,
        color: onPressed == null ? AppColors.disabled : AppColors.action,
      ),
    );
  }

  // The damage or healing of the step, such as 2d6 + 3 pen.
  Widget _buildEffect(Spell spell, int step, AppLocalizations l10n) {
    final roll = spell.rollAt(step);

    if (roll == null) {
      return const Text(
        '-',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.muted, fontSize: 13),
      );
    }

    final text = formatDamage(
      roll.diceCount,
      SpellRollService.effectModifier(roll, widget.attributes),
    );
    final isHealing = roll.kind == SpellRollKind.healing;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          text,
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

  Widget _buildActions(Spell spell, int step, AppLocalizations l10n) {
    final canAct = widget.canAct;
    final roll = spell.rollAt(step);
    final isHealing = roll?.kind == SpellRollKind.healing;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          key: ValueKey('spell-cast-${spell.id}'),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          tooltip: l10n.spellCastTooltip(
            spell.manaCostAt(step) + widget.armorStrain,
          ),
          onPressed: canAct ? () => _cast(spell) : null,
          icon: Icon(
            Icons.auto_fix_high,
            size: 19,
            color: canAct ? AppColors.mana : AppColors.disabled,
          ),
        ),
        if (roll == null)
          const SizedBox(width: 36, height: 36)
        else
          IconButton(
            key: ValueKey('spell-effect-roll-${spell.id}'),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            tooltip: isHealing ? l10n.spellRollHealing : l10n.rollDamage,
            onPressed: canAct ? () => _rollEffect(spell) : null,
            icon: Icon(
              isHealing ? Icons.favorite : Icons.heart_broken,
              size: 18,
              color: !canAct
                  ? AppColors.disabled
                  : isHealing
                  ? AppColors.health
                  : AppColors.damageRoll,
            ),
          ),
      ],
    );
  }
}
