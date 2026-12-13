//test/widgets/character/creation/steps/creation_status_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 200, child: child),
        ),
      ),
    );
  }

  bool isShown(WidgetTester tester, String text) {
    return tester
        .widget<Visibility>(
          find
              .ancestor(of: find.text(text), matching: find.byType(Visibility))
              .first,
        )
        .visible;
  }

  Icon iconOf(WidgetTester tester, Type statusType) {
    return tester.widget<Icon>(
      find.descendant(of: find.byType(statusType), matching: find.byType(Icon)),
    );
  }

  testWidgets('pending status has an orange icon and text', (tester) async {
    await tester.pumpWidget(wrap(const CreationPendingStatus('Do it')));

    final icon = iconOf(tester, CreationPendingStatus);
    final text = tester.widget<Text>(find.text('Do it'));

    expect(icon.icon, Icons.error_outline);
    expect(icon.color, AppColors.warning);
    expect(text.style?.color, AppColors.warning);
  });

  testWidgets('done status has a green check', (tester) async {
    await tester.pumpWidget(wrap(const CreationDoneStatus('Done')));

    final icon = iconOf(tester, CreationDoneStatus);

    expect(icon.icon, Icons.check_circle);
    expect(icon.color, AppColors.success);
  });

  group('CreationChoiceStatus', () {
    Widget status({required bool isSelected}) {
      return wrap(
        CreationChoiceStatus(
          isSelected: isSelected,
          pendingMessage: 'Choose one of the options to continue.',
          selectedMessage: 'Chosen.',
        ),
      );
    }

    testWidgets('shows the pending line until a value is selected', (
      tester,
    ) async {
      await tester.pumpWidget(status(isSelected: false));

      expect(isShown(tester, 'Choose one of the options to continue.'), isTrue);
      expect(isShown(tester, 'Chosen.'), isFalse);
    });

    testWidgets('shows the done line once a value is selected', (tester) async {
      await tester.pumpWidget(status(isSelected: true));

      expect(
        isShown(tester, 'Choose one of the options to continue.'),
        isFalse,
      );
      expect(isShown(tester, 'Chosen.'), isTrue);
    });

    testWidgets('keeps its height when the status changes', (tester) async {
      await tester.pumpWidget(status(isSelected: false));
      final pending = tester.getSize(find.byType(CreationChoiceStatus));

      await tester.pumpWidget(status(isSelected: true));
      final done = tester.getSize(find.byType(CreationChoiceStatus));

      expect(done, pending);
      // The long pending message wraps, so the short one gets its height.
      expect(
        done.height,
        greaterThan(tester.getSize(find.text('Chosen.')).height),
      );
    });
  });
}
