//lib/models/table/pubnub_keys.dart

// The publish and subscribe keys of one PubNub keyset. Players who enter the
// same keys share one space, where each table is found by its PIN.
class PubNubKeys {
  static final _publishKeyPattern = RegExp(r'pub-c-[0-9a-zA-Z-]+');
  static final _subscribeKeyPattern = RegExp(r'sub-c-[0-9a-zA-Z-]+');
  static final _secretKeyPattern = RegExp(r'sec-c-');

  final String publishKey;
  final String subscribeKey;

  const PubNubKeys({required this.publishKey, required this.subscribeKey});

  // Finds both keys in pasted text, whatever surrounds them: a line from
  // the PubNub dashboard or a message from another player. Null when one of
  // them is missing.
  static PubNubKeys? parse(String text) {
    final publishKey = _publishKeyPattern.firstMatch(text)?.group(0);
    final subscribeKey = _subscribeKeyPattern.firstMatch(text)?.group(0);

    if (publishKey == null || subscribeKey == null) return null;

    return PubNubKeys(publishKey: publishKey, subscribeKey: subscribeKey);
  }

  // True when the text holds a secret key. It gives full control of the
  // keyset and never belongs in the app.
  static bool containsSecretKey(String text) =>
      _secretKeyPattern.hasMatch(text);

  @override
  bool operator ==(Object other) =>
      other is PubNubKeys &&
      other.publishKey == publishKey &&
      other.subscribeKey == subscribeKey;

  @override
  int get hashCode => Object.hash(publishKey, subscribeKey);
}
