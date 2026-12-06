//lib/widgets/character/creation/steps/race_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/races.dart';
import 'package:da_roller/data/l10n/character_race/character_race_translations.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_option_list.dart';

class RaceStep extends StatelessWidget {
  final String selectedRace;
  final ValueChanged<String> onSelectRace;

  const RaceStep({
    super.key,
    required this.selectedRace,
    required this.onSelectRace,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return CreationOptionList(
      options: races
          .map(
            (race) => CreationOption(
              id: race.id,
              label: getCharacterRaceName(race.nameId, languageCode),
            ),
          )
          .toList(),
      selectedId: selectedRace,
      onSelect: onSelectRace,
    );
  }
}
