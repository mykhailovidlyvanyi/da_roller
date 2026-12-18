//lib/widgets/character/combat/combat_stat_card.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';
import 'package:da_roller/widgets/common/fitted_switch.dart';

class CombatStatCard extends StatefulWidget {
  final String title;
  final int? value;
  final ValueChanged<int?>? onValueChanged;

  // Opens the sources of the value.
  final VoidCallback? onDoubleTap;

  // For an always editing card, false disables its field and dims it.
  final bool isEditable;
  final bool isAlwaysEditing;

  // Whether an always editing field holds the value itself: it saves while the
  // player types and takes no negative numbers. Otherwise it is an input that
  // saves once it loses the focus and empties.
  final bool savesWhileTyping;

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

  // The part of the value that effects give, such as +2 of Guard Up. Shown
  // small after the value, unless it is 0.
  final int change;

  const CombatStatCard({
    super.key,
    required this.title,
    this.value,
    this.onValueChanged,
    this.onDoubleTap,
    this.isEditable = true,
    this.isAlwaysEditing = false,
    this.savesWhileTyping = false,
    this.autofocus = false,
    this.tooltip,
    this.isToggle = false,
    this.toggleValue = false,
    this.onToggleChanged,
    this.hasClearButton = false,
    this.onClear,
    this.clearTooltip,
    this.valueColor = AppColors.foreground,
    this.change = 0,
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

  @override
  void initState() {
    super.initState();

    _valueController.text = widget.value?.toString() ?? '';
    _valueFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant CombatStatCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.savesWhileTyping) {
      // What is typed stays, such as an empty field for 0.
      if (_typedValue != widget.value) _showValue();
      return;
    }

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

  int get _typedValue => int.tryParse(_valueController.text) ?? 0;

  void _showValue() {
    final text = widget.value?.toString() ?? '';

    _valueController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _handleFocusChange() {
    if (widget.savesWhileTyping) {
      // A 0 makes room for the number to type and comes back after it.
      if (!_valueFocusNode.hasFocus) {
        _showValue();
      } else if (_typedValue == 0) {
        _valueController.clear();
      }
      return;
    }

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

    final value = SizedBox(
      // The clear button takes room from the value, not the title.
      width: widget.hasClearButton ? 36 : 52,
      child: widget.isToggle
          // As tall as the value of the other cards, so every card in a
          // column has the same height.
          ? FittedSwitch(
              value: widget.toggleValue,
              onChanged: widget.onToggleChanged,
              heightOf: const Text('-', style: CombatStatCard.valueStyle),
            )
          : widget.isAlwaysEditing
          ? SizedBox(
              height: CombatStatCard.fieldHeight,
              child: TextField(
                controller: _valueController,
                enabled: isFieldEnabled,
                focusNode: _valueFocusNode,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.numberWithOptions(
                  signed: !widget.savesWhileTyping,
                ),
                inputFormatters: widget.savesWhileTyping
                    ? [FilteringTextInputFormatter.digitsOnly]
                    : null,
                onChanged: widget.savesWhileTyping
                    ? (_) => widget.onValueChanged?.call(_typedValue)
                    : null,
                textAlign: TextAlign.center,
                style: CombatStatCard.fieldStyle.copyWith(
                  color: isFieldEnabled ? widget.valueColor : AppColors.faint,
                ),
                decoration: CombatStatCard.fieldDecoration,
                onSubmitted: (_) => _valueFocusNode.unfocus(),
              ),
            )
          : _buildValue(),
    );

    final card = Container(
      decoration: CombatStatCard.decoration,
      child: Row(
        children: [
          // The clear button stays out of the double tap: it would make its
          // taps wait.
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // The whole card is easier to hit than its narrow field.
              onTap: widget.savesWhileTyping && isFieldEnabled
                  ? _valueFocusNode.requestFocus
                  : null,
              onDoubleTap: widget.onDoubleTap,
              child: Padding(
                padding: widget.hasClearButton
                    ? CombatStatCard.padding.copyWith(right: 0)
                    : CombatStatCard.padding,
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
                    value,
                  ],
                ),
              ),
            ),
          ),
          if (widget.hasClearButton)
            Padding(
              padding: EdgeInsets.only(right: CombatStatCard.padding.right),
              child: IconButton(
                key: const ValueKey('combat_stat_clear'),
                onPressed: widget.onClear,
                tooltip: widget.clearTooltip,
                icon: const Icon(Icons.close, size: 14),
                color: AppColors.muted,
                disabledColor: AppColors.hairline,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 20,
                  height: 24,
                ),
              ),
            ),
        ],
      ),
    );

    return _withTooltip(
      card,
      isEnabled: widget.isAlwaysEditing || widget.isToggle
          ? isFieldEnabled
          : widget.onDoubleTap != null,
    );
  }

  Widget _buildValue() {
    final value = Text(
      widget.value?.toString() ?? '-',
      textAlign: TextAlign.center,
      style: CombatStatCard.valueStyle.copyWith(color: widget.valueColor),
    );
    if (widget.change == 0) return value;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 4,
        children: [
          value,
          Text(
            formatSignedModifier(widget.change),
            key: const ValueKey('combat_stat_change'),
            style: TextStyle(
              color: AppColors.ofChange(widget.change),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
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
