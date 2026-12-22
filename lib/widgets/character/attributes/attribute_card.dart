//lib/widgets/character/attributes/attribute_card.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/common/pulsing_highlight.dart';
import 'package:da_roller/widgets/character/attributes/attribute_animation_controller.dart';
import 'package:da_roller/widgets/character/attributes/attribute_rolls.dart';
import 'package:da_roller/widgets/character/attributes/attribute_value_dialog.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';

class AttributeCard extends StatefulWidget {
  final CharacterAttribute attribute;
  final ValueChanged<CharacterAttribute> onChanged;
  final ValueChanged<DiceRoll> onRoll;
  final bool readOnly;

  /// Whether taps roll attribute and focus tests.
  final bool canRoll;
  final AttributeAnimationController? animationController;

  // Used to hide focuses the character cannot take.
  final CharacterInfo? info;

  /// Taken off the attribute in its tests and focus tests: the armour
  /// penalty to Dexterity. Shown next to the value.
  final int rollPenalty;

  /// What the effects of actions add to every test. Only shown here.
  final List<RollEffect> testEffects;

  // What the tests against the hero ask them to roll.
  final TestHighlight testHighlight;

  const AttributeCard({
    super.key,
    required this.attribute,
    required this.onChanged,
    required this.onRoll,
    this.readOnly = false,
    this.canRoll = true,
    this.animationController,
    this.info,
    this.rollPenalty = 0,
    this.testEffects = const [],
    this.testHighlight = TestHighlight.none,
  });

  @override
  State<AttributeCard> createState() => _AttributeCardState();
}

class _AttributeCardState extends State<AttributeCard> {
  AttributeAnimationController? _animationController;

  int _lastAnimationId = 0;
  int _lastResetVersion = 0;

  bool _isRolling = false;

  Timer? _rollTimer;

  Timer? _valueRemovalTimer;
  Timer? _valueAdditionTimer;

  Timer? _focusRemovalTimer;
  Timer? _focusAdditionTimer;

  int? _displayedValueOverride;

  bool _isValueAdded = false;
  bool _isValueRemoving = false;
  bool _isValueRemovalFlashOn = true;

  // Focus under the mouse cursor, shown as ready to roll.
  String? _hoveredFocusKey;

  Set<String> _addedFocusKeys = {};
  List<CharacterFocusAssignment> _removedFocuses = [];

  // Focuses whose improvement was taken back: they stay, flashing red.
  Set<String> _unimprovedFocusKeys = {};
  bool _isFocusRemovalFlashOn = true;

  @override
  void initState() {
    super.initState();
    _subscribeToAnimationController(widget.animationController);
  }

  @override
  void dispose() {
    _unsubscribeFromAnimationController();

    _rollTimer?.cancel();
    _valueRemovalTimer?.cancel();
    _valueAdditionTimer?.cancel();
    _focusRemovalTimer?.cancel();
    _focusAdditionTimer?.cancel();

    super.dispose();
  }

  // Animation controller

  void _subscribeToAnimationController(
    AttributeAnimationController? controller,
  ) {
    _animationController = controller;

    if (controller == null) return;

    _lastResetVersion = controller.resetVersion;
    controller.addListener(_handleAnimationControllerUpdate);
  }

  void _unsubscribeFromAnimationController() {
    _animationController?.removeListener(_handleAnimationControllerUpdate);
    _animationController = null;
  }

