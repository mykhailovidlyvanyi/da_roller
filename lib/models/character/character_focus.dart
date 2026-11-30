//lib/models/character/character_focus.dart

class CharacterFocus {
  final String id;
  final String name;
  final String attribute;

  final bool requiresGreyWarden;
  final List<String> requiredRaces;
  final bool requiresTranquil;

  const CharacterFocus({
    required this.id,
    required this.name,
    required this.attribute,
    this.requiresGreyWarden = false,
    this.requiredRaces = const [],
    this.requiresTranquil = false,
  });

  String get displayName => '$attribute ($name)';

  bool isAvailableFor({
    required String race,
    required bool isGreyWarden,
    required bool isTranquil,
  }) {
    if (requiresGreyWarden && !isGreyWarden) {
      return false;
    }

    if (requiredRaces.isNotEmpty &&
        !requiredRaces.contains(race) &&
        !(requiresTranquil && isTranquil)) {
      return false;
    }

    return true;
  }
}
