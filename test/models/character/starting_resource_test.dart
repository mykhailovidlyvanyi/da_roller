//test/models/character/starting_resource_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/starting_resource.dart';

void main() {
  group('StartingResource', () {
    test('calculates a resource using base value and dice', () {
      const resource = StartingResource(baseValue: 30, diceCount: 1);

      expect(resource.calculate(diceResults: [4]), 34);
    });

    test('calculates a resource using base value, attribute, and dice', () {
      const resource = StartingResource(
        baseValue: 25,
        attributeName: 'CONSTITUTION',
        diceCount: 1,
      );

      expect(
        resource.calculate(attributes: {'CONSTITUTION': 3}, diceResults: [5]),
        33,
      );
    });

    test('uses zero when the required attribute is missing', () {
      const resource = StartingResource(
        baseValue: 20,
        attributeName: 'CONSTITUTION',
        diceCount: 1,
      );

      expect(resource.calculate(diceResults: [6]), 26);
    });

    test('calculates a resource without dice', () {
      const resource = StartingResource(
        baseValue: 10,
        attributeName: 'MAGIC',
        diceCount: 0,
      );

      expect(resource.calculate(attributes: {'MAGIC': 4}), 14);
    });

    test('throws when the number of dice results is incorrect', () {
      const resource = StartingResource(baseValue: 30, diceCount: 1);

      expect(() => resource.calculate(diceResults: []), throwsArgumentError);

      expect(
        () => resource.calculate(diceResults: [2, 3]),
        throwsArgumentError,
      );
    });

    test('throws when a die result is below the minimum', () {
      const resource = StartingResource(baseValue: 30, diceCount: 1);

      expect(() => resource.calculate(diceResults: [0]), throwsArgumentError);
    });

    test('throws when a die result exceeds the maximum', () {
      const resource = StartingResource(baseValue: 30, diceCount: 1);

      expect(() => resource.calculate(diceResults: [7]), throwsArgumentError);
    });
  });
}
