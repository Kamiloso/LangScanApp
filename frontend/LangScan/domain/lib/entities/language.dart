enum Language {
  english('en', 'English'),
  polish('pl', 'Polski'),
  spanish('es', 'Español'),
  german('de', 'Deutsch'),
  french('fr', 'Français'),
  italian('it', 'Italiano');

  final String code;
  final String nativeName;
  const Language(this.code, this.nativeName);

  static const learnable = [english, spanish, german, french, italian];
  static const nativeOptions = [english, polish];
}

enum CefrLevel {
  a1, a2, b1, b2, c1, c2;
  String get label => name.toUpperCase();
}

class LearningLanguage {
  final Language language;
  final CefrLevel level;
  const LearningLanguage({required this.language, required this.level});

  LearningLanguage copyWith({CefrLevel? level}) =>
      LearningLanguage(language: language, level: level ?? this.level);
}