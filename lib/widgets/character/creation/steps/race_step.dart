//lib/widgets/character/creation/steps/race_step.dart

import 'package:material_ui/material_ui.dart';

class RaceStep extends StatelessWidget {
  final String selectedRace;
  final ValueChanged<String> onSelectRace;

  const RaceStep({
    super.key,
    required this.selectedRace,
    required this.onSelectRace,
  });

  static const List<String> races = ['Dwarf', 'Human', 'Qunari', 'Elf'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: races.map((race) {
        final isSelected = selectedRace == race;

        return ListTile(
          title: Text(race),
          selected: isSelected,
          trailing: isSelected ? const Icon(Icons.check) : null,
          onTap: () => onSelectRace(race),
        );
      }).toList(),
    );
  }
}
