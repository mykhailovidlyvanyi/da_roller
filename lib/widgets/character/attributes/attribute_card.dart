//lib/widgets/character/attributes/attribute_card.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../models/character/character_attribute.dart';
import '../../../models/character/character_focus_assignment.dart';
import '../../../models/character/character_focus_source.dart';

import '../../../models/dice/dice_roll.dart';

import '../../../data/focuses.dart';

class AttributeCard extends StatefulWidget {
  final CharacterAttribute attribute;
  final ValueChanged<CharacterAttribute> onChanged;
  final ValueChanged<DiceRoll> onRoll;
  final bool readOnly;

  const AttributeCard({
    super.key,
    required this.attribute,
    required this.onChanged,
    required this.onRoll,
    this.readOnly = false,
  });

  @override
  State<AttributeCard> createState() => _AttributeCardState();
}

class _AttributeCardState extends State<AttributeCard> {
  final _valueController = TextEditingController();

  bool _isValueEditing = false;
  bool _isRolling = false;

  Timer? _rollTimer;

  @override
  void dispose() {
    _rollTimer?.cancel();
    _valueController.dispose();
    super.dispose();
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
        modifierLabel: 'Attribute',
      ),
    );

    _rollTimer = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;

      setState(() {
        _isRolling = false;
      });
    });
  }

  // Attribute value

  void _startValueEditing() {
    if (_isValueEditing) return;

    _valueController.text = widget.attribute.baseValue.toString();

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

  // Focus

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

    for (final focus in focuses) {
      if (focus.id == assignment.focusId) {
        return focus.name;
      }
    }

    return assignment.focusId;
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
                          child: Text(
                            widget.attribute.value.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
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
            const Text(
              'FOCUS',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            if (attributeFocuses.isEmpty)
              const Text(
                'Add focus...',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white24, fontSize: 10),
              )
            else
              ...attributeFocuses.map(
                (focus) => Text(
                  _getFocusName(focus),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attribute = widget.attribute;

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
              attribute.name,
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
          title: const Text(
            'Edit Focus',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Enter focus...',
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
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white54),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, controller.text.trim());
              },
              child: const Text(
                'Save',
                style: TextStyle(color: Colors.greenAccent),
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
      title: const Text(
        'Manage Focuses',
        style: TextStyle(color: Colors.white, fontSize: 18),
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
                          tooltip: 'Edit',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _editFocusName(index),
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.white54,
                            size: 18,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove',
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
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No custom focuses yet.',
                  style: TextStyle(color: Colors.white38, fontSize: 13),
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
                      hintText: 'Enter focus...',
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
                  tooltip: 'Add focus',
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
          child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _focuses),
          child: const Text(
            'Save',
            style: TextStyle(color: Colors.greenAccent),
          ),
        ),
      ],
    );
  }
}
