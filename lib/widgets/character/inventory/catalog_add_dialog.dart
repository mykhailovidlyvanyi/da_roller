//lib/widgets/character/inventory/catalog_add_dialog.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/widgets/character/common/cost_format.dart';
import 'package:da_roller/widgets/character/common/cost_input.dart';
import 'package:da_roller/widgets/character/common/form_checkbox.dart';

/// What the player chose in [CatalogAddDialog].
class CatalogAddResult {
  final int quantity;

  /// Copper coins to take from the purse, 0 when the item is free.
  final int paid;

  /// Whether to open the item editor before the item is added.
  final bool editFirst;

  const CatalogAddResult({
    required this.quantity,
    required this.paid,
    required this.editFirst,
  });
}

/// Confirms adding a catalog item: how many, and whether to pay for it
/// from the purse. The player enters the amount the GM named; the catalog
/// price is never suggested.
class CatalogAddDialog extends StatefulWidget {
  final String itemName;
  final CharacterMoney money;

  /// The step of the quantity counter, or null when the item is added one
  /// at a time (weapons, armor, shields).
  final int? quantityStep;

  const CatalogAddDialog({
    super.key,
    required this.itemName,
    required this.money,
    this.quantityStep,
  });

  static Future<CatalogAddResult?> show(
    BuildContext context, {
    required String itemName,
    required CharacterMoney money,
    int? quantityStep,
  }) {
    return showDialog<CatalogAddResult>(
      context: context,
      builder: (_) => CatalogAddDialog(
        itemName: itemName,
        money: money,
        quantityStep: quantityStep,
      ),
    );
  }

  @override
  State<CatalogAddDialog> createState() => _CatalogAddDialogState();
}

class _CatalogAddDialogState extends State<CatalogAddDialog> {
  final _formKey = GlobalKey<FormState>();
  final _costControllers = CostControllers(null);

  late int _quantity = widget.quantityStep ?? 1;
  bool _pay = false;

  @override
  void initState() {
    super.initState();

    for (final controller in [
      _costControllers.gold,
      _costControllers.silver,
      _costControllers.copper,
    ]) {
      controller.addListener(_onCostChanged);
    }
  }

  @override
  void dispose() {
    _costControllers.dispose();
    super.dispose();
  }

  void _onCostChanged() => setState(() {});

  /// The amount in the fields, or null while a field holds no valid
  /// number. Empty fields count as 0.
  int? get _enteredAmount {
    final values = [
      _costControllers.gold.text,
      _costControllers.silver.text,
      _costControllers.copper.text,
    ].map((text) => text.trim().isEmpty ? 0 : int.tryParse(text.trim()));

    if (values.any((value) => value == null || value < 0)) return null;

    final [gold, silver, copper] = values.toList();

    return CharacterMoney.fromDenominations(
      goldCoins: gold!,
      silverCoins: silver!,
      copperCoins: copper!,
    ).totalCopperCoins;
  }

  int get _paid => _pay ? (_enteredAmount ?? 0) : 0;

  bool get _canAfford => _paid <= widget.money.totalCopperCoins;

  void _submit({required bool editFirst}) {
    if (_pay && !_formKey.currentState!.validate()) return;
    if (!_canAfford) return;

    Navigator.pop(
      context,
      CatalogAddResult(quantity: _quantity, paid: _paid, editFirst: editFirst),
    );
  }

  Widget _buildQuantity(AppLocalizations l10n, int step) {
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.quantityLabel,
            style: const TextStyle(color: AppColors.foreground, fontSize: 14),
          ),
        ),
        IconButton(
          key: const ValueKey('catalog-quantity-decrease'),
          onPressed: _quantity > step
              ? () => setState(() => _quantity -= step)
              : null,
          icon: const Icon(Icons.remove),
          color: AppColors.foreground,
        ),
        Text(
          '$_quantity',
          key: const ValueKey('catalog-quantity'),
          style: const TextStyle(color: AppColors.foreground, fontSize: 16),
        ),
        IconButton(
          key: const ValueKey('catalog-quantity-increase'),
          onPressed: () => setState(() => _quantity += step),
          icon: const Icon(Icons.add),
          color: AppColors.foreground,
        ),
      ],
    );
  }

  Widget _buildPayment(AppLocalizations l10n) {
    final balance = widget.money.totalCopperCoins;
    final left = balance - _paid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormCheckbox(
          key: const ValueKey('catalog-pay'),
          label: l10n.payFromPurse,
          value: _pay,
          onChanged: (value) => setState(() => _pay = value),
        ),
        Text(
          l10n.purseBalance(formatCost(balance, l10n)),
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        if (_pay) ...[
          const SizedBox(height: 12),
          CostInput(controllers: _costControllers, label: l10n.paymentAmount),
          const SizedBox(height: 8),
          Text(
            _canAfford
                ? l10n.balanceAfterPayment(formatCost(left, l10n))
                : l10n.insufficientFunds,
            key: const ValueKey('catalog-balance-after'),
            style: TextStyle(
              color: _canAfford ? AppColors.muted : AppColors.error,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final step = widget.quantityStep;
    final width = (MediaQuery.of(context).size.width - 128).clamp(160.0, 400.0);

    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(
        widget.itemName,
        style: const TextStyle(color: AppColors.foreground, fontSize: 18),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: width,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (step != null) ...[
                  _buildQuantity(l10n, step),
                  const SizedBox(height: 8),
                ],
                _buildPayment(l10n),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const ValueKey('catalog-edit-first'),
          onPressed: _canAfford ? () => _submit(editFirst: true) : null,
          child: Text(l10n.editBeforeAdding),
        ),
        TextButton(
          key: const ValueKey('catalog-add'),
          onPressed: _canAfford ? () => _submit(editFirst: false) : null,
          style: TextButton.styleFrom(foregroundColor: AppColors.action),
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
