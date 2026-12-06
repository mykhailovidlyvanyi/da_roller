//lib/widgets/character/creation/steps/creation_option_list.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';

// One choice of a creation step: the stored id and the shown label.
class CreationOption {
  final String id;
  final String label;

  const CreationOption({required this.id, required this.label});
}

// A list of options where one can be selected, marked with a check icon.
// Shared by the creation steps that pick a single value. It does not scroll
// by itself: CreationListDetailsLayout scrolls it.
class CreationOptionList extends StatelessWidget {
  final List<CreationOption> options;
  final String selectedId;
  final ValueChanged<String> onSelect;
  // Falls back to a generic message when null.
  final String? emptyMessage;

  const CreationOptionList({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onSelect,
    this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(emptyMessage ?? context.l10n.noOptionsAvailable),
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: options.map((option) {
        final isSelected = selectedId == option.id;

        return ListTile(
          title: Text(option.label),
          selected: isSelected,
          trailing: isSelected ? const Icon(Icons.check) : null,
          onTap: () => onSelect(option.id),
        );
      }).toList(),
    );
  }
}
