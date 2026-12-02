//lib/widgets/character/weapon_proficiencies_section/weapon_proficiencies_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';

import 'package:da_roller/widgets/character/common/placeholder_section.dart';

class WeaponProficienciesSection extends StatelessWidget {
  final List<WeaponGroup> proficiencies;

  const WeaponProficienciesSection({super.key, required this.proficiencies});

  @override
  Widget build(BuildContext context) {
    if (proficiencies.isEmpty) {
      return const PlaceholderSection(text: 'No weapon proficiencies');
    }

    final languageCode = Localizations.localeOf(context).languageCode;
    final translations =
        weaponGroupNameTranslations[languageCode] ??
        weaponGroupNameTranslations['en']!;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: proficiencies.map((group) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF242424),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF383838)),
          ),
          child: Text(
            translations[group] ?? group.name,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        );
      }).toList(),
    );
  }
}
