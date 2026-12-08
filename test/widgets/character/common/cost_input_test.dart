//test/widgets/character/common/cost_input_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/l10n/app_localizations_en.dart';
import 'package:da_roller/widgets/character/common/cost_format.dart';
import 'package:da_roller/widgets/character/common/cost_input.dart';

void main() {
  group('formatCost', () {
    final l10n = AppLocalizationsEn();

    test('splits copper coins into gold, silver and copper', () {
      expect(formatCost(10520, l10n), '1 GC 5 SC 20 CC');
    });

    test('skips zero denominations', () {
      expect(formatCost(10000, l10n), '1 GC');
      expect(formatCost(1500, l10n), '15 SC');
      expect(formatCost(10007, l10n), '1 GC 7 CC');
    });

    test('shows zero as copper coins', () {
      expect(formatCost(0, l10n), '0 CC');
    });
  });

  group('CostControllers', () {
    test('fills the fields with the denominations of a cost', () {
      final controllers = CostControllers(10520);
      addTearDown(controllers.dispose);

      expect(controllers.gold.text, '1');
      expect(controllers.silver.text, '5');
      expect(controllers.copper.text, '20');
    });

    test('leaves the fields empty when there is no cost', () {
      final controllers = CostControllers(null);
      addTearDown(controllers.dispose);

      expect(controllers.gold.text, isEmpty);
      expect(controllers.totalCopperCoins, isNull);
    });

    test('sums any amounts in the fields into copper coins', () {
      final controllers = CostControllers(null);
      addTearDown(controllers.dispose);

      controllers.silver.text = '1';
      expect(controllers.totalCopperCoins, 100);

      controllers.copper.text = '100';
      expect(controllers.totalCopperCoins, 200);

      controllers.gold.text = '2';
      controllers.silver.text = '150';
      controllers.copper.text = ' ';
      expect(controllers.totalCopperCoins, 35000);
    });
  });
}
