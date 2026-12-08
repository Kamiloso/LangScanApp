import 'package:domain/entities/language.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/utils/ui/text/english_translation.dart';
import 'package:presentation/utils/ui/text/polish_translation.dart';

class AccountViewModel extends ChangeNotifier {
  Language _native = Language.english;
  final List<LearningLanguage> _learning = [
    const LearningLanguage(language: Language.german, level: CefrLevel.a2),
  ];

  Language get nativeLanguage => _native;
  List<LearningLanguage> get learning => List.unmodifiable(_learning);

  List<Language> get availableToAdd => Language.learnable
      .where((l) =>
          l != _native && !_learning.any((x) => x.language == l))
      .toList();

  /// The native language is also the interface language.
  void setNative(Language language) {
    if (!Language.nativeOptions.contains(language) || _native == language) {
      return;
    }
    _native = language;
    AppText.syncLanguage(
      language == Language.polish ? PolishTranslation() : EnglishTranslation(),
    );
    notifyListeners();
  }

  void addLearning(Language language) {
    if (_learning.any((l) => l.language == language)) return;
    _learning.add(LearningLanguage(language: language, level: CefrLevel.a1));
    notifyListeners();
  }

  /// At least one language to learn always stays.
  void removeLearning(Language language) {
    if (_learning.length <= 1) return;
    _learning.removeWhere((l) => l.language == language);
    notifyListeners();
  }

  void setLevel(Language language, CefrLevel level) {
    final i = _learning.indexWhere((l) => l.language == language);
    if (i == -1) return;
    _learning[i] = _learning[i].copyWith(level: level);
    notifyListeners();
  }

  Future<void> logout() async {
    // TODO: call the sign-out use case (Google sign-out + clear session)
    // and navigate to the login screen.
  }
}