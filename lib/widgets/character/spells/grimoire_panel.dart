//lib/widgets/character/spells/grimoire_panel.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/spells/spell_cast_buttons.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';
import 'package:da_roller/widgets/character/spells/spell_list_details.dart';
import 'package:da_roller/widgets/character/spells/spell_numbers.dart';
import 'package:da_roller/widgets/character/spells/spell_power_stepper.dart';

// The grimoire of the character over the dimmed sheet: the spells they know
// on the left, each under the spell it needs and all unfolded, with a search
// above them, and the viewed one on the right with its full description and
// the buttons that cast it.
//
// It is a part of the sheet and not a dialog, so the dice panel stays above it
// and the rolls made here are in sight. It stays open after them. The close
// button, a tap beside it and Escape close it.
//
// It knows no target, over the battle map too: what a spell cast here does to
// others is left to the players and the GM.
class GrimoirePanel extends StatefulWidget {
  static const double _margin = 16;

  final List<Spell> spells;

  // The spell shown first, or null to show the first spell of the list.
  final String? initialSpellId;

  final SpellCasting casting;
  final VoidCallback onClose;

  const GrimoirePanel({
    super.key,
    required this.spells,
    this.initialSpellId,
    required this.casting,
    required this.onClose,
  });

  @override
  State<GrimoirePanel> createState() => _GrimoirePanelState();
}

class _GrimoirePanelState extends State<GrimoirePanel> {
  late String? _viewedSpellId =
      widget.initialSpellId ?? widget.spells.firstOrNull?.id;

  // Holds the focus while the grimoire is open, so Escape reaches it.
  final _focusScope = FocusScopeNode(debugLabel: 'Grimoire');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusScope.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusScope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
      },
      child: FocusScope(
        node: _focusScope,
        child: Stack(
          children: [
            Positioned.fill(
              child: ModalBarrier(
                color: AppColors.scrim.withValues(alpha: 0.6),
                onDismiss: widget.onClose,
              ),
            ),
            // The battle map of the game master goes under the status bar.
            SafeArea(
              bottom: false,
              minimum: const EdgeInsets.all(GrimoirePanel._margin),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 960,
                    maxHeight: 680,
                  ),
                  child: _buildPanel(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context) {
    final l10n = context.l10n;

    return Material(
      key: const ValueKey('grimoire-panel'),
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.grimoire,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  key: const ValueKey('close-grimoire'),
                  onPressed: widget.onClose,
                  tooltip: l10n.close,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SpellListDetails(
                spells: widget.spells,
                viewedSpellId: _viewedSpellId,
                onViewSpell: (spellId) {
                  setState(() => _viewedSpellId = spellId);
                },
                actionBuilder: _buildCasting,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The power step and the buttons of the viewed spell.
  Widget _buildCasting(Spell spell) {
    final casting = widget.casting;
    final l10n = context.l10n;
    final note = spellCastNote(l10n, casting, spell);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (spell.scaling != null)
          SpellPowerStepper(
            spell: spell,
            casting: casting,
            keyPrefix: 'grimoire',
            alignment: MainAxisAlignment.start,
          ),
        SpellCastButtons(
          spell: spell,
          casting: casting,
          keyPrefix: 'grimoire',
          style: SpellCastButtonStyle.labelled,
        ),
        Text.rich(
          spellResistSpan(
            l10n,
            Localizations.localeOf(context).languageCode,
            casting,
            spell,
            noTest: l10n.spellNoResist,
          ),
          key: const ValueKey('grimoire-resist'),
        ),
        SpellNumberDetails(
          key: const ValueKey('grimoire-numbers'),
          spell: spell,
          casting: casting,
          style: const TextStyle(color: AppColors.secondary, fontSize: 13),
        ),
        if (note != null)
          Text(
            note,
            key: const ValueKey('grimoire-cast-note'),
            style: const TextStyle(color: AppColors.warning, fontSize: 12),
          ),
      ],
    );
  }
}
