//test/models/table/pubnub_keys_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/table/pubnub_keys.dart';

void main() {
  group('PubNubKeys', () {
    test('reads each key without the spaces around it', () {
      expect(
        PubNubKeys.readPublishKey(' pub-c-1a2b-3c4d\n'),
        'pub-c-1a2b-3c4d',
      );
      expect(
        PubNubKeys.readSubscribeKey(' sub-c-5e6f-7a8b\n'),
        'sub-c-5e6f-7a8b',
      );
    });

    test('refuses a key of the other kind and other text', () {
      expect(PubNubKeys.readPublishKey('sub-c-1a2b'), isNull);
      expect(PubNubKeys.readSubscribeKey('pub-c-1a2b'), isNull);
      expect(PubNubKeys.readPublishKey('pub-c-1a2b sub-c-1a2b'), isNull);
      expect(PubNubKeys.readPublishKey(''), isNull);
    });

    test('refuses several keys glued together', () {
      expect(PubNubKeys.readPublishKey('pub-c-1a2bsub-c-3c4d'), isNull);
      expect(PubNubKeys.readSubscribeKey('sub-c-1a2bsec-c-3c4d'), isNull);
    });

    test('spots a secret key', () {
      expect(PubNubKeys.containsSecretKey('pub-c-1 sub-c-2 sec-c-3'), isTrue);
      expect(PubNubKeys.containsSecretKey('pub-c-1 sub-c-2'), isFalse);
    });
  });
}
