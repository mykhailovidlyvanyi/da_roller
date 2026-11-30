//lib/models/character/character_background.dart

class CharacterBackground {
  final String name;
  final String description;

  // Races allowed to select this background.
  final List<String> availableRaces;

  // Optional benefits: choose one.
  final List<String> backgroundBonusAttributeChooseOne;
  final List<String> backgroundBonusFocusChooseOne;
  final List<String> backgroundClassChooseOne;

  // Optional languages: choose all or none.
  final List<String> backgroundBonusLanguageChooseAll;

  // Race-specific optional benefits: choose one.
  final Map<String, List<String>> raceSpecificBackgroundBonusAttributeChooseOne;
  final Map<String, List<String>> raceSpecificBackgroundBonusFocusChooseOne;
  final Map<String, List<String>> raceSpecificBackgroundClassChooseOne;

  // Race-specific optional languages: choose all or none.
  final Map<String, List<String>> raceSpecificBackgroundBonusLanguageChooseAll;

  const CharacterBackground({
    required this.name,
    required this.description,
    required this.availableRaces,
    this.backgroundBonusAttributeChooseOne = const [],
    this.backgroundBonusFocusChooseOne = const [],
    this.backgroundClassChooseOne = const [],
    this.backgroundBonusLanguageChooseAll = const [],
    this.raceSpecificBackgroundBonusAttributeChooseOne = const {},
    this.raceSpecificBackgroundBonusFocusChooseOne = const {},
    this.raceSpecificBackgroundClassChooseOne = const {},
    this.raceSpecificBackgroundBonusLanguageChooseAll = const {},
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

  // Optional languages: choose all or none.
  List<String> getBackgroundBonusLanguageChooseAllForRace(String race) {
    return [
      ...backgroundBonusLanguageChooseAll,
      ...(raceSpecificBackgroundBonusLanguageChooseAll[race] ?? []),
    ];
  }

  bool isAvailableForRace(String race) {
    return availableRaces.contains(race);
  }
}
