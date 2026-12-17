//lib/widgets/character/spells/spell_list_details.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_prerequisite.dart';
import 'package:da_roller/models/spells/spell_tree_entry.dart';
import 'package:da_roller/services/character_spell_service.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';

import 'package:da_roller/widgets/character/creation/steps/creation_list_details_layout.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_titles.dart';

// Spells to choose from: the list on the left and the details of the
// viewed spell on the right, with the action the caller puts under its
// name. Shared by the Grimoire step, the level up spell choice and the
// grimoire of the character sheet.
class SpellListDetails extends StatefulWidget {
  // The mage whose spell tree is shown, or null to show the given spells.
  final Character? character;

  // Shown as a tree of their own, all unfolded, when there is no
  // character.
  final List<Spell> spells;

  // Shows the spells in the grimoire greyed out, as ones that cannot be
  // chosen again.
  final bool dimKnownSpells;

  // Opens the tree with the branches of the spells in the grimoire
  // unfolded, so the spells they unlock are in sight.
  final bool expandKnownSpells;

  // The spell whose details are shown. Null, or a spell not in the list,
  // shows a placeholder.
  final String? viewedSpellId;
  final ValueChanged<String> onViewSpell;

  // The button under the name of the viewed spell the character can learn.
  // A spell they cannot learn yet shows what it needs instead.
  final Widget Function(Spell spell) actionBuilder;

  // The given spells, each under the spell it needs when that one is
  // given too. Every branch is unfolded. A search above the list leaves only
  // the spells that match, without the tree.
  const SpellListDetails({
    super.key,
    required this.spells,
    required this.viewedSpellId,
    required this.onViewSpell,
    required this.actionBuilder,
  }) : character = null,
       dimKnownSpells = false,
       expandKnownSpells = false;

  // The spell tree of the mage: every spell under the spell it needs, with
  // the ones the mage cannot learn yet greyed out and locked. The list
  // keeps its order when spells are added to the grimoire.
  const SpellListDetails.tree({
    super.key,
    required Character this.character,
    this.dimKnownSpells = false,
    this.expandKnownSpells = false,
    required this.viewedSpellId,
    required this.onViewSpell,
    required this.actionBuilder,
  }) : spells = const [];

  @override
  State<SpellListDetails> createState() => _SpellListDetailsState();
}

class _SpellListDetailsState extends State<SpellListDetails> {
  // Spells whose branch of the tree is unfolded. In the spell tree of a
  // mage every branch starts folded. Kept here, so a switch between the narrow and the wide layout
  // keeps it.
  final Set<String> _expandedSpellIds = {};

  final _search = TextEditingController();

  final _detailsKey = GlobalKey();

