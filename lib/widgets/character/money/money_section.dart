//lib/widgets/character/money/money_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';
import 'package:flutter/services.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_money.dart';

class MoneySection extends StatefulWidget {
  final CharacterMoney money;
  final ValueChanged<CharacterMoney> onChanged;
  final bool readOnly;

  const MoneySection({
    super.key,
    required this.money,
    required this.onChanged,
    this.readOnly = false,
  });

  @override
  State<MoneySection> createState() => _MoneySectionState();
}

class _MoneySectionState extends State<MoneySection> {
  late final TextEditingController _goldController;
  late final TextEditingController _silverController;
  late final TextEditingController _copperController;

  bool _showInsufficientFunds = false;

  @override
  void initState() {
    super.initState();

    _goldController = TextEditingController(
      text: widget.money.goldCoins.toString(),
    );
    _silverController = TextEditingController(
      text: widget.money.silverCoins.toString(),
    );
    _copperController = TextEditingController(
      text: widget.money.copperCoins.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant MoneySection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.money.totalCopperCoins != widget.money.totalCopperCoins) {
      _updateControllers(widget.money);
    }
  }

  void _updateControllers(CharacterMoney money) {
    _updateController(_goldController, money.goldCoins);
    _updateController(_silverController, money.silverCoins);
    _updateController(_copperController, money.copperCoins);
  }

  void _updateController(TextEditingController controller, int value) {
    final text = value.toString();

    if (controller.text != text) {
      controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  int _getUpdatedBalance({
    required String input,
    required int currentValue,
    required int copperMultiplier,
    required int currentTotal,
  }) {
    if (input.isEmpty || input == '+' || input == '-') {
      return currentTotal;
    }

    final value = int.tryParse(input);

    if (value == null) {
      return currentTotal;
    }

    if (input.startsWith('+') || input.startsWith('-')) {
      return currentTotal + value * copperMultiplier;
    }

    final otherCoins = currentTotal - currentValue * copperMultiplier;

    return otherCoins + value * copperMultiplier;
  }

  void _commitChanges() {
    if (widget.readOnly) return;

    final currentTotal = widget.money.totalCopperCoins;

    final newTotal = _getUpdatedBalance(
      input: _goldController.text,
      currentValue: widget.money.goldCoins,
      copperMultiplier: 10000,
      currentTotal: currentTotal,
    );

    final updatedTotal = _getUpdatedBalance(
      input: _silverController.text,
      currentValue: widget.money.silverCoins,
      copperMultiplier: 100,
      currentTotal: newTotal,
    );

    final finalTotal = _getUpdatedBalance(
      input: _copperController.text,
      currentValue: widget.money.copperCoins,
      copperMultiplier: 1,
      currentTotal: updatedTotal,
    );

    if (finalTotal < 0) {
      setState(() {
        _showInsufficientFunds = true;
      });

      _updateControllers(widget.money);
      return;
    }

    final updatedMoney = CharacterMoney(totalCopperCoins: finalTotal);

    if (finalTotal != currentTotal) {
      setState(() {
        _showInsufficientFunds = false;
      });
    }

    // Normalize all fields, removing arithmetic signs.
    _updateControllers(updatedMoney);

    widget.onChanged(updatedMoney);
  }

  Widget _buildCoinField({
    required String label,
    required String abbreviation,
    required TextEditingController controller,
  }) {
    return Expanded(
      child: Focus(
        onFocusChange: (hasFocus) {
          if (!hasFocus && !widget.readOnly) {
            _commitChanges();
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              readOnly: widget.readOnly,
              showCursor: !widget.readOnly,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              inputFormatters: widget.readOnly
                  ? null
                  : [FilteringTextInputFormatter.allow(RegExp(r'^[+-]?\d*$'))],
              onSubmitted: widget.readOnly ? null : (_) => _commitChanges(),
              style: const TextStyle(color: AppColors.foreground, fontSize: 16),
              decoration: InputDecoration(
                suffixText: abbreviation,
                filled: true,
                fillColor: AppColors.surfaceRaised,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: AppColors.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _goldController.dispose();
    _silverController.dispose();
    _copperController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildCoinField(
                label: context.l10n.goldCoins,
                abbreviation: context.l10n.goldCoinsAbbr,
                controller: _goldController,
              ),
              const SizedBox(width: 12),
              _buildCoinField(
                label: context.l10n.silverCoins,
                abbreviation: context.l10n.silverCoinsAbbr,
                controller: _silverController,
              ),
              const SizedBox(width: 12),
              _buildCoinField(
                label: context.l10n.copperCoins,
                abbreviation: context.l10n.copperCoinsAbbr,
                controller: _copperController,
              ),
            ],
          ),
          if (_showInsufficientFunds && !widget.readOnly) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.insufficientFunds,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  color: AppColors.error,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() {
                      _showInsufficientFunds = false;
                    });
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
