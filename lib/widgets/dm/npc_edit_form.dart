//lib/widgets/dm/npc_edit_form.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/stunts/spell_stunts.dart';
import 'package:da_roller/data/talents/talents.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/npc_json_codec.dart';

// The form an NPC is created and edited in, laid out like the stat blocks
// of the rule books. Save shows the NPC on the hero sheet, where its
// weapons, armour and items are added. Give it a key of the NPC id so its
// fields start over for another NPC.
class NpcEditForm extends StatelessWidget {
  final Npc npc;
  final ValueChanged<Npc> onChanged;
  final VoidCallback onSave;

  const NpcEditForm({
    super.key,
    required this.npc,
    required this.onChanged,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _TextField(
                        key: const ValueKey('npc-name'),
                        label: l10n.name,
                        value: npc.name,
                        onChanged: (v) => onChanged(npc.withName(v)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      key: const ValueKey('npc-save'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.action,
                        foregroundColor: AppColors.onAction,
                      ),
                      onPressed: onSave,
                      icon: const Icon(Icons.check),
                      label: Text(l10n.npcSave),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _TextField(
                  key: const ValueKey('npc-description'),
                  label: l10n.npcDescription,
                  value: npc.description,
                  multiline: true,
                  onChanged: (v) => onChanged(npc.copyWith(description: v)),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const ValueKey('npc-class'),
                  initialValue: npc.character.info.characterClassId,
                  decoration: _decoration(label: l10n.characterClass),
                  dropdownColor: AppColors.surfaceRaised,
                  items: [
                    DropdownMenuItem(value: '', child: Text(l10n.npcClassNone)),
                    for (final classId in characterClasses)
                      DropdownMenuItem(
                        value: classId,
                        child: Text(
                          getCharacterClassName(classId, languageCode),
                        ),
                      ),
                  ],
                  onChanged: (v) => onChanged(npc.withClass(v ?? '')),
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  key: const ValueKey('npc-form-shares-rolls'),
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.action,
                  title: Text(l10n.npcSharesRolls),
                  value: npc.sharesRolls,
                  onChanged: (v) => onChanged(npc.copyWith(sharesRolls: v)),
                ),
                _Section(
                  title: l10n.npcAbilities,
                  child: Column(
                    children: [
                      for (final attributeId in Npc.attributeIds)
                        _AbilityRow(
                          npc: npc,
                          attributeId: attributeId,
                          languageCode: languageCode,
                          onChanged: onChanged,
                        ),
                    ],
                  ),
                ),
                _Section(
                  title: l10n.npcCombatRatings,
                  child: _CombatRatings(npc: npc, onChanged: onChanged),
                ),
                _Section(
                  title: l10n.stunts,
                  child: _Stunts(npc: npc, onChanged: onChanged),
                ),
                _Section(
                  title: l10n.npcPowers,
                  child: _Powers(npc: npc, onChanged: onChanged),
                ),
                _Section(
                  title: l10n.npcTalents,
                  child: _Talents(npc: npc, onChanged: onChanged),
                ),
                _Section(
                  title: l10n.weaponGroups,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final group in WeaponGroup.values)
                        FilterChip(
                          label: Text(
                            weaponGroupNameTranslations[languageCode]?[group] ??
                                weaponGroupNameTranslations['en']![group]!,
                          ),
                          selected: npc.weaponGroups.contains(group),
                          selectedColor: AppColors.surfaceRaised,
                          checkmarkColor: AppColors.selected,
                          onSelected: (selected) => onChanged(
                            npc.withWeaponGroup(group, selected: selected),
                          ),
                        ),
                    ],
                  ),
                ),
                _Section(
                  title: l10n.spells,
                  child: _Spells(npc: npc, onChanged: onChanged),
                ),
                _Section(
                  title: l10n.equipment,
                  child: Text(
                    l10n.npcEquipmentHint,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// A block of the form under a dark heading bar.
class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          // Its own Material, or the color of the section hides the ink of the
          // tiles in it.
          Material(
            type: MaterialType.transparency,
            child: Padding(padding: const EdgeInsets.all(12), child: child),
          ),
        ],
      ),
    );
  }
}

