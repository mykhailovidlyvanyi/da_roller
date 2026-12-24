//lib/widgets/battle_map/initiative_total_dialog.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

// Asks the game master for the initiative of a token in place of the rolled one.
// Closes with the number, or with null.
class InitiativeTotalDialog extends StatefulWidget {
  final String name;
  final int total;

  const InitiativeTotalDialog({
    super.key,
    required this.name,
    required this.total,
  });

  @override
  State<InitiativeTotalDialog> createState() => _InitiativeTotalDialogState();
}

class _InitiativeTotalDialogState extends State<InitiativeTotalDialog> {
  late final _text = TextEditingController(text: '${widget.total}')
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: '${widget.total}'.length,
    );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final total = int.tryParse(_text.text);
    if (total != null) Navigator.pop(context, total);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(widget.name),
      content: TextField(
        key: const ValueKey('initiative-total'),
        controller: _text,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.initiativeSetTotal),
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^-?\d{0,2}')),
        ],
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('initiative-total-save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
