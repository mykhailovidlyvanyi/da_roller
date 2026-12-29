//lib/widgets/battle_map/turn_dialogs.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/theme/app_colors.dart';

const rewindTurnIcon = Icons.replay;

// Ends the turn. It asks first when something would be lost with it, the same
// question whatever it is, see TurnEnd.
void endTurn(BuildContext context, TurnEnd turn) {
  final l10n = context.l10n;
  // The dice may roll on while the screen changes.
  final navigator = Navigator.of(context);

  turn.ask(
    confirm: () async =>
        navigator.mounted &&
        await confirmAction(
          navigator.context,
          title: l10n.endTurn,
          question: l10n.endTurnQuestion,
          confirmKey: 'end-turn-confirm',
        ),
    onFailed: failureTeller(context, l10n.endTurnFailed),
  );
}

// Asks whether to take back all that was done in the turn, and does it.
Future<void> rewindTurn(BuildContext context, TurnRewind rewind) async {
  final l10n = context.l10n;
  final onFailed = failureTeller(context, l10n.rewindTurnFailed);
  final isConfirmed = await confirmAction(
    context,
    title: l10n.rewindTurn,
    question: l10n.rewindTurnQuestion,
    confirmKey: 'rewind-turn-confirm',
  );
  if (isConfirmed) rewind.ask(onFailed);
}

// Why the button is blocked.
String turnBlockText(AppLocalizations l10n, TurnBlock block) => switch (block) {
  OtherTurnBlock(currentName: final name?) => l10n.turnOfOther(name),
  OtherTurnBlock() => l10n.turnOfNobody,
  StartUnknownBlock() => l10n.turnStartUnknown,
  AwaitedBlock() => l10n.turnChangeAwaited,
};

// [title] names the button that does it too, unless [confirmLabel] does.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String question,
  String? confirmLabel,
  required String confirmKey,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(title),
      content: Text(question),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: ValueKey(confirmKey),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel ?? title),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}

// Shows [text] when it is called, which may be after [context] is gone.
VoidCallback failureTeller(BuildContext context, String text) {
  final messenger = ScaffoldMessenger.of(context);

  return () {
    if (!messenger.mounted) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  };
}
