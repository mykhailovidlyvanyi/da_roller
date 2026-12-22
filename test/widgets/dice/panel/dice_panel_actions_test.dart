//test/widgets/dice/panel/dice_panel_actions_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/dice/panel/dice_panel_actions.dart';

void main() {
  group('DicePanelActions', () {
    testWidgets('opens the roll history, even while the dice roll', (
      tester,
    ) async {
      var opened = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DicePanelActions(
              isRolling: true,
              onOpenSkinSelection: () {},
              onRollAll: () {},
              onToggleHistory: () => opened = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Roll history'));

      expect(opened, isTrue);
    });
  });
}
