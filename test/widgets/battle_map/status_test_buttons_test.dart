//test/widgets/battle_map/status_test_buttons_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/widgets/battle_map/status_test_buttons.dart';

void main() {
  testWidgets('take and give 10 Health and Mana within their limits', (
    tester,
  ) async {
    final combat = CharacterCombat(maxMana: 15, currentMana: 15);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusTestButtons(combat: combat, onChanged: (_) {}),
        ),
      ),
    );

    await tester.tap(find.text('-10 HP'));
    expect(combat.currentHealth, 20);
    await tester.tap(find.text('+10 HP'));
    await tester.tap(find.text('+10 HP'));
    expect(combat.currentHealth, 30);

    await tester.tap(find.text('-10 MP'));
    await tester.tap(find.text('-10 MP'));
    expect(combat.currentMana, 0);
    await tester.tap(find.text('+10 MP'));
    expect(combat.currentMana, 10);

    // A bonus is lost first.
    await tester.tap(find.text('+10 bonus HP'));
    await tester.tap(find.text('+10 bonus MP'));
    expect((combat.bonusHealth, combat.bonusMana), (10, 10));
    await tester.tap(find.text('-10 HP'));
    await tester.tap(find.text('-10 MP'));
    expect((combat.bonusHealth, combat.currentHealth), (0, 30));
    expect((combat.bonusMana, combat.currentMana), (0, 10));
  });
}
