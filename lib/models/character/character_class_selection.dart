//lib/models/character/character_class_selection.dart

import 'package:da_roller/data/weapon_groups.dart';

class CharacterClassSelection {
  /// Additional weapon groups selected by the player.
  /// Does not include groups granted automatically by the class.
  final List<WeaponGroup> additionalWeaponGroups;

  /// Selected options for class powers, keyed by ClassPower.id.
  ///
  /// Example:
  /// {
  ///   'warrior_initial_talents': ['archery_style', 'two_handed_style'],
  ///   'rogue_initial_talent': ['scouting'],
  /// }
  final Map<String, List<String>> powerSelections;

  CharacterClassSelection({
    List<WeaponGroup> additionalWeaponGroups = const [],
    Map<String, List<String>> powerSelections = const {},
  }) : additionalWeaponGroups = List.unmodifiable(additionalWeaponGroups),
       powerSelections = Map.unmodifiable({
         for (final entry in powerSelections.entries)
           entry.key: List<String>.unmodifiable(entry.value),
       });

  List<String> selectionsFor(String powerId) {
    return powerSelections[powerId] ?? const [];
  }

  CharacterClassSelection copyWith({
    List<WeaponGroup>? additionalWeaponGroups,
    Map<String, List<String>>? powerSelections,
  }) {
    return CharacterClassSelection(
      additionalWeaponGroups:
          additionalWeaponGroups ?? this.additionalWeaponGroups,
      powerSelections: powerSelections ?? this.powerSelections,
    );
  }
}
