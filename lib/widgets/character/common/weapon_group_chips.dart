//lib/widgets/character/common/weapon_group_chips.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/l10n/l10n.dart';

// Weapon groups as chips, used on the Class step and at level up.
//
// A group the character knows already shows checked and disabled, with a
// tooltip that tells why. Other groups are chosen with a tap and returned
// with another one.
class WeaponGroupChips extends StatelessWidget {
  // Groups in the order they are shown.
  final List<WeaponGroup> groups;

  final Set<WeaponGroup> knownGroups;
  final Set<WeaponGroup> selectedGroups;

  // Null disables every chip, for example while the dice roll.
  final ValueChanged<WeaponGroup>? onToggle;

  // Prefix of the chip keys, followed by the group name.
  final String keyPrefix;

  // Tells why the chips are disabled when onToggle is null.
  final String? disabledTooltip;

  const WeaponGroupChips({
    super.key,
    required this.groups,
    this.knownGroups = const {},
    this.selectedGroups = const {},
    required this.onToggle,
    this.keyPrefix = 'weapon-group-',
    this.disabledTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final onToggle = this.onToggle;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: groups.map((group) {
        final isKnown = knownGroups.contains(group);

        final chip = FilterChip(
          key: ValueKey('$keyPrefix${group.name}'),
          label: Text(getWeaponGroupName(group, languageCode)),
          selected: isKnown || selectedGroups.contains(group),
          onSelected: isKnown || onToggle == null
              ? null
              : (_) => onToggle(group),
        );

        final tooltip = isKnown
            ? context.l10n.weaponGroupKnown
            : onToggle == null
            ? disabledTooltip
            : null;

        if (tooltip == null) return chip;

        return Tooltip(message: tooltip, child: chip);
      }).toList(),
    );
  }
}
