//lib/widgets/character/creation/steps/class_step.dart

import 'package:material_ui/material_ui.dart';

class ClassStep extends StatelessWidget {
  final List<String> availableClasses;
  final String selectedClass;
  final ValueChanged<String> onSelectClass;

  const ClassStep({
    super.key,
    required this.availableClasses,
    required this.selectedClass,
    required this.onSelectClass,
  });

  @override
  Widget build(BuildContext context) {
    if (availableClasses.isEmpty) {
      return const Center(child: Text('No classes available.'));
    }

    return ListView(
      children: availableClasses.map((characterClass) {
        final isSelected = selectedClass == characterClass;

        return ListTile(
          title: Text(characterClass),
          selected: isSelected,
          leading: Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
          ),
          trailing: isSelected ? const Icon(Icons.check) : null,
          onTap: () => onSelectClass(characterClass),
        );
      }).toList(),
    );
  }
}
