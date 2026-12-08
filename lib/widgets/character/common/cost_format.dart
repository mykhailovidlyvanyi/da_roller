//lib/widgets/character/common/cost_format.dart

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_money.dart';

/// Formats a cost stored in copper coins as gold, silver and copper coins,
/// skipping the zero denominations (e.g. "1 ЗМ 5 ММ").
String formatCost(int totalCopperCoins, AppLocalizations l10n) {
  final money = CharacterMoney(totalCopperCoins: totalCopperCoins);
  final parts = [
    if (money.goldCoins > 0) '${money.goldCoins} ${l10n.goldCoinsAbbr}',
    if (money.silverCoins > 0) '${money.silverCoins} ${l10n.silverCoinsAbbr}',
    if (money.copperCoins > 0) '${money.copperCoins} ${l10n.copperCoinsAbbr}',
  ];

  if (parts.isEmpty) return '0 ${l10n.copperCoinsAbbr}';

  return parts.join(' ');
}
