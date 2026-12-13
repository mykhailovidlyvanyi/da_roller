//lib/widgets/character/weapon_proficiencies_section/weapon_proficiencies_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';

import 'package:da_roller/widgets/character/common/placeholder_section.dart';

class WeaponProficienciesSection extends StatelessWidget {
  final List<WeaponGroup> proficiencies;

  const WeaponProficienciesSection({super.key, required this.proficiencies});

  @override
  Widget build(BuildContext context) {
    if (proficiencies.isEmpty) {
      return PlaceholderSection(text: context.l10n.noWeaponProficiencies);
    }

    final languageCode = context.l10n.localeName;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: proficiencies.map((group) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            getWeaponGroupName(group, languageCode),
            style: const TextStyle(color: AppColors.secondary, fontSize: 13),
          ),
        );
      }).toList(),
    );
  }
}