  void _handleAnimationControllerUpdate() {
    if (!mounted) return;

    final controller = _animationController;
    if (controller == null) return;

    if (_lastResetVersion != controller.resetVersion) {
      _lastResetVersion = controller.resetVersion;
      _lastAnimationId = 0;

      setState(_clearAnimations);
      return;
    }

    final animation = controller.animationFor(widget.attribute.name);

    if (animation == null || animation.id == _lastAnimationId) {
      return;
    }

    _lastAnimationId = animation.id;

    setState(() {
      if (animation.valueAdded) {
        _valueRemovalTimer?.cancel();

        _displayedValueOverride = null;
        _isValueRemoving = false;
        _isValueRemovalFlashOn = true;
        _isValueAdded = true;

        _startValueAdditionAnimation();
      }

      if (animation.hasValueRemoval) {
        _valueAdditionTimer?.cancel();

        _isValueAdded = false;
        _displayedValueOverride = animation.removedValue;
        _isValueRemoving = true;

        _startValueRemovalAnimation();
      }

      // One change can add and remove focuses at once, for example when a
      // focus is swapped for another of the same attribute. Each animation
      // clears the other only when the change does not trigger both.
      // An improved focus shows as added, a taken back improvement as
      // removed.
      final addsFocus = animation.hasFocusAddition;
      final removesFocus = animation.hasFocusRemoval;

      if (addsFocus) {
        if (!removesFocus) {
          _focusRemovalTimer?.cancel();

          _removedFocuses = [];
          _unimprovedFocusKeys = {};
          _isFocusRemovalFlashOn = true;
        }

        _addedFocusKeys = {
          ...animation.addedFocusKeys,
          ...animation.improvedFocusKeys,
        };

        _startFocusAdditionAnimation();
      }

      if (removesFocus) {
        if (!addsFocus) {
          _focusAdditionTimer?.cancel();

          _addedFocusKeys = {};
        }

        _removedFocuses = animation.removedFocuses;
        _unimprovedFocusKeys = animation.unimprovedFocusKeys;

        _startFocusRemovalAnimation();
      }
    });
  }

  // Dice roll

  void _rollAttribute() {
    _roll(
      attributeRoll(
        widget.attribute,
        context.l10n,
        penalty: widget.rollPenalty,
      ),
    );
  }

  void _rollFocus(CharacterFocusAssignment focus) {
    _roll(
      focusRoll(
        widget.attribute,
        focus,
        context.l10n,
        penalty: widget.rollPenalty,
      ),
    );
  }

