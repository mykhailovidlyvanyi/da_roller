//test/models/character/home_county_test.dart

import 'package:da_roller/models/character/home_county.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeCounty', () {
    test('all Home Counties have unique IDs', () {
      final ids = HomeCounty.values.map((county) => county.id).toSet();

      expect(ids.length, HomeCounty.values.length);
      expect(HomeCounty.values.length, 21);
    });

    test('all Home Counties have translation keys', () {
      for (final county in HomeCounty.values) {
        expect(county.translationKey, 'home_county.${county.id}.name');
      }
    });

    test('provides the correct additional language', () {
      const expectedLanguages = {
        HomeCounty.orzammar: 'dwarven',
        HomeCounty.antiva: 'antivan',
        HomeCounty.tevinterImperium: 'tevinter',
        HomeCounty.anderfels: 'ander',
        HomeCounty.rivain: 'rivaini',
        HomeCounty.dales: 'elven',
        HomeCounty.orlesianEmpire: 'orlesian',
        HomeCounty.parVollen: 'qunlat',
        HomeCounty.seheron: 'qunlat',
        HomeCounty.ferelden: 'trade_tongue',
        HomeCounty.nevarra: 'trade_tongue',
        HomeCounty.freeMarchesKirkwall: 'trade_tongue',
        HomeCounty.freeMarchesStarkhaven: 'trade_tongue',
        HomeCounty.freeMarchesTantervale: 'trade_tongue',
        HomeCounty.freeMarchesWycome: 'trade_tongue',
        HomeCounty.freeMarchesOstwick: 'trade_tongue',
        HomeCounty.freeMarchesAnsburg: 'trade_tongue',
        HomeCounty.freeMarchesMarkham: 'trade_tongue',
        HomeCounty.freeMarchesHasmal: 'trade_tongue',
        HomeCounty.freeMarchesHercinia: 'trade_tongue',
        HomeCounty.freeMarchesKaiten: 'trade_tongue',
      };

      for (final entry in expectedLanguages.entries) {
        expect(
          entry.key.additionalLanguageId,
          entry.value,
          reason: '${entry.key} should provide ${entry.value}',
        );
      }
    });

    test('all Free Marches regions provide Trade Tongue', () {
      const freeMarches = [
        HomeCounty.freeMarchesKirkwall,
        HomeCounty.freeMarchesStarkhaven,
        HomeCounty.freeMarchesTantervale,
        HomeCounty.freeMarchesWycome,
        HomeCounty.freeMarchesOstwick,
        HomeCounty.freeMarchesAnsburg,
        HomeCounty.freeMarchesMarkham,
        HomeCounty.freeMarchesHasmal,
        HomeCounty.freeMarchesHercinia,
        HomeCounty.freeMarchesKaiten,
      ];

      for (final county in freeMarches) {
        expect(county.additionalLanguageId, 'trade_tongue');
      }
    });
  });
}
