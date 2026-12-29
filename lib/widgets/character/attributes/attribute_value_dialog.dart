//lib/widgets/character/attributes/attribute_value_dialog.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/services/character_background_service.dart';
import 'package:da_roller/services/character_level_service.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

import 'package:da_roller/data/attribute_advance_costs.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spells.dart';

// One editable part of the attribute value: the roll, a bonus or the
// custom value.
class _ValueSource {
  final String label;
  final int? initialValue;
  final bool isCustom;
  final TextEditingController controller;

  // Bonus key in CharacterAttribute.bonuses, null for the roll and custom.
  final String? bonusKey;

  _ValueSource({
    required this.label,
    required this.initialValue,
    this.isCustom = false,
    this.bonusKey,
  }) : controller = TextEditingController(text: initialValue?.toString());

  // Null when the field is empty, which removes the source on save.
  int? get value => int.tryParse(controller.text.trim());

  bool get isValid => controller.text.trim().isEmpty || value != null;

  bool get isChanged => value != initialValue;
}

// Lets the player edit every source of an attribute value and returns the
// updated attribute. Changing a value gained from the roll or a background
// asks the player to confirm before saving. Editing the total changes the
// custom value so the sources still add up to it. What the spells in effect add
// is in the total but cannot be edited: it goes with the spell. Nor can the
// advances spent on the attribute, which stay whatever its value is.
class AttributeValueDialog extends StatefulWidget {
  final CharacterAttribute attribute;

  const AttributeValueDialog({super.key, required this.attribute});

  @override
  State<AttributeValueDialog> createState() => _AttributeValueDialogState();
}

class _AttributeValueDialogState extends State<AttributeValueDialog> {
  _ValueSource? _roll;
  late final List<_ValueSource> _bonuses;
  late final _ValueSource _custom;

  final _totalController = TextEditingController();

  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Labels need the localizations, which are not available in initState.
    if (_isInitialized) return;
    _isInitialized = true;

    final l10n = context.l10n;
    final attribute = widget.attribute;

    if (attribute.baseValue != null) {
      _roll = _ValueSource(
        label: l10n.attributeSourceRoll,
        initialValue: attribute.baseValue,
      );
    }

    final bonusKeys = attribute.bonuses.keys.toList()..sort(_compareBonusKeys);

    _bonuses = bonusKeys
        .map(
          (key) => _ValueSource(
            label: _bonusLabel(key),
            initialValue: attribute.bonuses[key],
            bonusKey: key,
          ),
        )
        .toList();

    _custom = _ValueSource(
      label: l10n.attributeSourceCustom,
      initialValue: attribute.customValue,
      isCustom: true,
    );

