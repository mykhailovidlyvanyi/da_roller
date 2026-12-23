//lib/widgets/table/game_table_dialog.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/theme/app_colors.dart';

// Joining a table and who sits at it. While away it asks for the keys of
// the group and the PIN of the table; once seated it shows everyone at the
// table, this player included.
class GameTableDialog extends StatefulWidget {
  final GameTableController controller;
  final String characterName;

  // Whether they come to it as the game master.
  final bool isGameMaster;

  const GameTableDialog({
    super.key,
    required this.controller,
    required this.characterName,
    this.isGameMaster = false,
  });

  static Future<void> show(
    BuildContext context, {
    required GameTableController controller,
    required String characterName,
    bool isGameMaster = false,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => GameTableDialog(
        controller: controller,
        characterName: characterName,
        isGameMaster: isGameMaster,
      ),
    );
  }

  @override
  State<GameTableDialog> createState() => _GameTableDialogState();
}

class _GameTableDialogState extends State<GameTableDialog> {
  late final TextEditingController _keysField;
  final _pinField = TextEditingController();

  String? _error;

  GameTableController get _table => widget.controller;

  @override
  void initState() {
    super.initState();

    final keys = _table.keys;
    _keysField = TextEditingController(
      text: keys == null ? '' : '${keys.publishKey} ${keys.subscribeKey}',
    );
  }

  @override
  void dispose() {
    _keysField.dispose();
    _pinField.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final l10n = context.l10n;
    final keysText = _keysField.text;

    if (PubNubKeys.containsSecretKey(keysText)) {
      setState(() => _error = l10n.tableSecretKeyRejected);
      return;
    }

    final keys = PubNubKeys.parse(keysText);
    if (keys == null) {
      setState(() => _error = l10n.tableKeysNotFound);
      return;
    }

    final pin = GameTableController.normalizePin(_pinField.text);
    if (pin == null) {
      setState(() => _error = l10n.tablePinInvalid);
      return;
    }

    setState(() => _error = null);

    try {
      await _table.join(
        keys: keys,
        pin: pin,
        name: widget.characterName,
        isGameMaster: widget.isGameMaster,
      );
    } on GameTableException catch (error) {
      if (!mounted) return;
      setState(() => _error = l10n.tableJoinFailed(error.details));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _table,
      builder: (context, _) =>
          _table.isSeated ? _buildSeated(context) : _buildJoinForm(context),
    );
  }

  Widget _buildJoinForm(BuildContext context) {
    final l10n = context.l10n;
    final isJoining = _table.status == GameTableStatus.joining;

    return AlertDialog(
      title: Text(l10n.joinTable),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _keysField,
              enabled: !isJoining,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.tableKeysLabel,
                helperText: l10n.tableKeysHint,
                helperMaxLines: 3,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pinField,
              enabled: !isJoining,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: l10n.tablePinLabel),
              onSubmitted: (_) => _join(),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 16),
              Text(error, style: const TextStyle(color: AppColors.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isJoining ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: isJoining ? null : _join,
          child: isJoining
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.tableJoin),
        ),
      ],
    );
  }

  Widget _buildSeated(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.tableJoined(_table.pin ?? ''))),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.tablePlayers,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final player in _table.players) _buildPlayer(player),
                ],
              ),
            ),
            if (!_table.isListed) ...[
              const SizedBox(height: 8),
              Text(
                l10n.tablePlayersUnknown,
                style: const TextStyle(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _table.leave,
          child: Text(
            l10n.tableLeave,
            style: const TextStyle(color: AppColors.error),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }

  Widget _buildPlayer(TablePlayer player) {
    final l10n = context.l10n;
    final isMe = player.playerId == _table.playerId;
    final name = player.name.isEmpty ? l10n.unnamedCharacter : player.name;

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.person,
        color: isMe ? AppColors.foreground : AppColors.otherPlayer,
      ),
      title: Text(isMe ? '$name (${l10n.tableYou})' : name),
      subtitle: player.isGameMaster ? Text(l10n.tableGameMaster) : null,
    );
  }
}
