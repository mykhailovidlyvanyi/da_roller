//lib/widgets/battle_map/magical_effect_dialog.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

// A magical effect that comes from no spell, and what a test has to reach to take it
// off.
typedef MagicalEffect = ({String name, int resistance});

// Asks the game master for one.
class MagicalEffectDialog extends StatefulWidget {
  const MagicalEffectDialog({super.key});

  // Null when it was closed without one.
  static Future<MagicalEffect?> show(BuildContext context) =>
      showDialog(context: context, builder: (_) => const MagicalEffectDialog());

  @override
  State<MagicalEffectDialog> createState() => _MagicalEffectDialogState();
}

class _MagicalEffectDialogState extends State<MagicalEffectDialog> {
  final _name = TextEditingController();
  final _resistance = TextEditingController();

  // Null until both are filled in.
  MagicalEffect? get _effect {
    final name = _name.text.trim();
    final resistance = int.tryParse(_resistance.text);

    return name.isEmpty || resistance == null
        ? null
        : (name: name, resistance: resistance);
  }

  @override
  void dispose() {
    _name.dispose();
    _resistance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final effect = _effect;

    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(l10n.magicalEffectAdd),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const ValueKey('magical-effect-name'),
            controller: _name,
            autofocus: true,
            maxLength: 40,
            decoration: InputDecoration(labelText: l10n.magicalEffectName),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            key: const ValueKey('magical-effect-resistance'),
            controller: _resistance,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            decoration: InputDecoration(
              labelText: l10n.magicalEffectResistance,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const ValueKey('magical-effect-add'),
          onPressed: effect == null
              ? null
              : () => Navigator.of(context).pop(effect),
          child: Text(l10n.magicalEffectConfirm),
        ),
      ],
    );
  }
}
