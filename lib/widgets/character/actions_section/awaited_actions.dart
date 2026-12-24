//lib/widgets/character/actions_section/awaited_actions.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

// An attack or a cast that waits for another player. [onCancel] is null when it
// cannot be taken back any more.
typedef AwaitedAction = ({String id, String text, VoidCallback? onCancel});

// What the hero waits for, each with a button to take it back. An answer mostly
// comes at once, so a line shows only when it takes longer.
class AwaitedActions extends StatefulWidget {
  static const delay = Duration(seconds: 1);

  final List<AwaitedAction> actions;
  final CrossAxisAlignment alignment;

  const AwaitedActions({
    super.key,
    required this.actions,
    this.alignment = CrossAxisAlignment.start,
  });

  @override
  State<AwaitedActions> createState() => _AwaitedActionsState();
}

class _AwaitedActionsState extends State<AwaitedActions> {
  // By the ids of the actions. One that is not active any more is late.
  final Map<String, Timer> _timers = {};

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(covariant AwaitedActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  void _follow() {
    final ids = {for (final action in widget.actions) action.id};
    _timers.removeWhere((id, timer) {
      if (ids.contains(id)) return false;

      timer.cancel();
      return true;
    });
    for (final id in ids) {
      _timers[id] ??= Timer(AwaitedActions.delay, () => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.alignment,
      children: [
        for (final action in widget.actions)
          if (_timers[action.id]?.isActive == false)
            Wrap(
              key: ValueKey('awaited-${action.id}'),
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                const Icon(
                  Icons.hourglass_empty,
                  size: 16,
                  color: AppColors.warning,
                ),
                Text(
                  action.text,
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 13,
                  ),
                ),
                if (action.onCancel case final onCancel?)
                  Tooltip(
                    message: l10n.cancelAwaitedTooltip,
                    child: TextButton(
                      key: ValueKey('cancel-awaited-${action.id}'),
                      onPressed: onCancel,
                      child: Text(l10n.cancelAwaited),
                    ),
                  ),
              ],
            ),
      ],
    );
  }
}
