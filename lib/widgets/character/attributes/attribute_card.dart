//lib/widgets/character/attributes/attribute_card.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/dice/dice_roll.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/widgets/character/attributes/attribute_animation_controller.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';

class AttributeCard extends StatefulWidget {
  final CharacterAttribute attribute;
  final ValueChanged<CharacterAttribute> onChanged;
  final ValueChanged<DiceRoll> onRoll;
  final bool readOnly;
  final AttributeAnimationController? animationController;

  const AttributeCard({
    super.key,
    required this.attribute,
    required this.onChanged,
    required this.onRoll,
    this.readOnly = false,
    this.animationController,
  });

  @override
  State<AttributeCard> createState() => _AttributeCardState();
}

class _AttributeCardState extends State<AttributeCard> {
  AttributeAnimationController? _animationController;

  int _lastAnimationId = 0;
  int _lastResetVersion = 0;

  final _valueController = TextEditingController();

  bool _isValueEditing = false;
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

  Set<String> _addedFocusKeys = {};
  List<CharacterFocusAssignment> _removedFocuses = [];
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

    _valueController.dispose();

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
      final addsFocus = animation.addedFocusKeys.isNotEmpty;
      final removesFocus = animation.hasFocusRemoval;

      if (addsFocus) {
        if (!removesFocus) {
          _focusRemovalTimer?.cancel();

          _removedFocuses = [];
          _isFocusRemovalFlashOn = true;
        }

        _addedFocusKeys = animation.addedFocusKeys;

        _startFocusAdditionAnimation();
      }

