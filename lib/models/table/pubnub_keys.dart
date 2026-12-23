//lib/models/table/pubnub_keys.dart

// The publish and subscribe keys of one PubNub keyset. Players who enter the
// same keys share one space, where each table is found by its PIN.
class PubNubKeys {
  static final _publishKeyPattern = RegExp(r'^pub-c-[0-9a-zA-Z-]+$');
  static final _subscribeKeyPattern = RegExp(r'^sub-c-[0-9a-zA-Z-]+$');
  static final _keyStartPattern = RegExp(r'(pub|sub|sec)-c-');
  static final _secretKeyPattern = RegExp(r'sec-c-');

  final String publishKey;
  final String subscribeKey;

  const PubNubKeys({required this.publishKey, required this.subscribeKey});

  // The publish key as entered, without the spaces around it, or null when
  // the text is not one.
  static String? readPublishKey(String text) => _read(text, _publishKeyPattern);

  // The same for the subscribe key.
  static String? readSubscribeKey(String text) =>
      _read(text, _subscribeKeyPattern);

  static String? _read(String text, RegExp pattern) {
    final key = text.trim();

    // Lines pasted into a field of one line come glued together, and several
    // keys in a row look like one long key.
    if (_keyStartPattern.allMatches(key).length != 1) return null;

    return pattern.hasMatch(key) ? key : null;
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
