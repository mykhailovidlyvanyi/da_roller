//lib/widgets/character/attributes/compact_attributes_panel.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/widgets/character/attributes/attribute_rolls.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';
import 'package:da_roller/widgets/common/pulsing_highlight.dart';

// The attributes column folded to the side: the short name and the value of
// every attribute. A tap on a value rolls the attribute; the focus letter
// opens the focuses of the attribute, and a tap on one rolls the focus test.
// What a test against the hero asks them to roll pulses: the value of an
// attribute rolled alone, or the focus letter and the focus in its menu.
class CompactAttributesPanel extends StatefulWidget {
  // Width of the panel, without the gap after it.
  static const double width = 92;

  final List<CharacterAttribute> attributes;
  final ValueChanged<DiceRoll> onRoll;

  // Whether taps roll: a dying character cannot.
  final bool canRoll;

  /// Armour penalty taken off Dexterity tests (see ArmorPenaltyService).
  final int dexterityPenalty;

  /// What the effects of actions add to every test. Only shown here.
  final List<RollEffect> testEffects;

  // Unfolds the full attributes column. Null hides the arrow, as on the
  // battle map, which has no column to unfold.
  final VoidCallback? onUnfold;

  // Room after the last attribute. On the sheet the dice panel covers its
  // bottom; the battle map ends above that panel and needs none.
  final double bottomPadding;

  // What the tests against the hero ask them to roll.
  final TestHighlight testHighlight;

  const CompactAttributesPanel({
    super.key,
    required this.attributes,
    required this.onRoll,
    this.onUnfold,
    this.bottomPadding = 180,
    this.canRoll = true,
    this.dexterityPenalty = 0,
    this.testEffects = const [],
    this.testHighlight = TestHighlight.none,
  });

  @override
  State<CompactAttributesPanel> createState() => _CompactAttributesPanelState();
}

class _CompactAttributesPanelState extends State<CompactAttributesPanel> {
  // Attribute just rolled, highlighted as on the full cards.
  String? _rollingName;
  Timer? _rollTimer;

  @override
  void dispose() {
    _rollTimer?.cancel();
    super.dispose();
  }

  void _roll(CharacterAttribute attribute, DiceRoll roll) {
    _rollTimer?.cancel();
    setState(() => _rollingName = attribute.name);

    widget.onRoll(roll);

    _rollTimer = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() => _rollingName = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onUnfold = widget.onUnfold;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 0, 12),
      child: Column(
        children: [
          if (onUnfold != null) ...[
            IconButton(
              onPressed: onUnfold,
              tooltip: l10n.expand,
              icon: const Icon(
                Icons.keyboard_arrow_right,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.only(bottom: widget.bottomPadding),
              itemCount: widget.attributes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _buildAttribute(context, widget.attributes[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttribute(BuildContext context, CharacterAttribute attribute) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isRolling = _rollingName == attribute.name;
    final penalty = attribute.name == 'DEXTERITY' ? widget.dexterityPenalty : 0;
    final change = testChange(
      l10n,
      penalty: penalty,
      effects: widget.testEffects,
    );

    return AnimatedContainer(
      key: ValueKey('compact-attribute-${attribute.name}'),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: isRolling ? AppColors.rollingSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isRolling ? AppColors.rolling : AppColors.hairline,
          width: isRolling ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            getAttributeShortName(attribute.name, languageCode).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          // Scales down rather than overflow when a two-digit value, the
          // armour penalty and the focus letter meet.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PulsingHighlight(
                  key: ValueKey('compact-highlight-value-${attribute.name}'),
                  isOn: widget.testHighlight.lightsValueOf(attribute),
                  child: MouseRegion(
                    cursor: widget.canRoll
                        ? SystemMouseCursors.click
                        : MouseCursor.defer,
                    child: GestureDetector(
                      key: ValueKey('compact-value-${attribute.name}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.canRoll
                          ? () => _roll(
                              attribute,
                              attributeRoll(attribute, l10n, penalty: penalty),
                            )
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                          '${attribute.value}',
                          style: const TextStyle(
                            color: AppColors.foreground,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (change != null)
                  Tooltip(
                    message: change.tooltip,
                    child: Padding(
                      key: ValueKey('compact-penalty-${attribute.name}'),
                      padding: const EdgeInsets.only(top: 6, right: 2),
                      child: Text(
                        formatSignedModifier(change.total),
                        style: TextStyle(
                          color: AppColors.ofChange(change.total),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                if (attribute.focuses.isNotEmpty)
                  _buildFocusMenu(context, attribute, languageCode, penalty),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // The small focus letter beside the value. It opens the focuses of the
  // attribute; picking one rolls the focus test.
  Widget _buildFocusMenu(
    BuildContext context,
    CharacterAttribute attribute,
    String languageCode,
    int penalty,
  ) {
    final l10n = context.l10n;

    return PopupMenuButton<CharacterFocusAssignment>(
      key: ValueKey('compact-focus-${attribute.name}'),
      tooltip: l10n.rollFocusTooltip,
      enabled: widget.canRoll,
      color: AppColors.surfaceRaised,
      padding: EdgeInsets.zero,
      onSelected: (focus) =>
          _roll(attribute, focusRoll(attribute, focus, l10n, penalty: penalty)),
      itemBuilder: (context) => [
        for (final focus in attribute.focuses)
          PopupMenuItem<CharacterFocusAssignment>(
            value: focus,
            child: PulsingHighlight(
              key: ValueKey('compact-highlight-focus-item-${focus.focusId}'),
              isOn: widget.testHighlight.lightsFocusOf(focus.focusId),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      getCharacterFocusName(focus.focusId, languageCode),
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '+${focus.bonus}',
                    style: const TextStyle(
                      color: AppColors.faint,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
      child: PulsingHighlight(
        key: ValueKey('compact-highlight-focus-${attribute.name}'),
        isOn: widget.testHighlight.lightsFocusLetterOf(attribute),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 2, 4, 6),
          child: Text(
            l10n.focusLetter,
            style: TextStyle(
              color: widget.canRoll ? AppColors.action : AppColors.disabled,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