      if (removesFocus) {
        if (!addsFocus) {
          _focusAdditionTimer?.cancel();

          _addedFocusKeys = {};
        }

        _removedFocuses = animation.removedFocuses;

        _startFocusRemovalAnimation();
      }
    });
  }

  // Dice roll

  void _rollDice() {
    if (_isValueEditing) return;

    _rollTimer?.cancel();

    setState(() {
      _isRolling = true;
    });

    widget.onRoll(
      DiceRoll(
        type: DiceRollType.attribute,
        diceCount: 3,
        modifier: widget.attribute.value,
        modifierLabel: context.l10n.attribute,
      ),
    );

    _rollTimer = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;

      setState(() {
        _isRolling = false;
      });
    });
  }

  // Attribute value editing

  void _startValueEditing() {
    if (_isValueEditing) return;

    _valueController.text = (widget.attribute.baseValue ?? 0).toString();

    setState(() {
      _isValueEditing = true;
    });
  }

  void _saveValue() {
    final value = int.tryParse(_valueController.text.trim());

    if (value == null) return;

    widget.onChanged(widget.attribute.copyWith(baseValue: value));

    setState(() {
      _isValueEditing = false;
    });
  }

  void _cancelValueEditing() {
    setState(() {
      _isValueEditing = false;
    });
  }

  // Animation helpers

  String _getFocusKey(CharacterFocusAssignment focus) {
    if (focus.customName != null) {
      return 'custom:${focus.customName!.toLowerCase()}';
    }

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

    final customFocuses = currentFocuses
        .where((focus) => focus.source.type == CharacterFocusSourceType.custom)
        .toList();

    final result = await showDialog<List<CharacterFocusAssignment>>(
      context: context,
      builder: (_) {
        return FocusEditDialog(initialFocuses: customFocuses);
      },
    );

    if (!mounted || result == null) return;

    final externalFocuses = currentFocuses
        .where((focus) => focus.source.type != CharacterFocusSourceType.custom)
        .toList();

    widget.onChanged(
      widget.attribute.copyWith(focuses: [...externalFocuses, ...result]),
    );
  }

  String _getFocusName(CharacterFocusAssignment assignment) {
    if (assignment.customName != null) {
      return assignment.customName!;
    }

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

    final color = isRemoved
        ? (_isFocusRemovalFlashOn ? Colors.redAccent : Colors.white)
        : isAdded
        ? Colors.greenAccent
        : Colors.white;

    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 100),
      style: TextStyle(color: color, fontSize: 10),
      child: Text(
        _getFocusName(focus),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  // Attribute value widget

  Widget _buildValue() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _isValueEditing || widget.readOnly ? null : _rollDice,
      onDoubleTap: _isValueEditing || widget.readOnly
          ? null
          : _startValueEditing,
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 30,
                  child: _isValueEditing
                      ? TextField(
                          controller: _valueController,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _saveValue(),
                        )
                      : Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 100),
                            style: TextStyle(
                              color: _isValueRemoving
                                  ? (_isValueRemovalFlashOn
                                        ? Colors.redAccent
                                        : Colors.white)
                                  : _isValueAdded
                                  ? Colors.greenAccent
                                  : Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            child: Text(
                              (_displayedValueOverride ??
                                      widget.attribute.value)
                                  .toString(),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
          if (_isValueEditing)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: _saveValue,
                    child: const Icon(
                      Icons.check,
                      color: Colors.greenAccent,
                      size: 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: _cancelValueEditing,
                    child: const Icon(
                      Icons.close,
                      color: Colors.white54,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
        ],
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
                color: Colors.white54,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            if (attributeFocuses.isEmpty && _removedFocuses.isEmpty)
              Text(
                context.l10n.addFocusPlaceholder,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white24, fontSize: 10),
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
        color: _isRolling ? const Color(0xFF493D24) : const Color(0xFF242424),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _isRolling ? Colors.amberAccent : Colors.white10,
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
                color: Colors.white54,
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
                      color: Colors.white10,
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
                      color: Colors.white10,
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

// Focus edit dialog

class FocusEditDialog extends StatefulWidget {
  final List<CharacterFocusAssignment> initialFocuses;

  const FocusEditDialog({super.key, required this.initialFocuses});

  @override
  State<FocusEditDialog> createState() => _FocusEditDialogState();
}

class _FocusEditDialogState extends State<FocusEditDialog> {
  late List<CharacterFocusAssignment> _focuses;

  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _focuses = List.of(widget.initialFocuses);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addFocus() {
    final name = _controller.text.trim();

    if (name.isEmpty) return;

    final alreadyExists = _focuses.any(
      (focus) => focus.customName!.toLowerCase() == name.toLowerCase(),
    );

    if (alreadyExists) return;

    setState(() {
      _focuses.add(CharacterFocusAssignment.custom(name));
      _controller.clear();
    });
  }

  Future<void> _editFocusName(int index) async {
    final currentFocus = _focuses[index];

    final controller = TextEditingController(text: currentFocus.customName);

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          title: Text(
            context.l10n.editFocus,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: context.l10n.enterFocus,
              hintStyle: const TextStyle(color: Colors.white38),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.white24),
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.white54),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                context.l10n.cancel,
                style: const TextStyle(color: Colors.white54),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, controller.text.trim());
              },
              child: Text(
                context.l10n.save,
                style: const TextStyle(color: Colors.greenAccent),
              ),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (!mounted || result == null || result.isEmpty) return;

    final duplicate = _focuses.asMap().entries.any(
      (entry) =>
          entry.key != index &&
          entry.value.customName!.toLowerCase() == result.toLowerCase(),
    );

    if (duplicate) return;

    setState(() {
      _focuses[index] = CharacterFocusAssignment(
        focusId: currentFocus.focusId,
        customName: result,
        source: currentFocus.source,
      );
    });
  }

  void _removeFocus(int index) {
    setState(() {
      _focuses.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      title: Text(
        context.l10n.manageFocuses,
        style: const TextStyle(color: Colors.white, fontSize: 18),
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_focuses.isNotEmpty)
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _focuses.length,
                  itemBuilder: (context, index) {
                    final focus = _focuses[index];

                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            focus.customName!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: context.l10n.edit,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _editFocusName(index),
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.white54,
                            size: 18,
                          ),
                        ),
                        IconButton(
                          tooltip: context.l10n.remove,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _removeFocus(index),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                            size: 18,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  context.l10n.noCustomFocuses,
                  style: const TextStyle(color: Colors.white38, fontSize: 13),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    onSubmitted: (_) => _addFocus(),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: context.l10n.enterFocus,
                      hintStyle: const TextStyle(color: Colors.white38),
                      isDense: true,
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white24),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white54),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.addFocus,
                  onPressed: _addFocus,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.greenAccent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            context.l10n.cancel,
            style: const TextStyle(color: Colors.white54),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _focuses),
          child: Text(
            context.l10n.save,
            style: const TextStyle(color: Colors.greenAccent),
          ),
        ),
      ],
    );
  }
}
