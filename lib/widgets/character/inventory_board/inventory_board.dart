//lib/widgets/character/inventory_board/inventory_board.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/equipment_slot_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/inventory_board/equipment_slot_tile.dart';
import 'package:da_roller/widgets/character/inventory_board/hero_silhouette.dart';
import 'package:da_roller/widgets/character/inventory_board/item_draggable.dart';
import 'package:da_roller/widgets/character/weapons/off_hand_block_text.dart';

/// Builds the table of the items not equipped. Every row goes through
/// [wrapRow]; with [fillsHeight] the rows scroll inside the height given.
typedef InventoryTableBuilder = Widget Function({
  required Widget Function(Object item, Widget row) wrapRow,
  required bool fillsHeight,
});

/// The inventory as in computer games: the hero with a slot for every kind of
/// equipment, next to the table of everything else. An item is equipped by
/// dragging it onto its slot and taken off by dragging it back to the table.
/// Buttons do the same without dragging.
///
/// The slots of the hands and the one of the bow are two sets, one of them in
/// the hands at a time. The other one hangs dimmed behind the shoulders, and a
/// tap draws it: the two sets then change places.
class InventoryBoard extends StatefulWidget {
  final Character character;

  /// Called with an item to equip in a slot, or with null to empty it.
  final void Function(EquipmentSlot slot, Object? item) onSlotChanged;
  final ValueChanged<bool> onBowInHandsChanged;
  final InventoryTableBuilder tableBuilder;

  const InventoryBoard({
    super.key,
    required this.character,
    required this.onSlotChanged,
    required this.onBowInHandsChanged,
    required this.tableBuilder,
  });

  @override
  State<InventoryBoard> createState() => _InventoryBoardState();
}

class _InventoryBoardState extends State<InventoryBoard> {
  // Narrower than this, the table goes under the hero.
  static const double _columnsMinWidth = 720;
  static const double _height = 460;
  static const double _gap = 12;
  // Wider than this, the slots would cover the hero.
  static const double _heroMaxWidth = 380;
  static const double _slotWidthFactor = 0.36;

  static const Duration _changeOverDuration = Duration(milliseconds: 280);

  // Longer than a section of the sheet takes to change its height.
  static const Duration _settleDuration = Duration(milliseconds: 500);

  // Heights on the hero, from -1 at the top to 1 at the bottom.
  static const double _shoulders = -1;
  static const double _chest = -0.35;
  static const double _hands = 0.3;

  // The item being dragged, which the slots answer to.
  DraggedItem? _dragged;

  Character get _character => widget.character;

  String _name(Object item) {
    final (catalogId, name) = switch (item) {
      Weapon() => (item.catalogId, item.name),
      Armor() => (item.catalogId, item.name),
      Shield() => (item.catalogId, item.name),
      AmmunitionStack() => (item.ammunition.catalogId, item.ammunition.name),
      _ => (null, ''),
    };
    final translated = getEquipmentName(
      catalogId: catalogId,
      name: name,
      languageCode: Localizations.localeOf(context).languageCode,
    );

    return item is AmmunitionStack
        ? '$translated ×${item.quantity}'
        : translated;
  }

  Widget _draggable(DraggedItem data, Widget child) => ItemDraggable(
    key: ObjectKey(data.item),
    data: data,
    name: _name(data.item),
    onDragStarted: () => setState(() => _dragged = data),
    onDragCanceled: _endDrag,
    child: child,
  );

  void _endDrag() {
    if (mounted) setState(() => _dragged = null);
  }

  void _drop(EquipmentSlot slot, Object? item) {
    _endDrag();
    widget.onSlotChanged(slot, item);
  }

  void _drawSet({required bool isBow}) {
    final position = Scrollable.maybeOf(context)?.position;
    if (position != null) _keepInPlace(position, _topInSheet(position));

    widget.onBowInHandsChanged(isBow);
  }

