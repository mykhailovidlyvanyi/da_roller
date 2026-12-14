import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/common/contained_scroll.dart';

void main() {
  const innerKey = Key('inner');
  const withinGesture = Duration(milliseconds: 16);
  const afterPause = Duration(milliseconds: 500);

  late Duration time;

  setUp(() => time = Duration.zero);

  // A page scroll with a 100 px tall block inside, near its top.
  Future<ScrollController> pumpPage(
    WidgetTester tester, {
    required Widget inner,
  }) async {
    final pageController = ScrollController();
    addTearDown(pageController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: pageController,
            child: Column(
              children: [
                const SizedBox(height: 50),
                SizedBox(
                  key: innerKey,
                  height: 100,
                  child: ContainedScroll(child: inner),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    return pageController;
  }

  // Sends one wheel event over the block, `after` the previous one.
  Future<void> wheel(
    WidgetTester tester,
    double dy, {
    Duration after = withinGesture,
  }) async {
    time += after;
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    final center = tester.getCenter(find.byKey(innerKey));
    await tester.sendEventToBinding(pointer.hover(center, timeStamp: time));
    await tester.sendEventToBinding(
      pointer.scroll(Offset(0, dy), timeStamp: time),
    );
    await tester.pump();
  }

  Future<ScrollController> pumpTallBlock(
    WidgetTester tester,
    ScrollController innerController,
  ) {
    return pumpPage(
      tester,
      inner: ListView(
        controller: innerController,
        children: [for (var i = 0; i < 10; i++) const SizedBox(height: 40)],
      ),
    );
  }

  testWidgets('a gesture that reaches the end of the block stays in it', (
    tester,
  ) async {
    final innerController = ScrollController();
    addTearDown(innerController.dispose);
    final pageController = await pumpTallBlock(tester, innerController);

    await wheel(tester, 250);
    await wheel(tester, 250);
    await wheel(tester, 250);

    expect(innerController.offset, 300);
    expect(pageController.offset, 0);
  });

  testWidgets('a new gesture at the end of the block scrolls the page', (
    tester,
  ) async {
    final innerController = ScrollController();
    addTearDown(innerController.dispose);
    final pageController = await pumpTallBlock(tester, innerController);

    await wheel(tester, 400);
    await wheel(tester, 20, after: afterPause);
    await wheel(tester, 10);

    expect(innerController.offset, 300);
    expect(pageController.offset, 30);
  });

  testWidgets('a new gesture back from the end scrolls the block', (
    tester,
  ) async {
    final innerController = ScrollController();
    addTearDown(innerController.dispose);
    final pageController = await pumpTallBlock(tester, innerController);

    await wheel(tester, 400);
    await wheel(tester, -100, after: afterPause);

    expect(innerController.offset, 200);
    expect(pageController.offset, 0);
  });

  testWidgets('wheel over a block that fits scrolls the page', (tester) async {
    final pageController = await pumpPage(
      tester,
      inner: ListView(children: const [SizedBox(height: 40)]),
    );

    await wheel(tester, 200);

    expect(pageController.offset, 200);
  });

  testWidgets('vertical wheel over a horizontal block scrolls the page', (
    tester,
  ) async {
    final innerController = ScrollController();
    addTearDown(innerController.dispose);
    final pageController = await pumpPage(
      tester,
      inner: SingleChildScrollView(
        controller: innerController,
        scrollDirection: Axis.horizontal,
        child: const SizedBox(width: 5000, height: 100),
      ),
    );

    await wheel(tester, 200);

    expect(innerController.offset, 0);
    expect(pageController.offset, 200);
  });
}