  // Shows the details of the spell from their top. In a narrow window they are
  // under the list, where the player would not see them change.
  void _viewSpell(String spellId) {
    widget.onViewSpell(spellId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final details = _detailsKey.currentContext;
      if (details == null) return;

      Scrollable.ensureVisible(
        details,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // Lower case, with one kind of apostrophe and with "_" of an id as a space.
  static String _searchable(String text) => text
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[ʼ’`]'), "'")
      .replaceAll('_', ' ');

  // The spells with the search text in the name or the id. All of them, as the
  // tree they are in, without one.
  List<SpellTreeEntry> _found(
    List<SpellTreeEntry> entries,
    String Function(Spell spell) spellName,
  ) {
    final query = _searchable(_search.text);
    if (query.isEmpty) return entries;

    return [
      for (final SpellTreeEntry(:spell, :missingPrerequisites) in entries)
        if (_searchable(spellName(spell)).contains(query) ||
            _searchable(spell.id).contains(query))
          SpellTreeEntry(
            spell: spell,
            depth: 0,
            missingPrerequisites: missingPrerequisites,
          ),
    ]..sort((a, b) => spellName(a.spell).compareTo(spellName(b.spell)));
  }

  Widget _buildSearch(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        key: const ValueKey('spell-search'),
        controller: _search,
        style: const TextStyle(color: AppColors.foreground, fontSize: 14),
        decoration: InputDecoration(
          hintText: l10n.searchCatalog,
          hintStyle: const TextStyle(color: AppColors.faint),
          prefixIcon: const Icon(Icons.search, color: AppColors.muted),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  key: const ValueKey('clear-spell-search'),
                  tooltip: l10n.clearSearch,
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () => setState(_search.clear),
                ),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  void _toggle(String spellId) {
    setState(() {
      if (!_expandedSpellIds.remove(spellId)) _expandedSpellIds.add(spellId);
    });
  }

  @override
  void initState() {
    super.initState();

    final character = widget.character;

    if (character == null) {
      _expandedSpellIds.addAll(widget.spells.map((spell) => spell.id));
    } else if (widget.expandKnownSpells) {
      _unfoldUnlockedBranches(character, character.spellIds.toSet());
    }
  }

  // A spell just added to the grimoire unfolds its branch.
  @override
  void didUpdateWidget(SpellListDetails oldWidget) {
    super.didUpdateWidget(oldWidget);

    final character = widget.character;
    if (character == null) return;

    final oldSpellIds = oldWidget.character?.spellIds ?? const <String>[];
    final addedSpellIds = character.spellIds
        .where((spellId) => !oldSpellIds.contains(spellId))
        .toSet();

    if (addedSpellIds.isNotEmpty) {
      _unfoldUnlockedBranches(character, addedSpellIds);
    }
  }

  // Unfolds the branches of the given spells that have an available spell
  // right under them. Only that one level unfolds: deeper branches stay as
  // they were.
  void _unfoldUnlockedBranches(Character character, Set<String> spellIds) {
    // The order does not matter here, only who sits under whom.
    final tree = CharacterSpellService.spellTree(
      character,
      compare: (a, b) => 0,
    );

    for (var i = 0; i < tree.length; i++) {
      final parent = tree[i];
      if (!spellIds.contains(parent.spell.id)) continue;

      final hasAvailableChild = tree
          .skip(i + 1)
          .takeWhile((entry) => entry.depth > parent.depth)
          .any((entry) => entry.depth == parent.depth + 1 && entry.isAvailable);

      if (hasAvailableChild) _expandedSpellIds.add(parent.spell.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;

    String spellName(Spell spell) => getSpellName(spell, languageCode);
    int compare(Spell a, Spell b) => spellName(a).compareTo(spellName(b));

    final character = widget.character;
    final entries = character == null
        ? CharacterSpellService.treeOf(widget.spells, compare: compare)
        : CharacterSpellService.spellTree(character, compare: compare);

    final viewedEntry = entries.firstWhereOrNull(
      (entry) => entry.spell.id == widget.viewedSpellId,
    );

    final found = _found(entries, spellName);

    return CreationListDetailsLayout(
      listHeader: character == null ? _buildSearch(l10n) : null,
      list: _SpellList(
        entries: found,
        emptyText: entries.isEmpty ? l10n.noSpellsAvailable : l10n.nothingFound,
        spellName: spellName,
        languageCode: languageCode,
        knownSpellIds: character?.spellIds.toSet() ?? const {},
        dimKnownSpells: widget.dimKnownSpells,
        viewedSpellId: viewedEntry?.spell.id,
        // Other screens may scroll around the spell tree, so only the grimoire
        // moves to the details.
        onViewSpell: character == null ? _viewSpell : widget.onViewSpell,
        expandedSpellIds: _expandedSpellIds,
        onToggle: _toggle,
      ),
      details: viewedEntry == null
          ? CreationSelectionPlaceholder(
              icon: Icons.auto_stories_outlined,
              title: l10n.chooseSpell,
              message: l10n.chooseSpellMessage,
            )
          : _SpellDetails(
              key: _detailsKey,
              spell: viewedEntry.spell,
              languageCode: languageCode,
              action: viewedEntry.isAvailable
                  ? widget.actionBuilder(viewedEntry.spell)
                  : _LockedSpellHint(
                      missingPrerequisites: viewedEntry.missingPrerequisites,
                      languageCode: languageCode,
                    ),
            ),
    );
  }
}

// "Heal" or "Primal Magic (Novice)": the name of a spell prerequisite.
String _prerequisiteLabel(SpellPrerequisite prerequisite, String languageCode) {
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

// "Requires: Heal": what a spell the character cannot learn yet needs.
String _requiresLabel(
  BuildContext context,
  List<SpellPrerequisite> missingPrerequisites,
  String languageCode,
) {
  final names = missingPrerequisites
      .map((prerequisite) => _prerequisiteLabel(prerequisite, languageCode))
      .join(', ');

  return context.l10n.spellRequires(names);
}

// "Primal (Attack)": the school with the spell type in brackets.
String spellSchoolAndType(Spell spell, String languageCode) {
  final school = getSpellText(spell.school.nameId, languageCode);
  final type = getSpellText(spell.type.nameId, languageCode);

  return '$school ($type)';
}

// The spell list. In the spell tree a spell with spells under it has an
// arrow that folds and unfolds them.
class _SpellList extends StatelessWidget {
  // Indent of a spell for each spell above it in the tree.
  static const double _depthIndent = 24;

  // Width of the fold arrow, kept empty on spells with nothing under them
  // so the names of one level line up.
  static const double _arrowWidth = 32;

  final List<SpellTreeEntry> entries;
  final String emptyText;
  final String Function(Spell spell) spellName;
  final String languageCode;
  final Set<String> knownSpellIds;
  final bool dimKnownSpells;
  final String? viewedSpellId;
  final ValueChanged<String> onViewSpell;

  // Spells whose branch is unfolded.
  final Set<String> expandedSpellIds;
  final ValueChanged<String> onToggle;

  const _SpellList({
    required this.entries,
    required this.emptyText,
    required this.spellName,
    required this.languageCode,
    required this.knownSpellIds,
    required this.dimKnownSpells,
    required this.viewedSpellId,
    required this.onViewSpell,
    required this.expandedSpellIds,
    required this.onToggle,
  });

  // The entries to show: the ones under a folded spell are left out.
  // Each comes with whether it has spells under it.
  List<(SpellTreeEntry, bool)> _visibleEntries() {
    final visible = <(SpellTreeEntry, bool)>[];

    // Depth below which the entries sit in a folded branch, or null.
    int? foldedDepth;

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];

      if (foldedDepth != null) {
        if (entry.depth > foldedDepth) continue;
        foldedDepth = null;
      }

      final hasChildren =
          i + 1 < entries.length && entries[i + 1].depth > entry.depth;

      visible.add((entry, hasChildren));

      if (hasChildren && !expandedSpellIds.contains(entry.spell.id)) {
        foldedDepth = entry.depth;
      }
    }

    return visible;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(emptyText),
        ),
      );
    }

    final isTree = entries.any((entry) => entry.depth > 0);

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: _visibleEntries().map((visibleEntry) {
        final (entry, hasChildren) = visibleEntry;
        final spell = entry.spell;
        final isKnown = knownSpellIds.contains(spell.id);
        final isLocked = !entry.isAvailable;
        final isDimmed = isLocked || (isKnown && dimKnownSpells);

        final String subtitle;
        if (isLocked) {
          subtitle = _requiresLabel(
            context,
            entry.missingPrerequisites,
            languageCode,
          );
        } else if (isKnown && dimKnownSpells) {
          subtitle = l10n.spellInGrimoire;
        } else {
          subtitle = spellSchoolAndType(spell, languageCode);
        }

        return ListTile(
          key: ValueKey('spell_option_${spell.id}'),
          contentPadding: EdgeInsetsDirectional.only(
            start: (isTree ? 4 : 16) + _depthIndent * entry.depth,
            end: 16,
          ),
          minLeadingWidth: 0,
          horizontalTitleGap: 4,
          leading: isTree ? _buildArrow(context, spell, hasChildren) : null,
          title: Text(spellName(spell)),
          subtitle: Text(subtitle),
          textColor: isDimmed ? AppColors.secondary : null,
          iconColor: isDimmed ? AppColors.secondary : null,
          selected: spell.id == viewedSpellId,
          trailing: isLocked
              ? const Icon(Icons.lock_outline)
              : isKnown
              ? const Icon(Icons.check)
              : null,
          onTap: () => onViewSpell(spell.id),
        );
      }).toList(),
    );
  }

  Widget _buildArrow(BuildContext context, Spell spell, bool hasChildren) {
    if (!hasChildren) return const SizedBox(width: _arrowWidth);

    final l10n = context.l10n;
    final isExpanded = expandedSpellIds.contains(spell.id);

    return IconButton(
      key: ValueKey('spell_expand_${spell.id}'),
      onPressed: () => onToggle(spell.id),
      tooltip: isExpanded ? l10n.collapse : l10n.expand,
      icon: Icon(isExpanded ? Icons.expand_more : Icons.chevron_right),
      iconSize: 20,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(
        width: _arrowWidth,
        height: _arrowWidth,
      ),
    );
  }
}

// Shown in place of the action of a spell the character cannot learn yet.
class _LockedSpellHint extends StatelessWidget {
  final List<SpellPrerequisite> missingPrerequisites;
  final String languageCode;

  const _LockedSpellHint({
    required this.missingPrerequisites,
    required this.languageCode,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.lock_outline, size: 18, color: AppColors.secondary),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            _requiresLabel(context, missingPrerequisites, languageCode),
            style: const TextStyle(color: AppColors.secondary),
          ),
        ),
      ],
    );
  }
}

class _SpellDetails extends StatelessWidget {
  final Spell spell;
  final String languageCode;
  final Widget action;

  const _SpellDetails({
    super.key,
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CreationDetailsTitle(getSpellName(spell, languageCode)),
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
            value: spell.prerequisites
                .map(
                  (prerequisite) =>
                      _prerequisiteLabel(prerequisite, languageCode),
                )
                .join(', '),
          ),
        const SizedBox(height: 16),
        CreationSectionTitle(l10n.sectionDescription),
        const SizedBox(height: 8),
        Text(getSpellDescription(spell, languageCode)),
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
