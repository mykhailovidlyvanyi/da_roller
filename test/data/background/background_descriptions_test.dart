// test/data/background/background_descriptions_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/background/background_descriptions.dart';
import 'package:da_roller/data/background/backgrounds.dart';

void main() {
  group('Background descriptions', () {
    test('every background has a description', () {
      for (final background in backgrounds) {
        expect(
          backgroundDescriptions[background.id]?.trim(),
          isNotEmpty,
          reason: '${background.id} has no description',
        );
      }
    });
  });
}
