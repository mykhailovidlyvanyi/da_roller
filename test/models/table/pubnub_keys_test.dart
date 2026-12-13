//test/models/table/pubnub_keys_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/table/pubnub_keys.dart';

void main() {
  group('PubNubKeys', () {
    test('finds both keys in pasted text', () {
      final keys = PubNubKeys.parse(
        'Publish Key: pub-c-1a2b-3c4d\nSubscribe Key: sub-c-5e6f-7a8b',
      );

      expect(
        keys,
        const PubNubKeys(
          publishKey: 'pub-c-1a2b-3c4d',
          subscribeKey: 'sub-c-5e6f-7a8b',
        ),
      );
    });

    test('needs both keys', () {
      expect(PubNubKeys.parse('pub-c-1a2b'), isNull);
      expect(PubNubKeys.parse('sub-c-1a2b'), isNull);
      expect(PubNubKeys.parse(''), isNull);
    });

    test('spots a secret key', () {
      expect(PubNubKeys.containsSecretKey('pub-c-1 sub-c-2 sec-c-3'), isTrue);
      expect(PubNubKeys.containsSecretKey('pub-c-1 sub-c-2'), isFalse);
    });
  });
}
