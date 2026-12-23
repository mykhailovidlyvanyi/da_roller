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

      exchange.send(const BattleMapRequested(id: 'r1', deviceId: 'd1'));
      exchange.send(
        const BattleMapStateSent(id: 's1', map: BattleMap(), revision: 1),
      );
      await exchange.close();

      for (final events in [await first, await second]) {
        expect(events, [isA<BattleMapRequested>(), isA<BattleMapStateSent>()]);
      }
    });

    test('ignores what is sent after it is closed', () async {
      final exchange = LocalBattleMapExchange();
      await exchange.close();

      expect(
        () => exchange.send(const BattleMapRequested(id: 'r1', deviceId: 'd1')),
        returnsNormally,
      );
    });
  });
}
