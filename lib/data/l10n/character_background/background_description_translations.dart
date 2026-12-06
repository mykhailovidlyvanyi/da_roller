//lib/data/l10n/character_background/background_description_translations.dart

import 'package:da_roller/data/l10n/character_background/background_descriptions_en.dart';
import 'package:da_roller/data/l10n/character_background/background_descriptions_uk.dart';

// Background descriptions by language. Each language lives in its own file
// because the texts are long.
const Map<String, Map<String, String>> backgroundDescriptionTranslations = {
  'en': backgroundDescriptionsEn,
  'uk': backgroundDescriptionsUk,
};

// Returns the background description for the language, falling back to
// English, then to an empty text.
String getBackgroundDescription(String backgroundId, String languageCode) {
  return backgroundDescriptionTranslations[languageCode]?[backgroundId] ??
      backgroundDescriptionTranslations['en']?[backgroundId] ??
      '';
}
