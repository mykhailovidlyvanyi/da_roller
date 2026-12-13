//lib/widgets/character/common/cost_input.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_money.dart';

import 'package:da_roller/widgets/character/common/form_input.dart';

/// Holds the gold, silver and copper fields of a cost in an editor.
/// The fields may hold any amounts (e.g. 1 SC and 100 CC), they are
/// summed into copper coins on save.
class CostControllers {
  final TextEditingController gold;
  final TextEditingController silver;
  final TextEditingController copper;

  CostControllers._(this.gold, this.silver, this.copper);

  factory CostControllers(int? totalCopperCoins) {
    if (totalCopperCoins == null) {
      return CostControllers._(
        TextEditingController(),
        TextEditingController(),
        TextEditingController(),
      );
    }

    final money = CharacterMoney(totalCopperCoins: totalCopperCoins);
    return CostControllers._(
      TextEditingController(text: money.goldCoins.toString()),
      TextEditingController(text: money.silverCoins.toString()),
      TextEditingController(text: money.copperCoins.toString()),
    );
  }

  /// The cost in copper coins, or null when every field is empty.
  /// Call it only after the form has been validated.
  int? get totalCopperCoins {
    final texts = [gold.text.trim(), silver.text.trim(), copper.text.trim()];
    if (texts.every((text) => text.isEmpty)) return null;

    int parse(String text) => text.isEmpty ? 0 : int.parse(text);

    return CharacterMoney.fromDenominations(
      goldCoins: parse(texts[0]),
      silverCoins: parse(texts[1]),
      copperCoins: parse(texts[2]),
    ).totalCopperCoins;
  }

  void dispose() {
    gold.dispose();
    silver.dispose();
    copper.dispose();
  }
}

class CostInput extends StatelessWidget {
  final CostControllers controllers;

  /// The caption above the fields, "Cost" by default.
  final String? label;

  const CostInput({super.key, required this.controllers, this.label});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fields = [
      (controllers.gold, l10n.goldCoinsAbbr),
      (controllers.silver, l10n.silverCoinsAbbr),
      (controllers.copper, l10n.copperCoinsAbbr),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label ?? l10n.cost,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < fields.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: FormInput(
                  controller: fields[i].$1,
                  label: fields[i].$2,
                  keyboardType: TextInputType.number,
                  isInteger: true,
                  minValue: 0,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
