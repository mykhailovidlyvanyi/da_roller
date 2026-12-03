//lib/models/character/background_language_benefit.dart

class BackgroundLanguageBenefit {
  final String languageId;
  final bool canSpeak;
  final bool canRead;

  const BackgroundLanguageBenefit({
    required this.languageId,
    this.canSpeak = true,
    this.canRead = true,
  });
}
