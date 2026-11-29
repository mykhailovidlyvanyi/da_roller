//lib/widgets/character/money/money_section.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/character/character_money.dart';

class MoneySection extends StatefulWidget {
  final CharacterMoney money;
  final ValueChanged<CharacterMoney> onChanged;

  const MoneySection({super.key, required this.money, required this.onChanged});

  @override
  State<MoneySection> createState() => _MoneySectionState();
}

class _MoneySectionState extends State<MoneySection> {
  late final TextEditingController _goldController;
  late final TextEditingController _silverController;
  late final TextEditingController _copperController;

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
      _updateController(_goldController, widget.money.goldCoins);
      _updateController(_silverController, widget.money.silverCoins);
      _updateController(_copperController, widget.money.copperCoins);
    }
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

  void _commitChanges() {
    final gold = int.tryParse(_goldController.text) ?? 0;
    final silver = int.tryParse(_silverController.text) ?? 0;
    final copper = int.tryParse(_copperController.text) ?? 0;

    widget.onChanged(
      CharacterMoney.fromDenominations(
        goldCoins: gold,
        silverCoins: silver,
        copperCoins: copper,
      ),
    );
  }

  Widget _buildCoinField({
    required String label,
    required String abbreviation,
    required TextEditingController controller,
  }) {
    return Expanded(
      child: Focus(
        onFocusChange: (hasFocus) {
          if (!hasFocus) {
            _commitChanges();
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 12),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => _commitChanges(),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                suffixText: abbreviation,
                filled: true,
                fillColor: const Color(0xFF1C1C1C),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFF383838)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFF383838)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFF888888)),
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
        color: const Color(0xFF242424),
        border: Border.all(color: const Color(0xFF383838)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _buildCoinField(
            label: 'Gold Coins',
            abbreviation: 'GC',
            controller: _goldController,
          ),
          const SizedBox(width: 12),
          _buildCoinField(
            label: 'Silver Coins',
            abbreviation: 'SC',
            controller: _silverController,
          ),
          const SizedBox(width: 12),
          _buildCoinField(
            label: 'Copper Coins',
            abbreviation: 'CC',
            controller: _copperController,
          ),
        ],
      ),
    );
  }
}
