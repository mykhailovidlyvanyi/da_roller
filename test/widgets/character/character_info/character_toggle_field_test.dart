//test/widgets/character/character_info/character_toggle_field_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/character_info/character_field.dart';
import 'package:da_roller/widgets/character/character_info/character_toggle_field.dart';

void main() {
  Finder boxOf(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );

  Future<void> pumpRow(WidgetTester tester, {ValueChanged<bool>? onChanged}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: CharacterField(
                  key: const ValueKey('field'),
                  label: 'RACE',
                  controller: TextEditingController(),
                  hint: '-',
                  horizontal: true,
                ),
              ),
              CharacterToggleField(
                key: const ValueKey('toggle'),
                label: 'GREY WARDEN',
                value: false,
                onChanged: onChanged ?? (_) {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  group('CharacterToggleField', () {
    testWidgets('shows the label before a box as tall as a field box', (
      tester,
    ) async {
      await pumpRow(tester);

      final label = tester.getRect(find.text('GREY WARDEN'));
      final box = tester.getRect(boxOf('toggle'));

      expect(label.right, lessThanOrEqualTo(box.left));
      expect(label.top, greaterThanOrEqualTo(box.top));
      expect(label.bottom, lessThanOrEqualTo(box.bottom));
      expect(box.height, tester.getSize(boxOf('field')).height);
      expect(box.bottom, tester.getRect(boxOf('field')).bottom);
    });

    testWidgets('keeps the box narrow, only for the switch', (tester) async {
      await pumpRow(tester);

      expect(
        tester.getSize(boxOf('toggle')).width,
        CharacterToggleField.boxWidth,
      );
    });

    testWidgets('switches on a tap anywhere on the box', (tester) async {
      bool? changed;

      await pumpRow(tester, onChanged: (value) => changed = value);
      await tester.tapAt(
        tester.getRect(boxOf('toggle')).centerLeft + const Offset(4, 0),
      );

      expect(changed, isTrue);
    });
  });
}
