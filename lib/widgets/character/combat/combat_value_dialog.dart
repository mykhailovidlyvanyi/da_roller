//lib/widgets/character/combat/combat_value_dialog.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

// One part of a combat number, such as the Dexterity in Defence.
typedef CombatValueSource = ({String label, int value});

// What the player saved: the new number, null when it was cleared, and the
// part of it that does not come from the sources.
typedef CombatValueChange = ({int? total, int custom});

// Where a number of the combat block comes from.
class CombatValueBreakdown {
  final List<CombatValueSource> sources;

  // What was added by hand on top of the sources. Null without a value.
  final int? custom;

  // Name of the [custom] row, or null for the usual one.
  final String? customLabel;

  // The smallest and the biggest number the total may be.
  final int? minimum;
  final int? maximum;

  // Whether the number may be left empty, such as the Mana of a character
  // without it.
  final bool isOptional;

  const CombatValueBreakdown({
    this.sources = const [],
    this.custom = 0,
    this.customLabel,
    this.minimum,
    this.maximum,
    this.isOptional = false,
  });

  int get sourcesSum =>
      sources.fold<int>(0, (sum, source) => sum + source.value);

  int? get value {
    final custom = this.custom;
    if (custom == null) return null;

    final total = sourcesSum + custom;
    final minimum = this.minimum;
    return minimum != null && total < minimum ? minimum : total;
  }
}

// Shows where a combat number comes from and lets the player change it. The
// sources follow the sheet, so only the custom value and the total are
// edited, and each follows the other.
class CombatValueDialog extends StatefulWidget {
  final String title;
  final CombatValueBreakdown breakdown;

  // Explains the number above its sources.
  final String? note;

  const CombatValueDialog({
    super.key,
    required this.title,
    required this.breakdown,
    this.note,
  });

  @override
  State<CombatValueDialog> createState() => _CombatValueDialogState();
}

class _CombatValueDialogState extends State<CombatValueDialog> {
  late final TextEditingController _customController;
  late final TextEditingController _totalController;

  CombatValueBreakdown get _breakdown => widget.breakdown;

  @override
  void initState() {
    super.initState();

    _customController = TextEditingController(
      text: _customText(_breakdown.custom),
    );
    _totalController = TextEditingController(
      text: _breakdown.value?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _customController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  static String _customText(int? custom) =>
      custom == null || custom == 0 ? '' : custom.toString();

  int? get _total => int.tryParse(_totalController.text.trim());

  bool get _isValid {
    final total = _total;
    if (total == null) {
      return _breakdown.isOptional && _totalController.text.trim().isEmpty;
    }

    final minimum = _breakdown.minimum;
    final maximum = _breakdown.maximum;
    return (minimum == null || total >= minimum) &&
        (maximum == null || total <= maximum);
  }

  void _handleCustomChanged(String text) {
    final custom = text.trim().isEmpty ? 0 : int.tryParse(text.trim());

    setState(() {
      _totalController.text = custom == null
          ? ''
          : (_breakdown.sourcesSum + custom).toString();
    });
  }

  void _handleTotalChanged(String _) {
    final total = _total;

    setState(() {
      _customController.text = _customText(
        total == null ? null : total - _breakdown.sourcesSum,
      );
    });
  }

  String get _customLabel =>
      _breakdown.customLabel ?? context.l10n.attributeSourceCustom;

  Future<void> _save() async {
    if (!_isValid) return;

    final total = _total;
    if (total == _breakdown.value) {
      Navigator.pop(context);
      return;
    }

    final custom = total == null ? 0 : total - _breakdown.sourcesSum;

    // Going back to what the sources give needs no warning.
    final isBackToSources = _breakdown.sources.isNotEmpty && custom == 0;

    if (!isBackToSources) {
      final confirmed = await _confirm(total);
      if (!mounted || confirmed != true) return;
    }

    Navigator.pop<CombatValueChange>(context, (total: total, custom: custom));
  }

  Future<bool?> _confirm(int? total) {
    final l10n = context.l10n;
    final none = l10n.attributeSourceNone;
    final customLabel = _customLabel;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        title: Text(
          l10n.changeCombatValueTitle,
          style: const TextStyle(color: AppColors.foreground, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.changedGainedValue(
                widget.title,
                _breakdown.value?.toString() ?? none,
                total?.toString() ?? none,
              ),
              style: const TextStyle(color: AppColors.foreground, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.changeCombatValueMessage(customLabel),
              style: const TextStyle(color: AppColors.secondary, fontSize: 14),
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
            key: const ValueKey('combat-value-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.save,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow({
    required String label,
    required Widget value,
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 56, child: value),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: _textStyle(isTotal: isTotal)),
          ),
        ],
      ),
    );
  }

  static TextStyle _textStyle({bool isTotal = false}) => TextStyle(
    color: AppColors.foreground,
    fontSize: 14,
    fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
  );

  Widget _buildField({
    required Key key,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    bool isTotal = false,
  }) {
    return TextField(
      key: key,
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(signed: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d*$'))],
      textAlign: TextAlign.center,
      style: _textStyle(isTotal: isTotal),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = widget.note;

    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(
        widget.title,
        style: const TextStyle(color: AppColors.foreground, fontSize: 18),
      ),
      content: SizedBox(
        width: 320,
        child: ListView(
          shrinkWrap: true,
          children: [
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  note,
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontSize: 12,
                  ),
                ),
              ),
            for (final source in _breakdown.sources)
              _buildRow(
                label: source.label,
                value: Text(
                  source.value.toString(),
                  textAlign: TextAlign.center,
                  style: _textStyle(),
                ),
              ),
            // Without sources the total is all there is.
            if (_breakdown.sources.isNotEmpty) ...[
              _buildRow(
                label: _customLabel,
                value: _buildField(
                  key: const ValueKey('combat-value-custom'),
                  controller: _customController,
                  onChanged: _handleCustomChanged,
                ),
              ),
              const Divider(color: AppColors.disabled),
            ],
            _buildRow(
              label: l10n.total,
              value: _buildField(
                key: const ValueKey('combat-value-total'),
                controller: _totalController,
                onChanged: _handleTotalChanged,
                isTotal: true,
              ),
              isTotal: true,
            ),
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
          key: const ValueKey('combat-value-save'),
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
