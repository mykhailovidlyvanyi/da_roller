//lib/widgets/character/inventory/catalog_item_picker.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/services/inventory_catalog_service.dart';

/// Items of the catalog shown under one title, such as a weapon group.
class CatalogGroup<T> {
  /// Null for a list without groups.
  final String? title;
  final List<T> items;

  const CatalogGroup({this.title, required this.items});
}

/// What the player picked: a catalog item, or a custom item to create.
class CatalogPick<T> {
  /// Null when the player chose to create a custom item.
  final T? item;

  const CatalogPick.item(T this.item);

  const CatalogPick.custom() : item = null;

  bool get isCustom => item == null;
}

/// A dialog that lists the catalog items of one type, with a search
/// field. No prices are shown: the GM names them.
class CatalogItemPicker<T> extends StatefulWidget {
  final String title;
  final List<CatalogGroup<T>> groups;
  final String Function(T item) nameOf;

  /// A short line under the name, such as the damage or armor rating.
  final String Function(T item) statsOf;

  /// Why the item may not suit the character, or null. Shown as a warning
  /// icon; the item can still be picked.
  final String? Function(T item) warningOf;

  const CatalogItemPicker({
    super.key,
    required this.title,
    required this.groups,
    required this.nameOf,
    required this.statsOf,
    required this.warningOf,
  });

  static Future<CatalogPick<T>?> show<T>(
    BuildContext context, {
    required String title,
    required List<CatalogGroup<T>> groups,
    required String Function(T item) nameOf,
    required String Function(T item) statsOf,
    String? Function(T item)? warningOf,
  }) {
    return showDialog<CatalogPick<T>>(
      context: context,
      builder: (_) => CatalogItemPicker<T>(
        title: title,
        groups: groups,
        nameOf: nameOf,
        statsOf: statsOf,
        warningOf: warningOf ?? (_) => null,
      ),
    );
  }

  @override
  State<CatalogItemPicker<T>> createState() => _CatalogItemPickerState<T>();
}

class _CatalogItemPickerState<T> extends State<CatalogItemPicker<T>> {
  String _query = '';

  List<CatalogGroup<T>> get _visibleGroups => [
    for (final group in widget.groups)
      if (group.items
              .where(
                (item) => InventoryCatalogService.matchesQuery(
                  widget.nameOf(item),
                  _query,
                ),
              )
              .toList()
          case final items when items.isNotEmpty)
        CatalogGroup(title: group.title, items: items),
  ];

  Widget _buildGroupTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildItem(T item) {
    final warning = widget.warningOf(item);
    final stats = widget.statsOf(item);

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        widget.nameOf(item),
        style: const TextStyle(color: AppColors.foreground, fontSize: 14),
      ),
      subtitle: stats.isEmpty
          ? null
          : Text(
              stats,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
      trailing: warning == null
          ? const Icon(Icons.chevron_right, color: AppColors.muted)
          : Tooltip(
              message: warning,
              child: const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warning,
                size: 20,
              ),
            ),
      onTap: () => Navigator.pop(context, CatalogPick<T>.item(item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = MediaQuery.of(context).size;
    final groups = _visibleGroups;

    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: Text(
        widget.title,
        style: const TextStyle(color: AppColors.foreground, fontSize: 18),
      ),
      content: SizedBox(
        width: (size.width - 128).clamp(160.0, 512.0),
        height: (size.height * 0.6).clamp(200.0, 560.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('catalog-search'),
              autofocus: false,
              style: const TextStyle(color: AppColors.foreground, fontSize: 14),
              decoration: InputDecoration(
                hintText: l10n.searchCatalog,
                hintStyle: const TextStyle(color: AppColors.faint),
                prefixIcon: const Icon(Icons.search, color: AppColors.muted),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: groups.isEmpty
                  ? Center(
                      child: Text(
                        l10n.nothingFound,
                        style: const TextStyle(color: AppColors.faint),
                      ),
                    )
                  : ListView(
                      children: [
                        for (final group in groups) ...[
                          if (group.title != null)
                            _buildGroupTitle(group.title!),
                          ...group.items.map(_buildItem),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton.icon(
          key: const ValueKey('catalog-create-custom'),
          onPressed: () => Navigator.pop(context, CatalogPick<T>.custom()),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: Text(l10n.createCustomItem),
          style: TextButton.styleFrom(foregroundColor: AppColors.action),
        ),
      ],
    );
  }
}
