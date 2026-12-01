//test/widgets/character/character_info/character_avatar_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/widgets/character/character_info/character_avatar.dart';

void main() {
  group('CharacterAvatar', () {
    testWidgets('displays placeholder when no photo is selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CharacterAvatar(avatarBytes: null, onChanged: (_) {}),
          ),
        ),
      );

      expect(find.text('ADD PHOTO'), findsOneWidget);
      expect(find.byIcon(Icons.add_a_photo_outlined), findsOneWidget);
    });

    testWidgets('uses circular shape', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CharacterAvatar(avatarBytes: null, onChanged: (_) {}),
          ),
        ),
      );

      final circularContainer = find.byWidgetPredicate((widget) {
        if (widget is! Container) return false;

        final decoration = widget.decoration;

        return decoration is BoxDecoration &&
            decoration.shape == BoxShape.circle;
      });

      expect(circularContainer, findsOneWidget);
    });

    testWidgets('displays selected avatar image', (tester) async {
      final avatarBytes = Uint8List.fromList(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CharacterAvatar(avatarBytes: avatarBytes, onChanged: (_) {}),
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);

      final image = tester.widget<Image>(find.byType(Image));

      expect(image.image, isA<MemoryImage>());
      expect((image.image as MemoryImage).bytes, avatarBytes);
      expect(find.text('ADD PHOTO'), findsNothing);
    });

    testWidgets('notifies when avatar is removed', (tester) async {
      final avatarBytes = Uint8List.fromList([1, 2, 3]);

      Uint8List? updatedBytes = avatarBytes;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CharacterAvatar(
              avatarBytes: avatarBytes,
              onChanged: (bytes) {
                updatedBytes = bytes;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(updatedBytes, isNull);
    });
  });
}