    _totalController.text = attribute.value.toString();
  }

  @override
  void dispose() {
    for (final source in _sources) {
      source.controller.dispose();
    }

    _totalController.dispose();

    super.dispose();
  }

  List<_ValueSource> get _sources => [?_roll, ..._bonuses, _custom];

  List<_ValueSource> get _gainedSources => [?_roll, ..._bonuses];

  // The background bonus goes first, then background rolls in roll order,
  // then level advances in level order, then any other bonus.
  static int _compareBonusKeys(String a, String b) {
    int rank(String key) {
      if (key == CharacterBackgroundService.attributeBonusKey) return 0;
      if (key.startsWith(CharacterBackgroundService.rollBonusKeyPrefix)) {
        return 1;
      }
      if (CharacterLevelService.advanceLevel(key) != null) return 2;
      return 3;
    }

    final byRank = rank(a).compareTo(rank(b));
    if (byRank != 0) return byRank;

    final rollA = _rollIndex(a);
    final rollB = _rollIndex(b);

    if (rollA != null && rollB != null) return rollA.compareTo(rollB);

    final levelA = CharacterLevelService.advanceLevel(a);
    final levelB = CharacterLevelService.advanceLevel(b);

    if (levelA != null && levelB != null) return levelA.compareTo(levelB);

    return a.compareTo(b);
  }

  static int? _rollIndex(String key) =>
      CharacterBackgroundService.rollNumber(key);

  String _bonusLabel(String key) {
    final l10n = context.l10n;

    if (key == CharacterBackgroundService.attributeBonusKey) {
      return l10n.attributeSourceBackground;
    }

    final rollIndex = _rollIndex(key);

    if (rollIndex != null) {
      return l10n.attributeSourceBackgroundRoll(rollIndex);
    }

    final level = CharacterLevelService.advanceLevel(key);

    if (level != null) return l10n.attributeSourceLevel(level);

    return key;
  }

  int get _gainedSum =>
      _gainedSources.fold<int>(0, (sum, source) => sum + (source.value ?? 0));

  // Without what the spells add, as the fields have it now.
  int get _permanentSum => _gainedSum + (_custom.value ?? 0);

  bool get _isValid =>
      _sources.every((source) => source.isValid) &&
      int.tryParse(_totalController.text.trim()) != null;

  // A source changed: the total follows it.
  void _handleSourceChanged() {
    setState(() {
      _totalController.text = (_permanentSum + widget.attribute.effectsValue)
          .toString();
    });
  }

  // The total changed: the custom value takes up the difference.
  void _handleTotalChanged(String text) {
    final total = int.tryParse(text.trim());

    if (total != null) {
      final custom = total - _gainedSum - widget.attribute.effectsValue;

      _custom.controller.text = custom == 0 ? '' : custom.toString();
    }

    setState(() {});
  }

  CharacterAttribute _buildResult() {
    final attribute = widget.attribute;

    return CharacterAttribute(
      name: attribute.name,
      baseValue: _roll?.value,
      bonuses: {
        for (final bonus in _bonuses)
          if (bonus.value != null) bonus.bonusKey!: bonus.value!,
      },
      customValue: _custom.value,
      focuses: attribute.focuses,
      advanceProgress: attribute.advanceProgress,
      effects: attribute.effects,
    );
  }

  Future<void> _save() async {
    if (!_isValid) return;

    final changedGained = _gainedSources
        .where((source) => source.isChanged)
        .toList();

    if (changedGained.isNotEmpty) {
      final confirmed = await _confirmChanges(changedGained);

      if (!mounted || confirmed != true) return;
    }

    Navigator.pop(context, _buildResult());
  }

  Future<bool?> _confirmChanges(List<_ValueSource> changed) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    String format(int? value) => value?.toString() ?? l10n.attributeSourceNone;

    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceRaised,
          title: Text(
            l10n.changeGainedValuesTitle,
            style: const TextStyle(color: AppColors.foreground, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.changeGainedValuesMessage(
                  getAttributeName(widget.attribute.name, languageCode),
                ),
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              ...changed.map(
                (source) => Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.changedGainedValue(
                      source.label,
                      format(source.initialValue),
                      format(source.value),
                    ),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                l10n.cancel,
                style: const TextStyle(color: AppColors.muted),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                l10n.save,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRow({
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    bool isTotal = false,
  }) {
    final textStyle = TextStyle(
      color: AppColors.foreground,
      fontSize: 14,
      fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: TextField(
              key: ValueKey('attribute-value-$label'),
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^-?\d*$')),
              ],
              textAlign: TextAlign.center,
              style: textStyle,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.disabled),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.action),
                ),
              ),
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: textStyle)),
        ],
      ),
    );
  }

  Widget _buildEffectRow(AttributeEffect effect) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final spell = findSpellById(effect.spellId);
    final name = spell == null
        ? effect.spellId
        : getSpellName(spell, languageCode);

    return _buildFixedRow(
      key: 'attribute-effect-${effect.spellId}',
      icon: Icons.auto_awesome,
      color: AppColors.mana,
      text: '$name ${formatSignedModifier(effect.value)}',
    );
  }

  // The cost is that of the value in the fields, so it changes with them.
  Widget _buildProgressRow() {
    final l10n = context.l10n;
    final progress = widget.attribute.advanceProgress;
    final next = _permanentSum + 1;
    final cost = advancesToReach(next);

    return _buildFixedRow(
      key: 'attribute-advance-progress',
      icon: Icons.trending_up,
      color: AppColors.muted,
      text: cost == null
          ? l10n.attributeAdvancesSpent(progress)
          : l10n.attributeAdvanceProgress(progress, cost, next),
    );
  }

  // A row that is only read.
  Widget _buildFixedRow({
    required String key,
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Padding(
      key: ValueKey(key),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 56, child: Icon(icon, size: 16, color: color)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.foreground, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(
        l10n.manageAttributeValue,
        style: const TextStyle(color: AppColors.foreground, fontSize: 18),
      ),
      content: SizedBox(
        width: 320,
        child: ListView(
          shrinkWrap: true,
          children: [
            ..._sources.map(
              (source) => _buildRow(
                label: source.label,
                controller: source.controller,
                onChanged: (_) => _handleSourceChanged(),
              ),
            ),
            ...widget.attribute.effects.map(_buildEffectRow),
            const Divider(color: AppColors.disabled),
            _buildRow(
              label: l10n.total,
              controller: _totalController,
              onChanged: _handleTotalChanged,
              isTotal: true,
            ),
            if (widget.attribute.advanceProgress > 0) _buildProgressRow(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            l10n.cancel,
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
        TextButton(
          onPressed: _isValid ? _save : null,
          child: Text(
            l10n.save,
            style: TextStyle(
              color: _isValid ? AppColors.action : AppColors.disabled,
            ),
          ),
        ),
      ],
    );
  }
}
