//lib/models/dm/spared_hit.dart

import 'package:da_roller/models/dice/roll_target.dart';

// A hit that did nothing to the spirit [target], as only magic hurts it. [count] takes
// its [damage] all the same. A reroll of it has the key of the first one in
// [replacedKey].
typedef SparedHit = ({
  Object key,
  Object? replacedKey,
  RollTarget target,
  int damage,
  String? turnId,
  void Function() count,
});