  // The actions above the board change with the set and may take more or less
  // room, at which the sheet arrives gradually. Until then the sheet is
  // scrolled by as much as the board moved from [top], so that it does not
  // slip from under the pointer.
  void _keepInPlace(ScrollPosition position, double top, [Duration? start]) {
    WidgetsBinding.instance.addPostFrameCallback((now) {
      final since = start ?? now;
      if (!mounted || now - since > _settleDuration) return;

      final newTop = _topInSheet(position);
      if (newTop != top) {
        position.jumpTo(
          (position.pixels + newTop - top).clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
        );
      }
      _keepInPlace(position, newTop, since);
    });
  }

  // Does not change when the user scrolls.
  double _topInSheet(ScrollPosition position) {
    final box = context.findRenderObject()! as RenderBox;

    return box.localToGlobal(Offset.zero).dy + position.pixels;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _columnsMinWidth;
        final hero = SizedBox(height: _height, child: _buildHero());
        final table = _buildTable(fillsHeight: isWide);

        if (!isWide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [hero, table],
          );
        }

        return SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              Expanded(flex: 3, child: hero),
              Expanded(flex: 7, child: table),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTable({required bool fillsHeight}) {
    return DragTarget<DraggedItem>(
      key: const ValueKey('inventory-board-table'),
      onWillAcceptWithDetails: (details) => details.data.from != null,
      onAcceptWithDetails: (details) => _drop(details.data.from!, null),
      builder: (context, candidates, _) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: _dragged?.from == null
              ? null
              : Border.all(
                  color: AppColors.action,
                  width: candidates.isEmpty ? 1 : 2,
                ),
        ),
        child: widget.tableBuilder(
          wrapRow: (item, row) => _draggable((item: item, from: null), row),
          fillsHeight: fillsHeight,
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _heroMaxWidth),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: HeroSilhouette(
                        color: AppColors.border,
                        lineColor: AppColors.surface,
                      ),
                    ),
                    _place(EquipmentSlot.armor),
                    _place(EquipmentSlot.mainHand),
                    _place(EquipmentSlot.offHand),
                    _place(EquipmentSlot.bow),
                    _place(EquipmentSlot.ammunition),
                  ],
                ),
              ),
            ),
          ),
          if (_character.equippedBow != null)
            Positioned(right: 0, bottom: 0, child: _buildSwitchButton()),
        ],
      ),
    );
  }

  // Does the same as a tap on the set put away. Without a bow there is nothing
  // to change the hands for.
  Widget _buildSwitchButton() {
    return IconButton(
      key: const ValueKey('switch-weapon-set'),
      tooltip: context.l10n.switchWeaponSet,
      onPressed: () => _drawSet(isBow: !_character.isBowInHands),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: AppColors.surfaceRaised,
        side: const BorderSide(color: AppColors.border),
      ),
      icon: const Icon(Icons.sync, size: 16, color: AppColors.action),
    );
  }

  // A slot moves to its new place when the sets change over.
  Widget _place(EquipmentSlot slot) => AnimatedAlign(
    alignment: _placeOf(slot),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _changeOverDuration,
    curve: Curves.easeInOut,
    child: FractionallySizedBox(
      widthFactor: _slotWidthFactor,
      child: _buildSlot(slot),
    ),
  );

  // The set in use is in the hands, the other one behind the shoulders.
  Alignment _placeOf(EquipmentSlot slot) {
    final isBowInHands = _character.isBowInHands;
    final handSet = isBowInHands ? _shoulders : _hands;
    final bowSet = isBowInHands ? _hands : _shoulders;

    return switch (slot) {
      EquipmentSlot.armor => const Alignment(0, _chest),
      EquipmentSlot.mainHand => Alignment(-1, handSet),
      EquipmentSlot.offHand => Alignment(1, handSet),
      EquipmentSlot.bow => Alignment(-1, bowSet),
      EquipmentSlot.ammunition => Alignment(1, bowSet),
    };
  }

  Widget _buildSlot(EquipmentSlot slot) {
    return DragTarget<DraggedItem>(
      key: ValueKey('equipment-slot-${slot.name}'),
      onWillAcceptWithDetails: (details) =>
          _dropOf(slot, details.data) == SlotDrop.accepts,
      onAcceptWithDetails: (details) => _drop(slot, details.data.item),
      builder: (context, candidates, _) =>
          _buildTile(slot, isHovered: candidates.isNotEmpty),
    );
  }

  SlotDrop _dropOf(EquipmentSlot slot, DraggedItem dragged) {
    if (dragged.from == slot) return SlotDrop.none;

    return EquipmentSlotService.fits(slot, dragged.item) &&
            EquipmentSlotService.blockOf(_character, slot, dragged.item) == null
        ? SlotDrop.accepts
        : SlotDrop.refuses;
  }

  Widget _buildTile(EquipmentSlot slot, {required bool isHovered}) {
    final l10n = context.l10n;
    final dragged = _dragged;
    final drop = dragged == null ? SlotDrop.none : _dropOf(slot, dragged);

    // The off hand shows the two-handed weapon of the main one.
    final isTwoHanded = EquipmentSlotService.isOffHandTaken(_character);
    final itemSlot = slot == EquipmentSlot.offHand && isTwoHanded
        ? EquipmentSlot.mainHand
        : slot;
    final item = EquipmentSlotService.itemIn(_character, itemSlot);
    final isBowInHands = _character.isBowInHands;
    final (label, icon) = switch (slot) {
      EquipmentSlot.armor => (l10n.armor, Icons.checkroom),
      EquipmentSlot.mainHand => (
        isTwoHanded ? l10n.bothHands : l10n.mainHand,
        Icons.back_hand_outlined,
      ),
      EquipmentSlot.offHand => (
        isTwoHanded ? l10n.bothHands : l10n.offHand,
        item is Shield ? Icons.shield_outlined : Icons.back_hand_outlined,
      ),
      EquipmentSlot.bow => (l10n.rangedSlot, Icons.gps_fixed),
      EquipmentSlot.ammunition => (l10n.ammunition, Icons.north_east),
    };

    final isHand =
        slot == EquipmentSlot.mainHand || slot == EquipmentSlot.offHand;
    final onDraw = switch (slot) {
      _ when isHand && isBowInHands => () => _drawSet(isBow: false),
      EquipmentSlot.bow when item != null && !isBowInHands => () => _drawSet(
        isBow: true,
      ),
      _ => null,
    };

    final tile = EquipmentSlotTile(
      label: label,
      icon: icon,
      isIconMirrored: slot == EquipmentSlot.offHand && item is! Shield,
      itemName: item == null ? null : _name(item),
      warning: _warning(slot, item, dragged),
      isActive: onDraw == null,
      drop: drop,
      isHovered: isHovered,
      onDraw: onDraw,
      onUnequip: item == null
          ? null
          : () => widget.onSlotChanged(itemSlot, null),
    );

    return item == null ? tile : _draggable((item: item, from: itemSlot), tile);
  }

  // While an item is dragged, why it cannot go to the slot. Otherwise whether
  // the ammunition is of no use to the bow.
  String? _warning(EquipmentSlot slot, Object? item, DraggedItem? dragged) {
    final l10n = context.l10n;

    if (dragged != null) {
      final draggedItem = dragged.item;
      final block = dragged.from == slot
          ? null
          : EquipmentSlotService.blockOf(_character, slot, draggedItem);

      return block == null || draggedItem is! MeleeWeapon
          ? null
          : offHandBlockText(l10n, block, draggedItem);
    }

    final bow = _character.equippedBow;

    return item is AmmunitionStack && bow != null && !_isOfUse(bow, item)
        ? l10n.ammunitionMisfit
        : null;
  }

  bool _isOfUse(RangedWeapon bow, AmmunitionStack stack) =>
      bow.ammunitionType == null || bow.fits(stack);
}
