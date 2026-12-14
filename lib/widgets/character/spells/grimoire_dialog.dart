//lib/widgets/character/spells/grimoire_dialog.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/widgets/character/spells/spell_list_details.dart';

// The grimoire of the character in a popup: the spells they know on the
// left, each under the spell it needs and all unfolded, and the full
// description of the viewed one on the right.
class GrimoireDialog extends StatefulWidget {
  final List<Spell> spells;

  // The spell shown first, or null to show the first spell of the list.
  final String? initialSpellId;

  const GrimoireDialog({super.key, required this.spells, this.initialSpellId});

  static Future<void> show(
    BuildContext context, {
    required List<Spell> spells,
    String? initialSpellId,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) =>
          GrimoireDialog(spells: spells, initialSpellId: initialSpellId),
    );
  }

  @override
  State<GrimoireDialog> createState() => _GrimoireDialogState();
}

class _GrimoireDialogState extends State<GrimoireDialog> {
  late String? _viewedSpellId = widget.initialSpellId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Dialog(
      key: const ValueKey('grimoire-dialog'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.grimoire,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SpellListDetails(
                  spells: widget.spells,
                  viewedSpellId: _viewedSpellId,
                  onViewSpell: (spellId) {
                    setState(() => _viewedSpellId = spellId);
                  },
                  actionBuilder: (_) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
