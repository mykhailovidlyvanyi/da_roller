//lib/data/l10n/character_gender/character_gender_translations.dart

import 'package:da_roller/data/genders.dart';

const Map<String, Map<String, String>> characterGenderTranslations = {
  'en': {
    'gender.male.name': 'Male',
    'gender.female.name': 'Female',
    'gender.non_binary.name': 'Non-binary',
  },
  'uk': {
    'gender.male.name': 'Чоловіча',
    'gender.female.name': 'Жіноча',
    'gender.non_binary.name': 'Небінарна',
  },
  'pt': {
    'gender.male.name': 'Masculino',
    'gender.female.name': 'Feminino',
    'gender.non_binary.name': 'Não binário',
  },
};

// Returns the translated name of a gender id, or the id itself when the
// gender is unknown.
String getCharacterGenderName(String genderId, String languageCode) {
  final nameId = findGender(genderId)?.nameId;
  if (nameId == null) return genderId;

  return characterGenderTranslations[languageCode]?[nameId] ??
      characterGenderTranslations['en']?[nameId] ??
      genderId;
}
