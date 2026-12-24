//test/helpers/token_taps.dart

import 'package:flutter/gestures.dart'
    show kDoubleTapMinTime, kDoubleTapTimeout;
import 'package:flutter_test/flutter_test.dart';

// The taps of the game master on a token of the battle map.
extension TokenTaps on WidgetTester {
  // Makes the token the target, and waits until a next tap is not the second
  // one of a double tap.
  Future<void> targetAt(Offset place) async {
    await tapAt(place);
    await pump(kDoubleTapTimeout);
    await pumpAndSettle();
  }

  // Makes the token active.
  Future<void> activateAt(Offset place) async {
    await tapAt(place);
    await pump(kDoubleTapMinTime);
    await tapAt(place);
    await pumpAndSettle();
  }
}
