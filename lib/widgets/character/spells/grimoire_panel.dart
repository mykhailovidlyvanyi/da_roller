//lib/widgets/character/spells/grimoire_panel.dart

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/area_pick_request.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/spells/cast_test_results.dart';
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
// Of the targets it knows only the caster and, for the spells that are cast
// nowhere else, those they reach on the battle map, see
// SpellCasting.isCastInGrimoire. Over the map the cast of a spell with an area
// goes on to the picking there. What another spell cast here does to others is
// left to the players and the GM.
class GrimoirePanel extends StatefulWidget {
  static const double _margin = 16;

  final List<Spell> spells;

  // The spell shown first, or null to show the first spell of the list.
  final String? initialSpellId;

  final SpellCasting casting;
  final VoidCallback onClose;

  // See SpellCastButtons.onPickArea. Null when the grimoire is not over the map.
  final AreaPickStarter? onPickArea;

  const GrimoirePanel({
    super.key,
    required this.spells,
    this.initialSpellId,
    required this.casting,
    required this.onClose,
    this.onPickArea,
  });

  @override
  State<GrimoirePanel> createState() => _GrimoirePanelState();
}

class _GrimoirePanelState extends State<GrimoirePanel> {
  late String? _viewedSpellId =
      widget.initialSpellId ?? widget.spells.firstOrNull?.id;

  // The targets picked for the viewed spell, in order: more than one only for a
  // spell with PickedTargets.
  List<RollTarget> _targets = const [];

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
                  setState(() {
                    _viewedSpellId = spellId;
                    _targets = const [];
                  });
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
    final isMultiple = spell.area is PickedTargets;
    final casting = isMultiple
        ? widget.casting.withTargets(spell, _targets.length)
        : widget.casting;
    final l10n = context.l10n;
    final targets = casting.isPickedInGrimoire(spell)
        ? casting.targetsInReach(spell)
        : const <RollTarget>[];
    // They may have moved away or left the map since they were picked.
    final gone = _targets.where((target) => !targets.contains(target));
    final targetNote = gone.isEmpty
        ? null
        : l10n.spellCastTargetGone(
            [for (final target in gone) target.name].join(', '),
          );
    final note = targetNote ?? spellCastNote(l10n, casting, spell);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        // The picked targets pay for the steps themselves.
        //
        // TODO: Rework the picking of several targets here. Hallucination over the
        // battle map shows two ways at once: this stepper, which only changes the
        // cost, and the names below, which do pick the targets. The first pick
        // hides the stepper and moves the rest up, so the next tap may land on the
        // cast button. Show the stepper only when there is nobody to pick by name.
        if (spell.scaling != null &&
            !(spell.isPaidPerTarget &&
                (_targets.isNotEmpty ||
                    widget.onPickArea != null &&
                        spell.isPickedOnMap &&
                        !casting.isPickedInGrimoire(spell))))
          SpellPowerStepper(
            spell: spell,
            casting: casting,
            keyPrefix: 'grimoire',
            alignment: MainAxisAlignment.start,
          ),
        if (targets.isNotEmpty || _targets.isNotEmpty)
          _buildTargets(l10n, {
            ...targets,
            ..._targets,
          }, max: isMultiple ? casting.maxTargetsOf(spell) : null),
        SpellCastButtons(
          spell: spell,
          casting: casting,
          keyPrefix: 'grimoire',
          style: SpellCastButtonStyle.labelled,
          target: isMultiple ? null : _targets.firstOrNull,
          secondaryTargets: isMultiple ? _targets : const [],
          targetNote: targetNote,
          onPickArea: widget.onPickArea,
        ),
        if (CastTestResults.of(spell, casting) case final tests?)
          CastTestResults(
            spell: spell,
            tests: tests,
            keyPrefix: 'grimoire-cast-results',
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

  // A tap picks the target of the cast, or one more of up to [max] of them, and
  // one more tap takes it back.
  Widget _buildTargets(
    AppLocalizations l10n,
    Set<RollTarget> targets, {
    required int? max,
  }) {
    void pick(RollTarget target, bool isPicked) => setState(() {
      _targets = [
        if (max != null || !isPicked)
          for (final picked in _targets)
            if (picked != target) picked,
        if (isPicked) target,
      ];
    });

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          max == null
              ? '${l10n.spellCastTarget}:'
              : '${l10n.spellSecondaryTargets(_targets.length)}:',
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        for (final target in targets)
          ChoiceChip(
            key: ValueKey('grimoire-target-${target.tokenId}'),
            label: Text(target.name),
            selected: _targets.contains(target),
            showCheckmark: false,
            selectedColor: AppColors.surface,
            backgroundColor: AppColors.background,
            side: BorderSide(
              color: _targets.contains(target)
                  ? AppColors.selected
                  : AppColors.border,
            ),
            onSelected:
                max != null &&
                    _targets.length >= max &&
                    !_targets.contains(target)
                ? null
                : (isPicked) => pick(target, isPicked),
          ),
      ],
    );
  }
}
