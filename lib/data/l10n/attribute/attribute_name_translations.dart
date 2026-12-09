//lib/data/l10n/attribute/attribute_name_translations.dart

/// Keys are lowercase attribute ids. The data stores attributes in
/// different cases (STRENGTH, Communication), so the getter normalizes them.
const Map<String, Map<String, String>> attributeNameTranslations = {
  'en': {
    'communication': 'Communication',
    'constitution': 'Constitution',
    'cunning': 'Cunning',
    'dexterity': 'Dexterity',
    'magic': 'Magic',
    'perception': 'Perception',
    'strength': 'Strength',
    'willpower': 'Willpower',
  },
  'uk': {
    'communication': 'Спілкування',
    'constitution': 'Статура',
    'cunning': 'Хитрість',
    'dexterity': 'Спритність',
    'magic': 'Магія',
    'perception': 'Сприйняття',
    'strength': 'Сила',
    'willpower': 'Сила волі',
  },
};

/// Short attribute names for compact modifiers such as +3Str. Keys are
/// lowercase attribute ids, as in [attributeNameTranslations].
const Map<String, Map<String, String>> attributeShortNameTranslations = {
  'en': {
    'communication': 'Com',
    'constitution': 'Con',
    'cunning': 'Cun',
    'dexterity': 'Dex',
    'magic': 'Mag',
    'perception': 'Per',
    'strength': 'Str',
    'willpower': 'Will',
  },
  'uk': {
    'communication': 'Спіл',
    'constitution': 'Стат',
    'cunning': 'Хитр',
    'dexterity': 'Спрт',
    'magic': 'Маг',
    'perception': 'Сприй',
    'strength': 'Сил',
    'willpower': 'Вол',
  },
};

String getAttributeShortName(String attribute, String languageCode) {
  final id = attribute.trim().toLowerCase();

  return attributeShortNameTranslations[languageCode]?[id] ??
      attributeShortNameTranslations['en']?[id] ??
      attribute;
}

String getAttributeName(String attribute, String languageCode) {
  final id = attribute.trim().toLowerCase();

  return attributeNameTranslations[languageCode]?[id] ??
      attributeNameTranslations['en']?[id] ??
      attribute;
}

/// Translates a bonus written as "Constitution +1".
String getAttributeBonusText(String bonus, String languageCode) {
  final match = RegExp(r'^\s*(.+?)\s*([+-]\d+)\s*$').firstMatch(bonus);

  if (match == null) return bonus;

  return '${getAttributeName(match.group(1)!, languageCode)} '
      '${match.group(2)}';
}
