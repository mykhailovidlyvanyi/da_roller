//lib/models/character/character_background.dart

class CharacterBackground {
  final String name;
  final String description;

  // Races allowed to select this background.
  final List<String> availableRaces;

  // Benefits received by every race.
  final List<String> benefits;

  // Additional guaranteed benefits depending on race.
  final Map<String, List<String>> raceSpecificBenefits;

  // Benefits the player can choose one from.
  final List<String> possibleAdditionalBenefits;

  // Additional choices depending on race.
  final Map<String, List<String>> raceSpecificPossibleAdditionalBenefits;

  const CharacterBackground({
    required this.name,
    required this.description,
    required this.availableRaces,
    this.benefits = const [],
    this.raceSpecificBenefits = const {},
    this.possibleAdditionalBenefits = const [],
    this.raceSpecificPossibleAdditionalBenefits = const {},
  });

  List<String> getBenefitsForRace(String race) {
    return [...benefits, ...raceSpecificBenefits[race] ?? []];
  }

  List<String> getPossibleAdditionalBenefitsForRace(String race) {
    return [
      ...possibleAdditionalBenefits,
      ...raceSpecificPossibleAdditionalBenefits[race] ?? [],
    ];
  }

  bool isAvailableForRace(String race) {
    return availableRaces.contains(race);
  }
}
