//lib/models/language/language.dart

class Language {
  final String id;

  const Language({required this.id});

  bool get canSpeak => id != 'ancient_tevene';

  bool get canRead => id != 'elven';
}
