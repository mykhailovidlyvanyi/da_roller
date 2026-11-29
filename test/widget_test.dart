//test/widget_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/main.dart';

void main() {
  testWidgets('Character Selection screen is displayed', (tester) async {
    await tester.pumpWidget(const DiceRollerApp());

    expect(find.text('MY CHARACTERS'), findsOneWidget);
    expect(find.text('Character 1'), findsOneWidget);
    expect(find.text('CREATE NEW CHARACTER'), findsOneWidget);
    expect(find.text('OPEN DICE ROLLER'), findsOneWidget);
  });
}