  void _roll(DiceRoll roll) {
    _rollTimer?.cancel();

    setState(() {
      _isRolling = true;
    });

    widget.onRoll(roll);

    _rollTimer = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;

      setState(() {
        _isRolling = false;
      });
    });
  }

  // Attribute value editing

  Future<void> _editValue() async {
    final result = await showDialog<CharacterAttribute>(
      context: context,
      builder: (_) => AttributeValueDialog(attribute: widget.attribute),
    );

    if (!mounted || result == null) return;

    widget.onChanged(result);
  }

  // Animation helpers

  String _getFocusKey(CharacterFocusAssignment focus) {
    return 'focus:${focus.focusId}';
  }

  void _clearAnimations() {
    _valueRemovalTimer?.cancel();
    _valueAdditionTimer?.cancel();
    _focusRemovalTimer?.cancel();
    _focusAdditionTimer?.cancel();

    _displayedValueOverride = null;

    _isValueAdded = false;
    _isValueRemoving = false;
    _isValueRemovalFlashOn = true;

    _addedFocusKeys = {};
    _removedFocuses = [];
    _unimprovedFocusKeys = {};
    _isFocusRemovalFlashOn = true;
  }

  // Attribute value animations

  void _startValueRemovalAnimation() {
    _valueRemovalTimer?.cancel();

    _isValueRemovalFlashOn = true;

    var flashes = 0;

    _valueRemovalTimer = Timer.periodic(const Duration(milliseconds: 200), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      flashes++;

      if (flashes >= 6) {
        timer.cancel();

        setState(() {
          _displayedValueOverride = null;
          _isValueRemoving = false;
          _isValueRemovalFlashOn = true;
        });

        return;
      }

      setState(() {
        _isValueRemovalFlashOn = !_isValueRemovalFlashOn;
      });
    });
  }

  void _startValueAdditionAnimation() {
    _valueAdditionTimer?.cancel();

    _valueAdditionTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;

      setState(() {
        _isValueAdded = false;
      });
    });
  }

  // Focus animations

  void _startFocusRemovalAnimation() {
    _focusRemovalTimer?.cancel();

    _isFocusRemovalFlashOn = true;

    var flashes = 0;

    _focusRemovalTimer = Timer.periodic(const Duration(milliseconds: 200), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      flashes++;

      if (flashes >= 6) {
        timer.cancel();

        setState(() {
          _removedFocuses = [];
          _unimprovedFocusKeys = {};
          _isFocusRemovalFlashOn = true;
        });

        return;
      }

      setState(() {
        _isFocusRemovalFlashOn = !_isFocusRemovalFlashOn;
      });
    });
  }

  void _startFocusAdditionAnimation() {
    _focusAdditionTimer?.cancel();

    _focusAdditionTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;

      setState(() {
        _addedFocusKeys = {};
      });
    });
  }

  @override
  void didUpdateWidget(covariant AttributeCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animationController != widget.animationController) {
      _unsubscribeFromAnimationController();

      _lastAnimationId = 0;
      _lastResetVersion = 0;

      _clearAnimations();
      _subscribeToAnimationController(widget.animationController);
    }
  }

  // Focus editing

  Future<void> _editFocus() async {
    final currentFocuses = widget.attribute.focuses;

    final result = await showDialog<List<CharacterFocusAssignment>>(
      context: context,
      builder: (_) {
        return FocusPickerDialog(
          attributeName: widget.attribute.name,
          currentFocuses: currentFocuses,
          info: widget.info,
        );
      },
    );

    if (!mounted || result == null) return;

    widget.onChanged(widget.attribute.copyWith(focuses: result));
  }

  String _getFocusName(CharacterFocusAssignment assignment) {
    final languageCode = Localizations.localeOf(context).languageCode;

    for (final focus in focuses) {
      if (focus.id == assignment.focusId) {
        return getCharacterFocusName(focus.id, languageCode);
      }
    }

    return assignment.focusId;
  }

  Widget _buildFocusText(
    CharacterFocusAssignment focus, {
    bool isRemoved = false,
  }) {
    final focusKey = _getFocusKey(focus);

    final isAdded = _addedFocusKeys.contains(focusKey);
    final isHovered =
        !isRemoved &&
        !widget.readOnly &&
        widget.canRoll &&
        _hoveredFocusKey == focusKey;
    final isFlashing = isRemoved || _unimprovedFocusKeys.contains(focusKey);

    final color = isFlashing
        ? (_isFocusRemovalFlashOn ? AppColors.removed : AppColors.foreground)
        : isHovered
        ? AppColors.hover
        : isAdded
        ? AppColors.added
        : AppColors.foreground;

    final name = AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 100),
      style: TextStyle(color: color, fontSize: 10),
      child: Text(
        _getFocusName(focus),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );

    if (isRemoved) return name;

    final row = PulsingHighlight(
      key: ValueKey('attribute-highlight-focus-${focus.focusId}'),
      isOn: widget.testHighlight.lightsFocusOf(focus.focusId),
      child: Row(
        children: [
          Flexible(child: name),
          const SizedBox(width: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 100),
            style: TextStyle(
              color: isHovered
                  ? AppColors.hover
                  : isFlashing
                  ? color
                  : isAdded
                  ? AppColors.added
                  : AppColors.faint,
              fontSize: 10,
            ),
            child: Text('+${focus.bonus}'),
          ),
        ],
      ),
    );

    if (widget.readOnly || !widget.canRoll) return row;

    // A tap on a focus rolls a test of the attribute with the focus bonus.
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hoveredFocusKey = focusKey),
      onExit: (_) {
        if (_hoveredFocusKey != focusKey) return;

        setState(() => _hoveredFocusKey = null);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _rollFocus(focus),
        child: row,
      ),
    );
  }

  // Attribute value widget

  Widget _buildValue() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.readOnly || !widget.canRoll ? null : _rollAttribute,
      onDoubleTap: widget.readOnly ? null : _editValue,
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 100),
          style: TextStyle(
            color: _isValueRemoving
                ? (_isValueRemovalFlashOn
                      ? AppColors.removed
                      : AppColors.foreground)
                : _isValueAdded
                ? AppColors.added
                : AppColors.foreground,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              PulsingHighlight(
                key: ValueKey(
                  'attribute-highlight-value-${widget.attribute.name}',
                ),
                isOn: widget.testHighlight.lightsValueOf(widget.attribute),
                child: Text(
                  (_displayedValueOverride ?? widget.attribute.value)
                      .toString(),
                ),
              ),
              ?_buildTestChange(),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _buildTestChange() {
    final change = testChange(
      context.l10n,
      penalty: widget.rollPenalty,
      effects: widget.testEffects,
    );
    if (change == null) return null;

    return Tooltip(
      message: change.tooltip,
      child: Padding(
        key: const ValueKey('attribute_roll_penalty'),
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          formatSignedModifier(change.total),
          style: TextStyle(
            color: AppColors.ofChange(change.total),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Focus widget

  Widget _buildFocus() {
    final attributeFocuses = widget.attribute.focuses;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: widget.readOnly ? null : _editFocus,
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.focus.toUpperCase(),
              maxLines: 1,
              softWrap: false,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            if (attributeFocuses.isEmpty && _removedFocuses.isEmpty)
              Text(
                context.l10n.noFocusesYet,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.disabled, fontSize: 10),
              )
            else ...[
              ...attributeFocuses.map((focus) => _buildFocusText(focus)),
              ..._removedFocuses.map(
                (focus) => _buildFocusText(focus, isRemoved: true),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attribute = widget.attribute;
    final languageCode = Localizations.localeOf(context).languageCode;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _isRolling ? AppColors.rollingSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _isRolling ? AppColors.rolling : AppColors.hairline,
          width: _isRolling ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: Text(
              getAttributeName(attribute.name, languageCode).toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 2),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 150;

              if (isNarrow) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 30,
                      width: double.infinity,
                      child: _buildValue(),
                    ),
                    const Divider(
                      height: 8,
                      thickness: 1,
                      color: AppColors.hairline,
                    ),
                    SizedBox(width: double.infinity, child: _buildFocus()),
                  ],
                );
              }

              return ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 42),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: SizedBox(height: 42, child: _buildValue())),
                    Container(
                      width: 1,
                      height: 42,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: AppColors.hairline,
                    ),
                    Expanded(child: _buildFocus()),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Focus picker dialog

// Lets the player pick focuses of one attribute from the focus catalog and
// returns the attribute's new focus list. Removing a focus gained from a
// background, class or ability asks the player to confirm before saving.
class FocusPickerDialog extends StatefulWidget {
  final String attributeName;
  final List<CharacterFocusAssignment> currentFocuses;
  final CharacterInfo? info;

  const FocusPickerDialog({
    super.key,
    required this.attributeName,
    required this.currentFocuses,
    this.info,
  });

  @override
  State<FocusPickerDialog> createState() => _FocusPickerDialogState();
}

class _FocusPickerDialogState extends State<FocusPickerDialog> {
  // Ids of checked focuses, in the order they were checked.
  late Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();

    _selectedIds = widget.currentFocuses.map((focus) => focus.focusId).toSet();
  }

  CharacterFocusAssignment? _currentFocus(String focusId) {
    for (final focus in widget.currentFocuses) {
      if (focus.focusId == focusId) return focus;
    }

    return null;
  }

  List<CharacterFocus> _availableFocuses() {
    final attributeName = widget.attributeName.toLowerCase();
    final info = widget.info;

    return focuses.where((focus) {
      if (focus.attribute.toLowerCase() != attributeName) return false;

      // A focus the character already has is always listed.
      if (_currentFocus(focus.id) != null || _selectedIds.contains(focus.id)) {
        return true;
      }

      if (info == null) return true;

      return focus.isAvailableFor(
        race: info.race,
        isGreyWarden: info.isGreyWarden,
        isTranquil: info.isTranquil,
      );
    }).toList();
  }

  void _toggleFocus(String focusId, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(focusId);
      } else {
        _selectedIds.remove(focusId);
      }
    });
  }

  List<CharacterFocusAssignment> _buildResult() {
    final kept = widget.currentFocuses
        .where((focus) => _selectedIds.contains(focus.focusId))
        .toList();

    final added = _selectedIds
        .where((focusId) => _currentFocus(focusId) == null)
        .map(CharacterFocusAssignment.manual);

    return [...kept, ...added];
  }

  Future<void> _save() async {
    final removedGranted = widget.currentFocuses
        .where(
          (focus) =>
              focus.source.type != CharacterFocusSourceType.custom &&
              !_selectedIds.contains(focus.focusId),
        )
        .toList();

    if (removedGranted.isNotEmpty) {
      final confirmed = await _confirmRemoval(removedGranted);

      if (!mounted || confirmed != true) return;
    }

    Navigator.pop(context, _buildResult());
  }

  Future<bool?> _confirmRemoval(List<CharacterFocusAssignment> removed) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceRaised,
          title: Text(
            l10n.removeGainedFocusesTitle,
            style: const TextStyle(color: AppColors.foreground, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.removeGainedFocusesMessage(
                  getAttributeName(widget.attributeName, languageCode),
                ),
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              ...removed.map(
                (focus) => Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.removedGainedFocus(
                      getCharacterFocusName(focus.focusId, languageCode),
                      _getSourceLabel(focus.source.type),
                    ),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                l10n.cancel,
                style: const TextStyle(color: AppColors.muted),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                l10n.save,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  String _getSourceLabel(CharacterFocusSourceType type) {
    final l10n = context.l10n;

    return switch (type) {
      CharacterFocusSourceType.background => l10n.focusSourceBackground,
      CharacterFocusSourceType.characterClass => l10n.focusSourceClass,
      CharacterFocusSourceType.specialAbility => l10n.focusSourceSpecialAbility,
      CharacterFocusSourceType.level => l10n.focusSourceLevel,
      CharacterFocusSourceType.custom => l10n.focusSourceCustom,
    };
  }

  Widget _buildTile({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
    CharacterFocusSourceType? source,
  }) {
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppColors.action,
      checkColor: AppColors.onAction,
      value: value,
      onChanged: onChanged,
      title: Text(
        title,
        style: const TextStyle(color: AppColors.foreground, fontSize: 14),
      ),
      subtitle: source == null
          ? null
          : Text(
              _getSourceLabel(source),
              style: const TextStyle(color: AppColors.faint, fontSize: 11),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    final catalogFocuses = _availableFocuses()
      ..sort(
        (a, b) => getCharacterFocusName(
          a.id,
          languageCode,
        ).compareTo(getCharacterFocusName(b.id, languageCode)),
      );

    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(
        context.l10n.manageFocuses,
        style: const TextStyle(color: AppColors.foreground, fontSize: 18),
      ),
      content: SizedBox(
        width: 320,
        child: ListView(
          shrinkWrap: true,
          children: [
            ...catalogFocuses.map((focus) {
              final isSelected = _selectedIds.contains(focus.id);

              // A focus the character had keeps showing where it came from,
              // so the player sees what they are about to remove.
              final source =
                  _currentFocus(focus.id)?.source.type ??
                  (isSelected ? CharacterFocusSourceType.custom : null);

              return _buildTile(
                title: getCharacterFocusName(focus.id, languageCode),
                value: isSelected,
                source: source,
                onChanged: (selected) =>
                    _toggleFocus(focus.id, selected ?? false),
              );
            }),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            context.l10n.cancel,
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
        TextButton(
          onPressed: _save,
          child: Text(
            context.l10n.save,
            style: const TextStyle(color: AppColors.action),
          ),
        ),
      ],
    );
  }
}
