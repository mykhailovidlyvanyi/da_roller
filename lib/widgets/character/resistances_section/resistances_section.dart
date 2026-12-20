//lib/widgets/character/resistances_section/resistances_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/resistance/resistance_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/background_resistance.dart';
import 'package:da_roller/widgets/character/common/described_chip.dart';

// Resistances from the Background, one chip each with the bonus, such as
// "Magic +2". The tooltip says which tests the bonus applies to. The app does
// not know what a test resists, so the player turns the chip on before one.
class ResistancesSection extends StatelessWidget {
  final List<BackgroundResistance> resistances;

  // The resistance that counts for the next test, or null.
  final String? activeId;
  final ValueChanged<String?> onActiveChanged;

  const ResistancesSection({
    super.key,
    required this.resistances,
    required this.activeId,
    required this.onActiveChanged,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: resistances.map((resistance) {
        final name = getResistanceName(resistance.id, languageCode);
        final bonus = resistance.bonus;
        final label = '$name ${bonus >= 0 ? '+$bonus' : '$bonus'}';

        return DescribedChip(
          key: ValueKey('resistance-${resistance.id}'),
          label: label,
          title: label,
          description:
              '${getResistanceDescription(resistance.id, languageCode)}\n\n'
              '${context.l10n.resistanceHint}',
          isSelected: resistance.id == activeId,
          onSelected: (isOn) => onActiveChanged(isOn ? resistance.id : null),
        );
      }).toList(),
    );
  }
}
