//lib/models/character/character_language.dart

import 'package:da_roller/models/character/character_language_source.dart';
import 'package:da_roller/data/language/languages.dart';
import 'package:da_roller/models/language/language.dart';

class CharacterLanguage {
  final String languageId;
  final List<CharacterLanguageSource> sources;

  const CharacterLanguage({required this.languageId, this.sources = const []});

  bool get canSpeak => _language.canSpeak;

  bool get canRead => _language.canRead;

  Language get _language =>
      languages.firstWhere((language) => language.id == languageId);

  CharacterLanguage copyWith({List<CharacterLanguageSource>? sources}) {
    return CharacterLanguage(
      languageId: languageId,
      sources: sources ?? this.sources,
    );
  }
}
