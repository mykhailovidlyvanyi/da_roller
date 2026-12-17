//lib/widgets/character/inventory_board/inventory_board.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/equipment_catalog.dart';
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
import 'package:da_roller/services/shield_defence_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/inventory_board/equipment_slot_tile.dart';
import 'package:da_roller/widgets/character/inventory_board/hero_silhouette.dart';
import 'package:da_roller/widgets/character/inventory_board/item_draggable.dart';
import 'package:da_roller/widgets/character/inventory_board/item_stat.dart';
import 'package:da_roller/widgets/character/weapons/off_hand_block_text.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

/// Builds the table of the items not equipped. Every row goes through
/// [wrapRow]; with [fillsHeight] the rows scroll inside the height given.
/// [statsOf] tells the main numbers of an item, or nothing for one without.
typedef InventoryTableBuilder = Widget Function({
  required Widget Function(Object item, Widget row) wrapRow,
  required bool fillsHeight,
  required String Function(Object item) statsOf,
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

  /// Adds pieces to the equipped ammunition, or takes them away.
  final ValueChanged<int> onAmmunitionChanged;
  final InventoryTableBuilder tableBuilder;

  /// Opens the editor of an equipped item.
  final ValueChanged<Object> onEditItem;

  /// What the character adds to the rolls of a weapon, as in its table.
  final WeaponModifiers Function(Weapon weapon) modifiersOf;

  const InventoryBoard({
    super.key,
    required this.character,
    required this.onSlotChanged,
    required this.onBowInHandsChanged,
    required this.onAmmunitionChanged,
    required this.tableBuilder,
    required this.onEditItem,
    required this.modifiersOf,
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

  static const Duration _changeOverDuration = Duration(milliseconds: 600);

  // Heights on the hero, from -1 at the top to 1 at the bottom.
  static const double _shoulders = -1;
  static const double _chest = -0.31;
  static const double _hands = 0.38;

  // The item being dragged, which the slots answer to.
  DraggedItem? _dragged;

  Character get _character => widget.character;

  String _name(Object item, {bool withQuantity = true}) {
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

    return item is AmmunitionStack && withQuantity
        ? '$translated ×${item.quantity}'
        : translated;
  }

  // The attack and damage of a weapon, the Defence of a shield or the Armor
  // Rating and penalty of armour. Ammunition has only its quantity.
  List<ItemStat> _stats(Object? item) {
    final l10n = context.l10n;

    switch (item) {
      case Weapon():
        // One that cannot be used now hits as an improvised weapon. A bow then
        // does not shoot at all, see [_warning].
        final modifiers = widget.modifiersOf(
          _isUsable(item) || (item is RangedWeapon && !item.isThrown)
              ? item
              : EquipmentCatalog.improvisedWeapon,
        );
        final WeaponModifiers(
          :attackTotal,
          :damageDice,
          :damageDieSides,
          :damageModifierTotal,
        ) = modifiers;

        return [
          (text: formatSignedModifier(attackTotal), score: attackTotal / 1),
          (
            text: formatDamage(
              damageDice,
              damageModifierTotal,
              sides: damageDieSides,
            ),
            // The average roll.
            score: damageDice * (damageDieSides + 1) / 2 + damageModifierTotal,
          ),
        ];
      case Shield():
        final bonus = ShieldDefenceService.bonus(
          shield: item,
          talents: _character.talents,
        );

        return [
          (
            text: l10n.shieldStats(formatSignedModifier(bonus)),
            score: bonus / 1,
          ),
        ];
      case Armor(:final armorRating, :final penalty):
        return [
          (text: l10n.armorRatingStat(armorRating), score: armorRating / 1),
          (text: l10n.armorPenaltyStat(penalty), score: -penalty / 1),
        ];
      default:
        return const [];
    }
  }

  // The same numbers in one line, with the range the slots have no room for.
  // A weapon of no use now tells that instead.
  String _statsText(Object item) =>
      _unusableText(item) ??
      [
        for (final stat in _stats(item)) stat.text,
        if (item is RangedWeapon)
          context.l10n.actionRange(item.shortRange, item.longRange),
      ].join(' · ');

  // Why the weapon cannot be used now, or null.
  String? _unusableText(Object? item) {
    if (item is! Weapon || _isUsable(item)) return null;

    return _character.combat.isMounted
        ? context.l10n.weaponNotMounted
        : context.l10n.weaponOnlyMounted;
  }

  bool _isUsable(Weapon weapon) =>
      weapon.isUsable(isMounted: _character.combat.isMounted);

  bool _isSameKind(Object? a, Object? b) =>
      a is Weapon && b is Weapon ||
      a is Shield && b is Shield ||
      a is Armor && b is Armor;

  // The numbers of [item], dragged to the place of [old]. A weapon in place of
  // a shield, or the other way round, is all gain: what is lost is shown apart.
  List<ComparedStat> _comparedStats(Object item, Object? old) =>
      compareStats(_stats(item), _isSameKind(item, old) ? _stats(old) : null);

  // What the slot turns into when the dragged item goes where it can: its new
  // numbers, the weapon left in an empty hand, and whether the old numbers are
  // lost rather than changed.
  ({List<ComparedStat> stats, Weapon? leftInHand, bool isLoss}) _outcome(
    EquipmentSlot slot,
    Object? shownItem,
    DraggedItem? dragged,
  ) {
    const unchanged = (
      stats: <ComparedStat>[],
      leftInHand: null,
      isLoss: false,
    );
    if (dragged == null || dragged.from == slot) return unchanged;

    final item = dragged.item;
    final accepts = _dropOf(slot, dragged) == SlotDrop.accepts;

    if (slot == EquipmentSlot.offHand) {
      final offHandItem = EquipmentSlotService.itemIn(_character, slot);

      // It takes both hands: the numbers are those of the main hand, and the
      // item of the off hand comes off.
      if (accepts && item is Weapon && item.isTwoHanded) {
        return (
          stats: _comparedStats(
            item,
            EquipmentSlotService.mainHandWeapon(_character),
          ),
          leftInHand: null,
          isLoss: offHandItem != null,
        );
      }

      // A thrown weapon leaves no second one, and takes the place of a
      // two-handed one.
      if (!accepts &&
          shownItem != null &&
          _dropOf(EquipmentSlot.mainHand, dragged) == SlotDrop.accepts) {
        final after = EquipmentSlotService.equip(
          _character,
          EquipmentSlot.mainHand,
          item,
        );

        return (
          stats: const [],
          leftInHand: null,
          isLoss:
              EquipmentSlotService.itemIn(after, slot) == null &&
              !EquipmentSlotService.isOffHandTaken(after),
        );
      }
    }

    if (accepts) {
      return (
        stats: _comparedStats(item, shownItem),
        leftInHand: null,
        isLoss: shownItem != null && !_isSameKind(item, shownItem),
      );
    }

    final leftInHand = slot == EquipmentSlot.mainHand
        ? _mainHandAfter(dragged)
        : null;

    return leftInHand == null
        ? unchanged
        : (
            stats: _comparedStats(leftInHand, shownItem),
            leftInHand: leftInHand,
            isLoss: false,
          );
  }

  String _idOf(Object item) => switch (item) {
    Weapon(:final id) ||
    Armor(:final id) ||
    Shield(:final id) ||
    AmmunitionStack(:final id) => id,
    _ => '',
  };

  Widget _draggable(DraggedItem data, Widget child) => ItemDraggable(
    key: ValueKey('draggable-${_idOf(data.item)}'),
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
          statsOf: _statsText,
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
      onPressed: () => widget.onBowInHandsChanged(!_character.isBowInHands),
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

    // A two-handed weapon is in the off hand already.
    if (slot == EquipmentSlot.offHand &&
        dragged.from == EquipmentSlot.mainHand &&
        EquipmentSlotService.isOffHandTaken(_character)) {
      return SlotDrop.none;
    }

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
    // An empty hand still hits.
    final shownItem = slot == EquipmentSlot.mainHand
        ? EquipmentSlotService.mainHandWeapon(_character)
        : item;
    final (stats: newStats, :leftInHand, :isLoss) = _outcome(
      slot,
      shownItem,
      dragged,
    );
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
      _ when isHand && isBowInHands => () => widget.onBowInHandsChanged(false),
      EquipmentSlot.bow when item != null && !isBowInHands =>
        () => widget.onBowInHandsChanged(true),
      _ => null,
    };

    final tile = EquipmentSlotTile(
      label: label,
      icon: icon,
      isIconMirrored: slot == EquipmentSlot.offHand && item is! Shield,
      itemName: shownItem == null
          ? null
          : _name(shownItem, withQuantity: false),
      newItemName: leftInHand == null ? null : _name(leftInHand),
      stats: [for (final stat in _stats(shownItem)) stat.text],
      newStats: newStats,
      losesStats: isLoss,
      quantity: item is AmmunitionStack ? item.quantity : null,
      onQuantityChanged: widget.onAmmunitionChanged,
      warning: _warning(slot, item, dragged),
      isActive: onDraw == null,
      drop: drop,
      isHovered: isHovered,
      onDraw: onDraw,
      onUnequip: item == null
          ? null
          : () => widget.onSlotChanged(itemSlot, null),
      onEdit: item == null ? null : () => widget.onEditItem(item),
    );

    return item == null ? tile : _draggable((item: item, from: itemSlot), tile);
  }

  // The other weapon the main hand is left with when the dragged item goes to
  // its own slot, or null when the hand does not change: a shield takes off a
  // two-handed weapon, and plate armour gives a Gauntlet instead of the Fist.
  Weapon? _mainHandAfter(DraggedItem dragged) {
    final slot = EquipmentSlot.values
        .where((slot) => _dropOf(slot, dragged) == SlotDrop.accepts)
        .firstOrNull;
    if (slot == null || slot == EquipmentSlot.mainHand) return null;

    final before = EquipmentSlotService.mainHandWeapon(_character);
    final after = EquipmentSlotService.mainHandWeapon(
      EquipmentSlotService.equip(_character, slot, dragged.item),
    );

    return after.id == before.id ? null : after;
  }

  // While an item is dragged, why it cannot go to the slot. Otherwise whether
  // the weapon cannot be used now, or the ammunition is of no use to the bow.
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

    if (_unusableText(item) case final text?) return text;

    final bow = _character.equippedBow;

    return item is AmmunitionStack && bow != null && !_isOfUse(bow, item)
        ? l10n.ammunitionMisfit
        : null;
  }

  bool _isOfUse(RangedWeapon bow, AmmunitionStack stack) =>
      bow.ammunitionType == null || bow.fits(stack);
}
