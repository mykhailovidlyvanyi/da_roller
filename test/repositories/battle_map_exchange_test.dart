//test/repositories/battle_map_exchange_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/repositories/battle_map_exchange.dart';

void main() {
  group('LocalBattleMapExchange', () {
    test('brings events back to every listener in the order sent', () async {
      final exchange = LocalBattleMapExchange();
      final first = exchange.events.toList();
      final second = exchange.events.toList();

      await exchange.send(const BattleMapRequested('r1'));
      await exchange.send(
        const BattleMapStateSent(BattleMap(), requestId: 'r1'),
      );
      await exchange.close();

      for (final events in [await first, await second]) {
        expect(events, [isA<BattleMapRequested>(), isA<BattleMapStateSent>()]);
      }
    });

    test('ignores what is sent after it is closed', () async {
      final exchange = LocalBattleMapExchange();
      await exchange.close();

      await expectLater(
        exchange.send(const BattleMapRequested('r1')),
        completes,
      );
    });
  });
}
