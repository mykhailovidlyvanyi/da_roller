//lib/widgets/common/borrowed_focus.dart

import 'package:material_ui/material_ui.dart';

// Keeps the focus out of [child] while [excluding], as ExcludeFocus does, and
// then puts it back where it was, unless the user has moved it on. So Escape
// closes what it closed before.
class BorrowedFocus extends StatefulWidget {
  final bool excluding;
  final Widget child;

  const BorrowedFocus({
    super.key,
    required this.excluding,
    required this.child,
  });

  @override
  State<BorrowedFocus> createState() => _BorrowedFocusState();
}

class _BorrowedFocusState extends State<BorrowedFocus> {
  final _node = FocusNode(
    debugLabel: 'BorrowedFocus',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // What had the focus and the scopes around it in [child], nearest first. What
  // had it may be gone or disabled by the time it goes back.
  List<FocusNode> _before = const [];

  @override
  void didUpdateWidget(covariant BorrowedFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.excluding == oldWidget.excluding) return;

    if (widget.excluding) {
      final focused = _node.hasFocus ? primaryFocus : null;
      _before = [
        if (focused != null) ...[
          focused,
          ...focused.ancestors
              .takeWhile((node) => node != _node)
              .whereType<FocusScopeNode>(),
        ],
      ];
      // Or it would go to what had it before, which another BorrowedFocus may
      // be about to exclude in this very frame.
      if (focused != null) _node.unfocus();
    } else {
      // Only then can what is in [child] take the focus again.
      final last = primaryFocus;
      WidgetsBinding.instance.addPostFrameCallback((_) => _giveBack(last));
    }
  }

  // [last] had the focus when the excluding ended.
  void _giveBack(FocusNode? last) {
    if (!mounted || widget.excluding) return;

    final before = _before;
    _before = const [];

    // The user has moved the focus on, unless it is on nothing but the screen
    // or on something that closes now.
    final isFree =
        last == null || !last.canRequestFocus || last.context?.mounted != true;
    if (!isFree && !_node.ancestors.contains(last)) return;

    for (final node in before) {
      if (node.context?.mounted != true || !node.canRequestFocus) continue;
      node.requestFocus();
      break;
    }
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    includeSemantics: false,
    canRequestFocus: false,
    skipTraversal: true,
    descendantsAreFocusable: !widget.excluding,
    child: widget.child,
  );
}
