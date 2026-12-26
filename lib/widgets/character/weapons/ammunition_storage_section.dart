//lib/widgets/character/weapons/ammunition_storage_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';

import 'package:da_roller/widgets/character/common/ammunition_editor.dart';
import 'package:da_roller/widgets/character/common/ammunition_type_label.dart';
import 'package:da_roller/widgets/character/common/editable_value_cell.dart';
import 'package:da_roller/widgets/character/common/header_cell.dart';
import 'package:da_roller/widgets/character/common/editable_item_row.dart';
import 'package:da_roller/widgets/common/contained_scroll.dart';

class AmmunitionStorageSection extends StatefulWidget {
  final AmmunitionStorage storage;
  final ValueChanged<AmmunitionStorage> onStorageChanged;
  final bool expandToFill;
  final String? equippedStackId;
  final ValueChanged<String?> onEquipStack;

  const AmmunitionStorageSection({
    super.key,
    required this.storage,
    required this.onStorageChanged,
    this.expandToFill = true,
    required this.equippedStackId,
    required this.onEquipStack,
  });

  @override
  State<AmmunitionStorageSection> createState() =>
      _AmmunitionStorageSectionState();
}

class _AmmunitionStorageSectionState extends State<AmmunitionStorageSection> {
  static const double _ammunitionRowHeight = 80;

  List<AmmunitionStack> get _displayedStacks {
    final equippedStackId = widget.equippedStackId;

    return [
      ...widget.storage.stacks.where((stack) => stack.id == equippedStackId),
      ...widget.storage.stacks.where((stack) => stack.id != equippedStackId),
    ];
  }

  Future<void> _editAmmunition({int? index}) async {
    final existingStack = index == null ? null : widget.storage.stacks[index];

    final updatedStack = await AmmunitionEditor.show(
      context,
      existingStack: existingStack,
    );

    if (updatedStack == null || !mounted) return;

    final updatedStacks = [...widget.storage.stacks];

    if (existingStack == null) {
      updatedStacks.add(updatedStack);
    } else {
      // The list may have changed while the editor was open.
      final now = updatedStacks.indexWhere(
        (stack) => stack.id == existingStack.id,
      );
      if (now == -1) return;

      updatedStacks[now] = updatedStack.editedOn(
        updatedStacks[now],
        before: existingStack,
      );
    }

    widget.onStorageChanged(AmmunitionStorage(stacks: updatedStacks));
  }

  void _removeAmmunition(int index) {
    final updatedStacks = [...widget.storage.stacks]..removeAt(index);

    widget.onStorageChanged(AmmunitionStorage(stacks: updatedStacks));
  }

  String _typeLabel(Ammunition ammunition) {
    final type = ammunition.type;

    return type == null
        ? context.l10n.notSpecified
        : ammunitionTypeLabel(type, context.l10n);
  }

  Widget _ammunitionRow(AmmunitionStack stack) {
    final ammunition = stack.ammunition;
    final originalIndex = widget.storage.stacks.indexWhere(
      (item) => item.id == stack.id,
    );

    return EditableItemRow(
      cells: [
        Expanded(
          flex: 2,
          child: Center(child: Radio<String>(value: stack.id)),
        ),
        EditableValueCell(
          value: getEquipmentName(
            catalogId: ammunition.catalogId,
            name: ammunition.name,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
          flex: 3,
          onTap: () => _editAmmunition(index: originalIndex),
        ),
        EditableValueCell(
          value: stack.quantity.toString(),
          flex: 1,
          onTap: () => _editAmmunition(index: originalIndex),
        ),
        EditableValueCell(
          value: _typeLabel(ammunition),
          flex: 3,
          onTap: () => _editAmmunition(index: originalIndex),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 28, height: 36),
          tooltip: context.l10n.removeAmmunition,
          onPressed: () => _removeAmmunition(originalIndex),
          icon: const Icon(
            Icons.delete_outline,
            color: AppColors.faint,
            size: 17,
          ),
        ),
      ],
      details: ammunition.details,
      emptyDetailsText: context.l10n.addAmmunitionDetails,
      onDetailsTap: () => _editAmmunition(index: originalIndex),
    );
  }

  Widget _addAmmunitionButton(bool hasAmmunition) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: hasAmmunition
          ? TextButton.icon(
              onPressed: () => _editAmmunition(),
              icon: const Icon(Icons.add, size: 18),
              label: Text(context.l10n.addAmmunition),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.action,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            )
          : Center(
              child: TextButton.icon(
                onPressed: () => _editAmmunition(),
                icon: const Icon(Icons.add, size: 20),
                label: Text(context.l10n.addAmmunition),
                style: TextButton.styleFrom(foregroundColor: AppColors.action),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedStacks = _displayedStacks;
    final hasAmmunition = displayedStacks.isNotEmpty;
    final visibleRowCount = displayedStacks.length > 3
        ? 3
        : displayedStacks.length;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasAmmunition) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: TextButton(
                        onPressed: widget.equippedStackId == null
                            ? null
                            : () => widget.onEquipStack(null),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.action,
                          disabledForegroundColor: AppColors.disabled,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l10n.unequip,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                  HeaderCell(text: l10n.ammunition.toUpperCase(), flex: 3),
                  HeaderCell(text: l10n.quantityShort.toUpperCase(), flex: 1),
                  HeaderCell(
                    text: l10n.ammunitionTypeShort.toUpperCase(),
                    flex: 3,
                  ),
                  const SizedBox(width: 28),
                ],
              ),
            ),
            RadioGroup<String>(
              groupValue: widget.equippedStackId,
              onChanged: widget.onEquipStack,
              child: SizedBox(
                height: _ammunitionRowHeight * visibleRowCount,
                child: ContainedScroll(
                  child: ListView.builder(
                    itemCount: displayedStacks.length,
                    itemExtent: _ammunitionRowHeight,
                    itemBuilder: (context, index) =>
                        _ammunitionRow(displayedStacks[index]),
                  ),
                ),
              ),
            ),
          ],
          if (widget.expandToFill)
            Expanded(child: _addAmmunitionButton(hasAmmunition))
          else
            _addAmmunitionButton(hasAmmunition),
        ],
      ),
    );
  }
}
