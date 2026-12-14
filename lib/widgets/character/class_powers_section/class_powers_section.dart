//lib/widgets/character/class_powers_section/class_powers_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/widgets/character/common/described_chip.dart';

// Class powers on the character sheet, one chip each. A stunt type power
// shows the chosen type after its name. The tooltip gives the description.
class ClassPowersSection extends StatelessWidget {
  final List<ClassPower> powers;

  // Holds the stunt type chosen for each stunt type power.
  final CharacterClassSelection classSelection;

  const ClassPowersSection({
    super.key,
    required this.powers,
    required this.classSelection,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: powers.map((power) {
        final name = getClassPowerName(power.textId, languageCode);
        final stuntType = power.type == ClassPowerType.stuntType
            ? classSelection.selectionsFor(power.id).firstOrNull
            : null;

        return DescribedChip(
          key: ValueKey('class-power-${power.id}'),
          label: stuntType == null
              ? name
              : '$name: ${getStuntTypeName(stuntType, languageCode)}',
          title: name,
          description: getClassPowerDescription(power.textId, languageCode),
        );
      }).toList(),
    );
  }
}
