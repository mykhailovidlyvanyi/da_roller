//lib/widgets/character/creation/steps/race_step.dart
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/races.dart';
import 'package:da_roller/data/l10n/character_race/character_race_translations.dart';

class RaceStep extends StatelessWidget {
  final String selectedRace;
  final ValueChanged<String> onSelectRace;

  const RaceStep({
    super.key,
    required this.selectedRace,
    required this.onSelectRace,
  });

  String _getDisplayName(String nameId) {
    return characterRaceTranslations['en']?[nameId] ?? nameId;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: races.map((race) {
        final isSelected = selectedRace == race.id;

        return ListTile(
          title: Text(_getDisplayName(race.nameId)),
          selected: isSelected,
          trailing: isSelected ? const Icon(Icons.check) : null,
          onTap: () => onSelectRace(race.id),
        );
      }).toList(),
    );
  }
}
