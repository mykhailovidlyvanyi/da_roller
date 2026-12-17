//lib/widgets/character/combat/combat_stat_card.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/common/fitted_switch.dart';

class CombatStatCard extends StatefulWidget {
  final String title;
  final int? value;
  final ValueChanged<int?>? onValueChanged;

  // For an always editing card, false disables its field and dims it.
  final bool isEditable;
  final bool isAlwaysEditing;

  // Whether an always editing field takes the focus when it appears.
  final bool autofocus;

  // Explains the card on hover or long press, and to screen readers.
  final String? tooltip;

  final bool isToggle;
  final bool toggleValue;
  final ValueChanged<bool>? onToggleChanged;

  // Shows a clear button after the value, named by [clearTooltip]. The
  // button is off while [onClear] is null.
  final bool hasClearButton;
  final VoidCallback? onClear;
  final String? clearTooltip;

  // Color of the value. A disabled field keeps its dimmed color.
  final Color valueColor;

  const CombatStatCard({
    super.key,
    required this.title,
    this.value,
    this.onValueChanged,
    this.isEditable = true,
    this.isAlwaysEditing = false,
    this.autofocus = false,
    this.tooltip,
    this.isToggle = false,
    this.toggleValue = false,
    this.onToggleChanged,
    this.hasClearButton = false,
    this.onClear,
    this.clearTooltip,
    this.valueColor = AppColors.foreground,
  });

  // The look of the card, shared with CharacterInfoBlock.
  static const EdgeInsets padding = EdgeInsets.symmetric(
    vertical: 8,
    horizontal: 10,
  );

  static final BoxDecoration decoration = BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: AppColors.border),
  );

  static const TextStyle titleStyle = TextStyle(
    color: AppColors.faint,
    fontSize: 9,
    letterSpacing: 0.6,
  );

  static const TextStyle valueStyle = TextStyle(
    color: AppColors.foreground,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle fieldStyle = TextStyle(
    color: AppColors.foreground,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  static const double fieldHeight = 24;

  static const InputDecoration fieldDecoration = InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.zero,
    border: InputBorder.none,
  );

  @override
  State<CombatStatCard> createState() => _CombatStatCardState();
}

class _CombatStatCardState extends State<CombatStatCard> {
  final _valueController = TextEditingController();
  final _valueFocusNode = FocusNode();

  bool _isEditing = false;

  bool get _showTextField => _isEditing || widget.isAlwaysEditing;

  @override
  void initState() {
    super.initState();

    _valueController.text = widget.value?.toString() ?? '';
    _valueFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant CombatStatCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isAlwaysEditing && oldWidget.value != widget.value) {
      final newValue = widget.value?.toString() ?? '';

      if (_valueController.text != newValue) {
        _valueController.value = TextEditingValue(
          text: newValue,
          selection: TextSelection.collapsed(offset: newValue.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _valueFocusNode.removeListener(_handleFocusChange);
    _valueFocusNode.dispose();
    _valueController.dispose();
    super.dispose();
  }

  void _startEditing() {
    if (!widget.isEditable ||
        widget.isToggle ||
        widget.isAlwaysEditing ||
        _isEditing) {
      return;
    }

    _valueController.text = widget.value?.toString() ?? '';

    setState(() {
      _isEditing = true;
    });
  }

  void _saveValue() {
    final text = _valueController.text.trim();
    final int? value = text.isEmpty ? null : int.tryParse(text);

    if (text.isNotEmpty && value == null) return;

    widget.onValueChanged?.call(value);

    setState(() {
      _isEditing = false;
    });
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
    });
  }

  void _handleFocusChange() {
    if (!_valueFocusNode.hasFocus && widget.isAlwaysEditing) {
      _saveAlwaysEditingValue();
    }
  }

  void _saveAlwaysEditingValue() {
    final text = _valueController.text.trim();
    final int? value = text.isEmpty ? null : int.tryParse(text);

    if (text.isNotEmpty && value == null) {
      _valueController.text = widget.value?.toString() ?? '';
      return;
    }

    widget.onValueChanged?.call(value);
    _valueController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final isFieldEnabled = !widget.isAlwaysEditing || widget.isEditable;

    final card = Container(
      padding: CombatStatCard.padding,
      decoration: CombatStatCard.decoration,
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CombatStatCard.titleStyle.copyWith(
                color: isFieldEnabled ? null : AppColors.disabled,
              ),
            ),
          ),
          if (widget.isToggle)
            // As tall as the value of the other cards, so every card in a
            // column has the same height.
            SizedBox(
              width: 52,
              child: FittedSwitch(
                value: widget.toggleValue,
                onChanged: widget.onToggleChanged,
                heightOf: const Text('-', style: CombatStatCard.valueStyle),
              ),
            )
          else
            SizedBox(
              // The clear button takes room from the value, not the title.
              width: _showTextField && !widget.isAlwaysEditing
                  ? 100
                  : widget.hasClearButton
                  ? 36
                  : 52,
              child: _showTextField
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: CombatStatCard.fieldHeight,
                          child: TextField(
                            controller: _valueController,
                            enabled: isFieldEnabled,
                            focusNode: widget.isAlwaysEditing
                                ? _valueFocusNode
                                : null,
                            autofocus:
                                widget.isAlwaysEditing && widget.autofocus,
                            keyboardType: const TextInputType.numberWithOptions(
                              signed: true,
                            ),
                            textAlign: TextAlign.center,
                            style: CombatStatCard.fieldStyle.copyWith(
                              color: isFieldEnabled
                                  ? widget.valueColor
                                  : AppColors.faint,
                            ),
                            decoration: CombatStatCard.fieldDecoration,
                            onSubmitted: widget.isAlwaysEditing
                                ? (_) => _valueFocusNode.unfocus()
                                : (_) => _saveValue(),
                          ),
                        ),
                        if (!widget.isAlwaysEditing)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton(
                                onPressed: _saveValue,
                                icon: const Icon(
                                  Icons.check,
                                  color: AppColors.action,
                                  size: 14,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 24,
                                  height: 24,
                                ),
                              ),
                              IconButton(
                                onPressed: _cancelEditing,
                                icon: const Icon(
                                  Icons.close,
                                  color: AppColors.muted,
                                  size: 14,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 24,
                                  height: 24,
                                ),
                              ),
                            ],
                          ),
                      ],
                    )
                  : Text(
                      widget.value?.toString() ?? '-',
                      textAlign: TextAlign.center,
                      style: CombatStatCard.valueStyle.copyWith(
                        color: widget.valueColor,
                      ),
                    ),
            ),
          if (widget.hasClearButton && !_isEditing)
            IconButton(
              key: const ValueKey('combat_stat_clear'),
              onPressed: widget.onClear,
              tooltip: widget.clearTooltip,
              icon: const Icon(Icons.close, size: 14),
              color: AppColors.muted,
              disabledColor: AppColors.hairline,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 20, height: 24),
            ),
        ],
      ),
    );

    if (widget.isToggle || widget.isAlwaysEditing) {
      return _withTooltip(card, isEnabled: isFieldEnabled);
    }

    return _withTooltip(
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _startEditing,
        child: card,
      ),
      isEnabled: widget.isEditable,
    );
  }

  Widget _withTooltip(Widget card, {required bool isEnabled}) {
    final tooltip = widget.tooltip;
    if (tooltip == null) return card;

    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        enabled: isEnabled,
        label: widget.title,
        hint: tooltip,
        child: card,
      ),
    );
  }
}
