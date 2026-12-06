//lib/widgets/character/creation/steps/gender_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/genders.dart';
import 'package:da_roller/data/l10n/character_gender/character_gender_translations.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_option_list.dart';

class GenderStep extends StatelessWidget {
  final String selectedGender;
  final ValueChanged<String> onSelectGender;

  const GenderStep({
    super.key,
    required this.selectedGender,
    required this.onSelectGender,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return CreationOptionList(
      options: genders
          .map(
            (gender) => CreationOption(
              id: gender.id,
              label: getCharacterGenderName(gender.id, languageCode),
            ),
          )
          .toList(),
      selectedId: selectedGender,
      onSelect: onSelectGender,
    );
  }
}
