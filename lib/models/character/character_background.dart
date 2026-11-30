//lib/models/character/character_background.dart

import 'background_resistance.dart';

class CharacterBackground {
  final String name;
  final String description;

  // Races allowed to select this background.
  final List<String> availableRaces;

  // Optional benefits: choose one.
  final List<String> backgroundBonusAttributeChooseOne;
  final List<String> backgroundBonusFocusChooseOne;
  final List<String> backgroundClassChooseOne;
  final List<String> backgroundBonusCasteChooseOne;

  // Optional benefits: choose all or none.
  final List<String> backgroundBonusLanguageChooseAll;

  // Optional resistances.
  final List<BackgroundResistance> backgroundBonusResistance;

  // Race-specific optional benefits: choose one.
  final Map<String, List<String>> raceSpecificBackgroundBonusAttributeChooseOne;
  final Map<String, List<String>> raceSpecificBackgroundBonusFocusChooseOne;
  final Map<String, List<String>> raceSpecificBackgroundClassChooseOne;
  final Map<String, List<String>> raceSpecificBackgroundBonusCasteChooseOne;

  // Race-specific optional languages: choose all or none.
  final Map<String, List<String>> raceSpecificBackgroundBonusLanguageChooseAll;

  // Race-specific resistances.
  final Map<String, List<BackgroundResistance>>
  raceSpecificBackgroundBonusResistance;

  final List<String> availableGenders;

  const CharacterBackground({
    required this.name,
    required this.description,
    required this.availableRaces,
    this.backgroundBonusAttributeChooseOne = const [],
    this.backgroundBonusFocusChooseOne = const [],
    this.backgroundClassChooseOne = const [],
    this.backgroundBonusCasteChooseOne = const [],
    this.backgroundBonusLanguageChooseAll = const [],
    this.backgroundBonusResistance = const [],
    this.raceSpecificBackgroundBonusAttributeChooseOne = const {},
    this.raceSpecificBackgroundBonusFocusChooseOne = const {},
    this.raceSpecificBackgroundClassChooseOne = const {},
    this.raceSpecificBackgroundBonusCasteChooseOne = const {},
    this.raceSpecificBackgroundBonusLanguageChooseAll = const {},
    this.raceSpecificBackgroundBonusResistance = const {},
    this.availableGenders = const [],
  });

  // Optional benefits: choose one.
  List<String> getBackgroundBonusAttributeChooseOneForRace(String race) {
    return [
      ...backgroundBonusAttributeChooseOne,
      ...(raceSpecificBackgroundBonusAttributeChooseOne[race] ?? []),
    ];
  }

  List<String> getBackgroundBonusFocusChooseOneForRace(String race) {
    return [
      ...backgroundBonusFocusChooseOne,
      ...(raceSpecificBackgroundBonusFocusChooseOne[race] ?? []),
    ];
  }

  List<String> getBackgroundClassChooseOneForRace(String race) {
    return [
      ...backgroundClassChooseOne,
      ...(raceSpecificBackgroundClassChooseOne[race] ?? []),
    ];
  }

  List<String> getBackgroundBonusCasteChooseOneForRace(String race) {
    return [
      ...backgroundBonusCasteChooseOne,
      ...(raceSpecificBackgroundBonusCasteChooseOne[race] ?? []),
    ];
  }

  // Optional languages: choose all or none.
  List<String> getBackgroundBonusLanguageChooseAllForRace(String race) {
    return [
      ...backgroundBonusLanguageChooseAll,
      ...(raceSpecificBackgroundBonusLanguageChooseAll[race] ?? []),
    ];
  }

  // Resistances.
  List<BackgroundResistance> getBackgroundBonusResistanceForRace(String race) {
    return [
      ...backgroundBonusResistance,
      ...(raceSpecificBackgroundBonusResistance[race] ?? []),
    ];
  }

  bool isAvailableForRace(String race) {
    return availableRaces.contains(race);
  }

  bool isAvailableForGender(String gender) {
    return availableGenders.isEmpty || availableGenders.contains(gender);
  }
}
