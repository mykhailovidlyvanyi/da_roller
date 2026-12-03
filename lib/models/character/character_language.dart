//lib/models/character/character_language.dart

import 'package:da_roller/models/character/character_language_source.dart';

class CharacterLanguage {
  final String languageId;
  final List<CharacterLanguageSource> sources;

  const CharacterLanguage({required this.languageId, this.sources = const []});

  bool get canSpeak => sources.any((source) => source.canSpeak);

  bool get canRead => sources.any((source) => source.canRead);

  CharacterLanguage copyWith({List<CharacterLanguageSource>? sources}) {
    return CharacterLanguage(
      languageId: languageId,
      sources: sources ?? this.sources,
    );
  }
}
