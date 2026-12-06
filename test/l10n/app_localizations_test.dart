//test/l10n/app_localizations_test.dart

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readArb(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}

Set<String> _messageKeys(Map<String, dynamic> arb) {
  return arb.keys.where((key) => !key.startsWith('@')).toSet();
}

void main() {
  test('the Ukrainian ARB file has every English message', () {
    final english = _messageKeys(_readArb('lib/l10n/app_en.arb'));
    final ukrainian = _messageKeys(_readArb('lib/l10n/app_uk.arb'));

    expect(english.difference(ukrainian), isEmpty);
    expect(ukrainian.difference(english), isEmpty);
  });

  test('UI texts use a plain hyphen as a dash', () {
    for (final path in ['lib/l10n/app_en.arb', 'lib/l10n/app_uk.arb']) {
      final text = File(path).readAsStringSync();

      expect(text.contains('–'), isFalse, reason: path);
      expect(text.contains('—'), isFalse, reason: path);
    }
  });
}
