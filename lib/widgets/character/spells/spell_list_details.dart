//lib/widgets/character/spells/spell_list_details.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_prerequisite.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';

import 'package:da_roller/widgets/character/creation/steps/creation_list_details_layout.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_titles.dart';

// Spells to choose from: the list on the left and the details of the
// viewed spell on the right, with the action the caller puts under its
// name. Shared by the Grimoire step and the level up spell choice.
class SpellListDetails extends StatelessWidget {
  // Shown in the alphabetical order of their names.
  final List<Spell> spells;

  // Spells in the grimoire, checked in the list.
  final Set<String> knownSpellIds;

  // Shows the spells in the grimoire greyed out, as ones that cannot be
  // chosen again.
  final bool dimKnownSpells;

  // The spell whose details are shown. Null, or a spell not in the list,
  // shows a placeholder.
  final String? viewedSpellId;
  final ValueChanged<String> onViewSpell;

  // The button under the name of the viewed spell.
  final Widget Function(Spell spell) actionBuilder;

  const SpellListDetails({
    super.key,
    required this.spells,
    required this.knownSpellIds,
    this.dimKnownSpells = false,
    required this.viewedSpellId,
    required this.onViewSpell,
    required this.actionBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;

    String spellName(Spell spell) => getSpellText(spell.nameId, languageCode);

    final sortedSpells = List.of(spells)
      ..sort((a, b) => spellName(a).compareTo(spellName(b)));

    final viewedSpell = sortedSpells.firstWhereOrNull(
      (spell) => spell.id == viewedSpellId,
    );

    return CreationListDetailsLayout(
      list: _SpellList(
        spells: sortedSpells,
        spellName: spellName,
        languageCode: languageCode,
        knownSpellIds: knownSpellIds,
        dimKnownSpells: dimKnownSpells,
        viewedSpellId: viewedSpell?.id,
        onViewSpell: onViewSpell,
      ),
      details: viewedSpell == null
          ? CreationSelectionPlaceholder(
              icon: Icons.auto_stories_outlined,
              title: l10n.chooseSpell,
              message: l10n.chooseSpellMessage,
            )
          : _SpellDetails(
              spell: viewedSpell,
              languageCode: languageCode,
              action: actionBuilder(viewedSpell),
            ),
    );
  }
}

// "Primal (Attack)": the school with the spell type in brackets.
String spellSchoolAndType(Spell spell, String languageCode) {
  final school = getSpellText(spell.school.nameId, languageCode);
  final type = getSpellText(spell.type.nameId, languageCode);

  return '$school ($type)';
}

class _SpellList extends StatelessWidget {
  final List<Spell> spells;
  final String Function(Spell spell) spellName;
  final String languageCode;
  final Set<String> knownSpellIds;
  final bool dimKnownSpells;
  final String? viewedSpellId;
  final ValueChanged<String> onViewSpell;

  const _SpellList({
    required this.spells,
    required this.spellName,
    required this.languageCode,
    required this.knownSpellIds,
    required this.dimKnownSpells,
    required this.viewedSpellId,
    required this.onViewSpell,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (spells.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.noSpellsAvailable),
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: spells.map((spell) {
        final isKnown = knownSpellIds.contains(spell.id);
        final isDimmed = isKnown && dimKnownSpells;

        return ListTile(
          key: ValueKey('spell_option_${spell.id}'),
          title: Text(spellName(spell)),
          subtitle: Text(
            isDimmed
                ? l10n.spellInGrimoire
                : spellSchoolAndType(spell, languageCode),
          ),
          textColor: isDimmed ? AppColors.secondary : null,
          iconColor: isDimmed ? AppColors.secondary : null,
          selected: spell.id == viewedSpellId,
          trailing: isKnown ? const Icon(Icons.check) : null,
          onTap: () => onViewSpell(spell.id),
        );
      }).toList(),
    );
  }
}

class _SpellDetails extends StatelessWidget {
  final Spell spell;
  final String languageCode;
  final Widget action;

  const _SpellDetails({
    required this.spell,
    required this.languageCode,
    required this.action,
  });

  // "Perception (Hearing / Seeing / Smelling)": the attribute of the test
  // with the focuses the target can pick from.
  String _testLabel() {
    final attribute = focuses
        .firstWhereOrNull((focus) => focus.id == spell.testFocusIds.first)
        ?.attribute;
    final focusNames = spell.testFocusIds
        .map((id) => getCharacterFocusName(id, languageCode))
        .join(' / ');

    if (attribute == null) return focusNames;

    return '${getAttributeName(attribute, languageCode)} ($focusNames)';
  }

  String _prerequisiteLabel(SpellPrerequisite prerequisite) {
    return switch (prerequisite) {
      SpellPrerequisiteSpell(:final spellId) => getSpellText(
        'spell.$spellId.name',
        languageCode,
      ),
      SpellPrerequisiteTalent(:final talentId, :final level) =>
        '${getTalentName('talent.$talentId.name', languageCode)} '
            '(${getTalentLevelName(level, languageCode)})',
      SpellPrerequisiteSpecialization(:final nameId, :final level) =>
        '${getSpellText(nameId, languageCode)} '
            '(${getTalentLevelName(level, languageCode)})',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CreationDetailsTitle(getSpellText(spell.nameId, languageCode)),
        const SizedBox(height: 4),
        Text(spellSchoolAndType(spell, languageCode)),
        const SizedBox(height: 16),
        action,
        const SizedBox(height: 24),
        _InfoRow(label: l10n.spellManaCost, value: spell.manaCostLabel),
        _InfoRow(
          label: l10n.spellCastingTime,
          value: getSpellText(spell.castingTime.nameId, languageCode),
        ),
        _InfoRow(label: l10n.spellTargetNumber, value: '${spell.targetNumber}'),
        if (spell.hasTest) _InfoRow(label: l10n.spellTest, value: _testLabel()),
        if (spell.prerequisites.isNotEmpty)
          _InfoRow(
            label: l10n.spellPrerequisites,
            value: spell.prerequisites.map(_prerequisiteLabel).join(', '),
          ),
        const SizedBox(height: 16),
        CreationSectionTitle(l10n.sectionDescription),
        const SizedBox(height: 8),
        Text(getSpellText(spell.descriptionId, languageCode)),
      ],
    );
  }
}

// One line of spell stats: a bold label and its value.
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
