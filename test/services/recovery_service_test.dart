//test/services/recovery_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/services/recovery_service.dart';

void main() {
  group('RecoveryService', () {
    test('a breather restores 5 + Constitution + level Health', () {
      expect(RecoveryService.breatherHealing(constitution: 2, level: 3), 10);
    });

    test('sleep restores 10 + Constitution + level Health', () {
      expect(RecoveryService.sleepHealing(constitution: 2, level: 3), 15);
    });

    test('a negative Constitution never makes healing negative', () {
      expect(RecoveryService.breatherHealing(constitution: -9, level: 1), 0);
      expect(RecoveryService.sleepHealing(constitution: -12, level: 1), 0);
    });

    test('an hour of rest restores at most 6 + Magic', () {
      expect(RecoveryService.maxRestManaPerHour(3), 9);
      expect(RecoveryService.maxRestManaPerHour(-7), 0);
    });

    test('an hour of rest restores the total of 1d6 + Magic', () {
      expect(RecoveryService.restManaPerHour(7), 7);
      expect(RecoveryService.restManaPerHour(-1), 0);
    });
  });
}