// An attribute value with the NPC's focuses in it and a menu to add more.
class _AbilityRow extends StatelessWidget {
  final Npc npc;
  final String attributeId;
  final String languageCode;
  final ValueChanged<Npc> onChanged;

  const _AbilityRow({
    required this.npc,
    required this.attributeId,
    required this.languageCode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chosen = npc.focusesOf(attributeId);
    final available = [
      for (final focus in focuses)
        if (focus.attribute.toLowerCase() == attributeId &&
            !chosen.contains(focus.id))
          focus.id,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: _NumberField(
              key: ValueKey('npc-attribute-$attributeId'),
              value: npc.attribute(attributeId),
              signed: true,
              onChanged: (v) =>
                  onChanged(npc.withAttribute(attributeId, v ?? 0)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    getAttributeName(attributeId, languageCode),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                for (final focusId in chosen)
                  InputChip(
                    key: ValueKey('npc-focus-$focusId'),
                    label: Text(getCharacterFocusName(focusId, languageCode)),
                    visualDensity: VisualDensity.compact,
                    deleteButtonTooltipMessage: l10n.npcRemoveFocus,
                    onDeleted: () => onChanged(npc.withoutFocus(focusId)),
                  ),
                if (available.isNotEmpty)
                  PopupMenuButton<String>(
                    tooltip: l10n.npcAddFocus,
                    color: AppColors.surfaceRaised,
                    icon: const Icon(
                      Icons.add_circle_outline,
                      size: 20,
                      color: AppColors.action,
                    ),
                    onSelected: (focusId) => onChanged(npc.withFocus(focusId)),
                    itemBuilder: (_) => [
                      for (final focusId in available)
                        PopupMenuItem(
                          value: focusId,
                          child: Text(
                            getCharacterFocusName(focusId, languageCode),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Health and Mana, and the ratings that can be set by hand. An empty
// Defense, Speed or Armor rating is worked out as for a hero.
class _CombatRatings extends StatelessWidget {
  final Npc npc;
  final ValueChanged<Npc> onChanged;

  const _CombatRatings({required this.npc, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final combat = npc.character.combat;

    Widget field(Widget child) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: child,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            field(
              _NumberField(
                key: const ValueKey('npc-health'),
                label: l10n.health,
                value: combat.maxHealth,
                onChanged: (v) => onChanged(
                  npc.withHealthAndMana(
                    maxHealth: v ?? 0,
                    maxMana: combat.maxMana,
                  ),
                ),
              ),
            ),
            field(
              _NumberField(
                key: const ValueKey('npc-mana'),
                label: l10n.mana,
                value: combat.maxMana,
                onChanged: (v) => onChanged(
                  npc.withHealthAndMana(
                    maxHealth: combat.maxHealth,
                    maxMana: v == null || v == 0 ? null : v,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            field(
              _NumberField(
                key: const ValueKey('npc-defense'),
                label: l10n.defense,
                value: npc.defenseOverride,
                hint: l10n.npcAuto,
                onChanged: (v) =>
                    onChanged(npc.copyWith(defenseOverride: () => v)),
              ),
            ),
            field(
              _NumberField(
                key: const ValueKey('npc-speed'),
                label: l10n.speed,
                value: npc.speedOverride,
                hint: l10n.npcAuto,
                onChanged: (v) =>
                    onChanged(npc.copyWith(speedOverride: () => v)),
              ),
            ),
            field(
              _NumberField(
                key: const ValueKey('npc-armor-rating'),
                label: l10n.armorRating,
                value: npc.armorRatingOverride,
                hint: l10n.npcAuto,
                onChanged: (v) =>
                    onChanged(npc.copyWith(armorRatingOverride: () => v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n.npcOverrideHint,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

// The favourite stunts of the stat block, which get a star in the stunts
// table, and the stunts only this NPC has.
class _Stunts extends StatefulWidget {
  final Npc npc;
  final ValueChanged<Npc> onChanged;

  const _Stunts({required this.npc, required this.onChanged});

  @override
  State<_Stunts> createState() => _StuntsState();
}

class _StuntsState extends State<_Stunts> {
  // The note comes only from older files. It stays while the form is open,
  // so the field does not go away once it is cleared.
  late final bool _hasNote = widget.npc.favoredStunts.trim().isNotEmpty;

  void _replace(NpcStunt stunt) => widget.onChanged(
    widget.npc.copyWith(
      customStunts: [
        for (final s in widget.npc.customStunts) s.id == stunt.id ? stunt : s,
      ],
    ),
  );

  // Most often a stunt of its own is one the NPC favours.
  void _add() {
    final npc = widget.npc;
    final stunt = NpcStunt();

    widget.onChanged(
      npc
          .copyWith(customStunts: [...npc.customStunts, stunt])
          .withFavoriteStunt(stunt.id, isFavorite: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final npc = widget.npc;
    final onChanged = widget.onChanged;
    final favorites = npc.favoriteStuntIds;
    const catalog = [...combatStunts, ...spellStunts];
    final chosen = catalog.where((s) => favorites.contains(s.id)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chosen.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final stunt in chosen)
                InputChip(
                  key: ValueKey('npc-favored-${stunt.id}'),
                  avatar: const Icon(Icons.star, color: AppColors.stunt),
                  label: Text(getStuntName(stunt, languageCode)),
                  visualDensity: VisualDensity.compact,
                  deleteButtonTooltipMessage: l10n.npcRemoveFavoredStunt,
                  onDeleted: () => onChanged(
                    npc.withFavoriteStunt(stunt.id, isFavorite: false),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (chosen.length < catalog.length)
          DropdownMenu<String>(
            key: ValueKey('npc-favored-stunt-${chosen.length}'),
            expandedInsets: EdgeInsets.zero,
            enableFilter: true,
            requestFocusOnTap: true,
            label: Text(l10n.npcAddFavoredStunt),
            leadingIcon: const Icon(Icons.star_border, color: AppColors.stunt),
            menuHeight: 320,
            dropdownMenuEntries: [
              for (final stunt in catalog)
                if (!favorites.contains(stunt.id))
                  DropdownMenuEntry(
                    value: stunt.id,
                    label: getStuntName(stunt, languageCode),
                  ),
            ],
            onSelected: (stuntId) {
              if (stuntId != null) {
                onChanged(npc.withFavoriteStunt(stuntId, isFavorite: true));
              }
            },
          ),
        if (_hasNote) ...[
          const SizedBox(height: 12),
          _TextField(
            key: const ValueKey('npc-favored-stunts'),
            label: l10n.npcFavoredStuntsNote,
            value: npc.favoredStunts,
            onChanged: (v) => onChanged(npc.copyWith(favoredStunts: v)),
          ),
        ],
        for (final stunt in npc.customStunts)
          _CustomStuntEditor(
            key: ValueKey(stunt.id),
            stunt: stunt,
            isFavorite: favorites.contains(stunt.id),
            onChanged: _replace,
            onFavoriteChanged: (isFavorite) => onChanged(
              npc.withFavoriteStunt(stunt.id, isFavorite: isFavorite),
            ),
            onRemove: () => onChanged(npc.withoutCustomStunt(stunt.id)),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.action),
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: Text(l10n.npcAddCustomStunt),
          ),
        ),
      ],
    );
  }
}

// The fields of a custom stunt: its texts, cost and table, and whether the
// NPC favours it.
class _CustomStuntEditor extends StatelessWidget {
  final NpcStunt stunt;
  final bool isFavorite;
  final ValueChanged<NpcStunt> onChanged;
  final ValueChanged<bool> onFavoriteChanged;
  final VoidCallback onRemove;

  const _CustomStuntEditor({
    super.key,
    required this.stunt,
    required this.isFavorite,
    required this.onChanged,
    required this.onFavoriteChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _TextField(
                  label: l10n.npcStuntName,
                  value: stunt.name,
                  onChanged: (v) => onChanged(stunt.copyWith(name: v)),
                ),
              ),
              IconButton(
                tooltip: l10n.npcStuntFavored,
                isSelected: isFavorite,
                icon: const Icon(Icons.star_border, color: AppColors.muted),
                selectedIcon: const Icon(Icons.star, color: AppColors.stunt),
                onPressed: () => onFavoriteChanged(!isFavorite),
              ),
              IconButton(
                tooltip: l10n.npcRemoveStunt,
                icon: const Icon(Icons.close, color: AppColors.muted),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 96,
                child: _NumberField(
                  label: l10n.npcStuntCost,
                  value: stunt.cost,
                  hint: '1',
                  onChanged: (v) => onChanged(
                    stunt.copyWith(cost: v == null || v < 1 ? 1 : v),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<NpcStuntKind>(
                  initialValue: stunt.kind,
                  isExpanded: true,
                  decoration: _decoration(label: l10n.npcStuntTable),
                  dropdownColor: AppColors.surfaceRaised,
                  items: [
                    for (final kind in NpcStuntKind.values)
                      DropdownMenuItem(
                        value: kind,
                        child: Text(switch (kind) {
                          NpcStuntKind.combat => l10n.combatStunts,
                          NpcStuntKind.spell => l10n.spellStunts,
                        }),
                      ),
                  ],
                  onChanged: (v) => onChanged(stunt.copyWith(kind: v)),
                ),
              ),
            ],
          ),
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.npcStuntScalable),
            value: stunt.isScalable,
            onChanged: (v) => onChanged(stunt.copyWith(isScalable: v)),
          ),
          _TextField(
            label: l10n.npcDescription,
            value: stunt.description,
            multiline: true,
            onChanged: (v) => onChanged(stunt.copyWith(description: v)),
          ),
        ],
      ),
    );
  }
}

class _Powers extends StatelessWidget {
  final Npc npc;
  final ValueChanged<Npc> onChanged;

  const _Powers({required this.npc, required this.onChanged});

  void _replace(NpcPower power) => onChanged(
    npc.copyWith(
      powers: [for (final p in npc.powers) p.id == power.id ? power : p],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final power in npc.powers)
          Padding(
            key: ValueKey(power.id),
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TextField(
                        label: l10n.npcPowerName,
                        value: power.name,
                        onChanged: (v) => _replace(power.copyWith(name: v)),
                      ),
                      const SizedBox(height: 6),
                      _TextField(
                        label: l10n.npcPowerDescription,
                        value: power.description,
                        multiline: true,
                        onChanged: (v) =>
                            _replace(power.copyWith(description: v)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.npcRemovePower,
                  icon: const Icon(Icons.close, color: AppColors.muted),
                  onPressed: () => onChanged(
                    npc.copyWith(
                      powers: npc.powers
                          .where((p) => p.id != power.id)
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.action),
            onPressed: () =>
                onChanged(npc.copyWith(powers: [...npc.powers, NpcPower()])),
            icon: const Icon(Icons.add),
            label: Text(l10n.npcAddPower),
          ),
        ),
      ],
    );
  }
}

// Talents of the catalog at the level the stat block gives, like Single
// Weapon Style (Master).
class _Talents extends StatefulWidget {
  final Npc npc;
  final ValueChanged<Npc> onChanged;

  const _Talents({required this.npc, required this.onChanged});

  @override
  State<_Talents> createState() => _TalentsState();
}

class _TalentsState extends State<_Talents> {
  String? _talentId;
  TalentLevel _level = TalentLevel.novice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final npc = widget.npc;
    final chosen = {for (final t in npc.character.talents) t.talentId};

    String talentName(String talentId) {
      final talent = talentData.where((t) => t.id == talentId).firstOrNull;
      return talent == null
          ? talentId
          : getTalentName(talent.nameId, languageCode);
    }

    final available = talentData.where((t) => !chosen.contains(t.id)).toList()
      ..sort(
        (a, b) => getTalentName(
          a.nameId,
          languageCode,
        ).compareTo(getTalentName(b.nameId, languageCode)),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (npc.character.talents.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final talent in npc.character.talents)
                InputChip(
                  key: ValueKey('npc-talent-${talent.talentId}'),
                  label: Text(
                    '${talentName(talent.talentId)} '
                    '(${getTalentLevelName(talent.level, languageCode)})',
                  ),
                  visualDensity: VisualDensity.compact,
                  deleteButtonTooltipMessage: l10n.npcRemoveTalent,
                  onDeleted: () =>
                      widget.onChanged(npc.withoutTalent(talent.talentId)),
                ),
            ],
          ),
        if (available.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: const ValueKey('npc-talent-picker'),
                  initialValue: _talentId,
                  isExpanded: true,
                  decoration: _decoration(label: l10n.npcAddTalent),
                  dropdownColor: AppColors.surfaceRaised,
                  items: [
                    for (final talent in available)
                      DropdownMenuItem(
                        value: talent.id,
                        child: Text(getTalentName(talent.nameId, languageCode)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _talentId = v),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: DropdownButtonFormField<TalentLevel>(
                  key: const ValueKey('npc-talent-level'),
                  initialValue: _level,
                  isExpanded: true,
                  decoration: _decoration(),
                  dropdownColor: AppColors.surfaceRaised,
                  items: [
                    for (final level in TalentLevel.values)
                      DropdownMenuItem(
                        value: level,
                        child: Text(getTalentLevelName(level, languageCode)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _level = v ?? _level),
                ),
              ),
              IconButton(
                key: const ValueKey('npc-add-talent'),
                tooltip: l10n.npcAddTalent,
                icon: const Icon(Icons.add_circle, color: AppColors.action),
                onPressed: _talentId == null
                    ? null
                    : () {
                        widget.onChanged(npc.withTalent(_talentId!, _level));
                        setState(() => _talentId = null);
                      },
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// Spells of the catalog the NPC knows and spells only it has.
class _Spells extends StatelessWidget {
  final Npc npc;
  final ValueChanged<Npc> onChanged;

  const _Spells({required this.npc, required this.onChanged});

  void _replace(Spell spell) => onChanged(
    npc.copyWith(
      customSpells: [
        for (final s in npc.customSpells) s.id == spell.id ? spell : s,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final known = npc.character.spellIds.toSet();
    final catalog = spells.where((spell) => !known.contains(spell.id)).toList()
      ..sort(
        (a, b) => getSpellName(
          a,
          languageCode,
        ).compareTo(getSpellName(b, languageCode)),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (known.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final spell in spells.where((s) => known.contains(s.id)))
                InputChip(
                  key: ValueKey('npc-spell-${spell.id}'),
                  label: Text(getSpellName(spell, languageCode)),
                  visualDensity: VisualDensity.compact,
                  deleteButtonTooltipMessage: l10n.npcRemoveSpell,
                  onDeleted: () =>
                      onChanged(npc.withCatalogSpell(spell.id, known: false)),
                ),
            ],
          ),
        const SizedBox(height: 8),
        DropdownMenu<String>(
          key: ValueKey('npc-catalog-spell-${known.length}'),
          expandedInsets: EdgeInsets.zero,
          enableFilter: true,
          requestFocusOnTap: true,
          label: Text(l10n.npcAddCatalogSpell),
          leadingIcon: const Icon(Icons.auto_stories, color: AppColors.mana),
          menuHeight: 320,
          dropdownMenuEntries: [
            for (final spell in catalog)
              DropdownMenuEntry(
                value: spell.id,
                label: getSpellName(spell, languageCode),
              ),
          ],
          onSelected: (spellId) {
            if (spellId != null) {
              onChanged(npc.withCatalogSpell(spellId, known: true));
            }
          },
        ),
        for (final spell in npc.customSpells)
          _CustomSpellEditor(
            key: ValueKey(spell.id),
            spell: spell,
            onChanged: _replace,
            onRemove: () => onChanged(
              npc.copyWith(
                customSpells: npc.customSpells
                    .where((s) => s.id != spell.id)
                    .toList(),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.action),
            onPressed: () => onChanged(
              npc.copyWith(
                customSpells: [
                  ...npc.customSpells,
                  Spell(
                    id: NpcJsonCodec.newCustomSpellId(),
                    customName: '',
                    customDescription: '',
                    school: SpellSchool.spirit,
                    type: SpellType.attack,
                    manaCost: 0,
                    castingTime: SpellCastingTime.majorAction,
                    targetNumber: 10,
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.add),
            label: Text(l10n.npcAddCustomSpell),
          ),
        ),
      ],
    );
  }
}

// What the form keeps of a spell's roll: none, damage or healing.
enum _Effect { none, damage, healing }

// The fields of a custom spell: its texts, school and type, cost, casting
// time, target number and the damage or healing it rolls.
class _CustomSpellEditor extends StatelessWidget {
  final Spell spell;
  final ValueChanged<Spell> onChanged;
  final VoidCallback onRemove;

  const _CustomSpellEditor({
    super.key,
    required this.spell,
    required this.onChanged,
    required this.onRemove,
  });

  // A copy of the spell with the given parts changed.
  Spell _copy({
    String? name,
    String? description,
    SpellSchool? school,
    SpellType? type,
    int? manaCost,
    SpellCastingTime? castingTime,
    int? targetNumber,
    _Effect? effect,
    int? dice,
    int? bonus,
    bool? addsMagic,
    bool? isPenetrating,
  }) {
    final roll = spell.roll;
    final newEffect = effect ?? _effectOf(spell);
    final newDice = dice ?? roll?.diceCount ?? 1;
    final newBonus = bonus ?? roll?.bonus ?? 0;
    final attribute = (addsMagic ?? roll?.attribute != null) ? 'MAGIC' : null;

    return Spell(
      id: spell.id,
      customName: name ?? spell.customName,
      customDescription: description ?? spell.customDescription,
      school: school ?? spell.school,
      type: type ?? spell.type,
      manaCost: manaCost ?? spell.manaCost,
      castingTime: castingTime ?? spell.castingTime,
      targetNumber: targetNumber ?? spell.targetNumber,
      roll: switch (newEffect) {
        _Effect.none => null,
        _Effect.healing => SpellRoll.healing(
          newDice,
          bonus: newBonus,
          attribute: attribute,
        ),
        _Effect.damage => SpellRoll.damage(
          newDice,
          bonus: newBonus,
          attribute: attribute,
          isPenetrating: isPenetrating ?? roll?.isPenetrating ?? false,
        ),
      },
    );
  }

  static _Effect _effectOf(Spell spell) => switch (spell.roll?.kind) {
    null => _Effect.none,
    SpellRollKind.damage => _Effect.damage,
    SpellRollKind.healing => _Effect.healing,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final roll = spell.roll;
    final effect = _effectOf(spell);

    Widget field(Widget child, {int flex = 1}) => Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: child,
      ),
    );

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              field(
                _TextField(
                  label: l10n.npcSpellName,
                  value: spell.customName ?? '',
                  onChanged: (v) => onChanged(_copy(name: v)),
                ),
                flex: 3,
              ),
              IconButton(
                tooltip: l10n.npcRemoveSpell,
                icon: const Icon(Icons.close, color: AppColors.muted),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              field(
                DropdownButtonFormField<SpellSchool>(
                  initialValue: spell.school,
                  isExpanded: true,
                  decoration: _decoration(label: l10n.npcSpellSchool),
                  dropdownColor: AppColors.surfaceRaised,
                  items: [
                    for (final school in SpellSchool.values)
                      DropdownMenuItem(
                        value: school,
                        child: Text(getSpellText(school.nameId, languageCode)),
                      ),
                  ],
                  onChanged: (v) => onChanged(_copy(school: v)),
                ),
              ),
              field(
                DropdownButtonFormField<SpellType>(
                  initialValue: spell.type,
                  isExpanded: true,
                  decoration: _decoration(label: l10n.npcSpellType),
                  dropdownColor: AppColors.surfaceRaised,
                  items: [
                    for (final type in SpellType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(getSpellText(type.nameId, languageCode)),
                      ),
                  ],
                  onChanged: (v) => onChanged(_copy(type: v)),
                ),
              ),
              field(
                DropdownButtonFormField<SpellCastingTime>(
                  initialValue: spell.castingTime,
                  isExpanded: true,
                  decoration: _decoration(label: l10n.spellCastingTime),
                  dropdownColor: AppColors.surfaceRaised,
                  items: [
                    for (final time in SpellCastingTime.values)
                      DropdownMenuItem(
                        value: time,
                        child: Text(getSpellText(time.nameId, languageCode)),
                      ),
                  ],
                  onChanged: (v) => onChanged(_copy(castingTime: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              field(
                _NumberField(
                  label: l10n.spellManaCost,
                  value: spell.manaCost,
                  onChanged: (v) => onChanged(_copy(manaCost: v ?? 0)),
                ),
              ),
              field(
                _NumberField(
                  label: l10n.spellTargetNumber,
                  value: spell.targetNumber,
                  onChanged: (v) => onChanged(_copy(targetNumber: v ?? 0)),
                ),
              ),
              field(
                DropdownButtonFormField<_Effect>(
                  initialValue: effect,
                  isExpanded: true,
                  decoration: _decoration(label: l10n.npcSpellEffect),
                  dropdownColor: AppColors.surfaceRaised,
                  items: [
                    DropdownMenuItem(
                      value: _Effect.none,
                      child: Text(l10n.npcSpellEffectNone),
                    ),
                    DropdownMenuItem(
                      value: _Effect.damage,
                      child: Text(l10n.npcSpellEffectDamage),
                    ),
                    DropdownMenuItem(
                      value: _Effect.healing,
                      child: Text(l10n.npcSpellEffectHealing),
                    ),
                  ],
                  onChanged: (v) => onChanged(_copy(effect: v)),
                ),
              ),
            ],
          ),
          if (roll != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                field(
                  _NumberField(
                    label: l10n.npcSpellDice,
                    value: roll.diceCount,
                    onChanged: (v) =>
                        onChanged(_copy(dice: (v ?? 1).clamp(1, 10))),
                  ),
                ),
                field(
                  _NumberField(
                    label: l10n.npcSpellBonus,
                    value: roll.bonus,
                    signed: true,
                    onChanged: (v) => onChanged(_copy(bonus: v ?? 0)),
                  ),
                ),
                field(
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.npcSpellAddsMagic),
                    value: roll.attribute != null,
                    onChanged: (v) => onChanged(_copy(addsMagic: v ?? false)),
                  ),
                ),
                if (effect == _Effect.damage)
                  field(
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.npcSpellPenetrating),
                      value: roll.isPenetrating,
                      onChanged: (v) =>
                          onChanged(_copy(isPenetrating: v ?? false)),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _TextField(
              label: l10n.npcPowerDescription,
              value: spell.customDescription ?? '',
              multiline: true,
              onChanged: (v) => onChanged(_copy(description: v)),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _decoration({String? label, String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    isDense: true,
    filled: true,
    fillColor: AppColors.surfaceRaised,
    labelStyle: const TextStyle(color: AppColors.muted),
    hintStyle: const TextStyle(color: AppColors.faint),
    enabledBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.disabled),
    ),
    focusedBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.muted),
    ),
  );
}

// A text field that reports every change. It takes [value] only when it is
// first built, so typing is never undone by a rebuild.
class _TextField extends StatelessWidget {
  final String label;
  final String value;
  final bool multiline;
  final ValueChanged<String> onChanged;

  const _TextField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.multiline = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value,
      minLines: 1,
      maxLines: multiline ? null : 1,
      keyboardType: multiline ? TextInputType.multiline : TextInputType.text,
      decoration: _decoration(label: label),
      onChanged: onChanged,
    );
  }
}

// A whole number field. An empty field reports null: 0 for most values,
// "worked out" for the ratings that can be set by hand.
class _NumberField extends StatelessWidget {
  final String? label;
  final int? value;
  final String hint;
  final bool signed;
  final ValueChanged<int?> onChanged;

  const _NumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint = '0',
    this.signed = false,
  });

  @override
  Widget build(BuildContext context) {
    final value = this.value;

    return TextFormField(
      initialValue: value == null || value == 0 && hint == '0' ? '' : '$value',
      textAlign: TextAlign.center,
      keyboardType: TextInputType.numberWithOptions(signed: signed),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(signed ? r'^-?\d*' : r'^\d*')),
        LengthLimitingTextInputFormatter(4),
      ],
      decoration: _decoration(label: label, hint: hint),
      onChanged: (text) => onChanged(int.tryParse(text)),
    );
  }
}
