//lib/widgets/character/creation/steps/creation_option_list.dart

import 'package:material_ui/material_ui.dart';

// One choice of a creation step: the stored id and the shown label.
class CreationOption {
  final String id;
  final String label;

  const CreationOption({required this.id, required this.label});
}

// A list of options where one can be selected, marked with a check icon.
// Shared by the creation steps that pick a single value.
class CreationOptionList extends StatelessWidget {
  final List<CreationOption> options;
  final String selectedId;
  final ValueChanged<String> onSelect;

  const CreationOptionList({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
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
