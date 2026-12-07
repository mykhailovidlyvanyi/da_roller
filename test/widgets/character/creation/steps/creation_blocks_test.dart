//test/widgets/character/creation/steps/creation_blocks_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/character/creation/steps/creation_blocks.dart';

void main() {
  Widget wrap(Widget child, {double width = 600}) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }

  group('CreationBlockCard', () {
    testWidgets('shows the title above its content', (tester) async {
      await tester.pumpWidget(
        wrap(
          const CreationBlockCard(title: 'Title', children: [Text('Content')]),
        ),
      );

      expect(
        tester.getRect(find.text('Title')).bottom,
        lessThan(tester.getRect(find.text('Content')).top),
      );
      expect(tester.widget<Card>(find.byType(Card)).margin, EdgeInsets.zero);
    });
  });

  group('CreationBlockPair', () {
    const first = SizedBox(key: Key('first'), height: 20);
    const second = SizedBox(key: Key('second'), height: 40);

    testWidgets('shows two blocks side by side at the same height', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const CreationBlockPair(first: first, second: second)),
      );

      final left = tester.getRect(find.byKey(const Key('first')));
      final right = tester.getRect(find.byKey(const Key('second')));

      expect(left.top, right.top);
      expect(left.height, right.height);
      expect(left.width, right.width);
      expect(left.right, lessThan(right.left));
    });

    testWidgets('stacks the blocks on narrow widths', (tester) async {
      await tester.pumpWidget(
        wrap(const CreationBlockPair(first: first, second: second), width: 400),
      );

      final top = tester.getRect(find.byKey(const Key('first')));
      final bottom = tester.getRect(find.byKey(const Key('second')));

      expect(bottom.top, top.bottom + CreationBlockPair.spacing);
      expect(top.width, 400);
      expect(bottom.width, 400);
    });

    testWidgets('gives a single block the full width', (tester) async {
      await tester.pumpWidget(wrap(const CreationBlockPair(second: second)));

      expect(tester.getSize(find.byKey(const Key('second'))).width, 600);
    });

    testWidgets('shows nothing without blocks', (tester) async {
      await tester.pumpWidget(wrap(const CreationBlockPair()));

      expect(tester.getSize(find.byType(CreationBlockPair)).height, 0);
    });
  });

  group('CreationBlockRow', () {
    const blocks = [
      SizedBox(key: Key('a'), height: 20),
      null,
      SizedBox(key: Key('b'), height: 30),
      SizedBox(key: Key('c'), height: 40),
    ];

    testWidgets('shows the given blocks in equal columns of one height', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const CreationBlockRow(blocks: blocks), width: 800),
      );

      final a = tester.getRect(find.byKey(const Key('a')));
      final b = tester.getRect(find.byKey(const Key('b')));
      final c = tester.getRect(find.byKey(const Key('c')));

      for (final rect in [b, c]) {
        expect(rect.top, a.top);
        expect(rect.height, a.height);
        expect(rect.width, moreOrLessEquals(a.width));
      }
      expect(a.right + CreationBlockRow.spacing, moreOrLessEquals(b.left));
      expect(b.right + CreationBlockRow.spacing, moreOrLessEquals(c.left));
    });

    testWidgets('stacks the blocks without room for every column', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const CreationBlockRow(blocks: blocks), width: 600),
      );

      final a = tester.getRect(find.byKey(const Key('a')));
      final b = tester.getRect(find.byKey(const Key('b')));
      final c = tester.getRect(find.byKey(const Key('c')));

      expect(b.top, a.bottom + CreationBlockRow.spacing);
      expect(c.top, b.bottom + CreationBlockRow.spacing);
      expect(a.width, 600);
    });
  });
}
