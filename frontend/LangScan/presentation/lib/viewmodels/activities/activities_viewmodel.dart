import 'package:domain/entities/flashcard.dart';
import 'package:domain/entities/language.dart';
import 'package:flutter/material.dart';

enum ActivityKind {
  typeWord,
  browseCards,
  squares,
  crossword,
  memory;

  static const activities = [typeWord, browseCards];
  static const games = [squares, crossword, memory];

  bool get isGame => games.contains(this);

  int get minCards => switch (this) {
        ActivityKind.typeWord => 1,
        ActivityKind.browseCards => 1,
        ActivityKind.squares => 5,
        ActivityKind.crossword => 5,
        ActivityKind.memory => 8, // smallest board 4x4
      };
}

class ActivitiesViewModel extends ChangeNotifier {
  ActivityKind? _kind;
  final Set<String> _setIds = {};
  int? _timeLimitMinutes;

  ActivityKind? get kind => _kind;
  int? get timeLimitMinutes => _timeLimitMinutes;
  bool isSetSelected(String id) => _setIds.contains(id);

  void selectKind(ActivityKind kind) {
    _kind = _kind == kind ? null : kind;
    notifyListeners();
  }

  void setTimeLimit(int? minutes) {
    _timeLimitMinutes = minutes;
    notifyListeners();
  }

  /// Language of the already chosen sets - all sets must share it.
  Language? languageLock(List<FlashcardSet> all) {
    for (final s in all) {
      if (_setIds.contains(s.id)) return s.language;
    }
    return null;
  }

  void toggleSet(FlashcardSet set, List<FlashcardSet> all) {
    if (_setIds.contains(set.id)) {
      _setIds.remove(set.id);
    } else {
      final lock = languageLock(all);
      if (lock != null && lock != set.language) return;
      _setIds.add(set.id);
    }
    notifyListeners();
  }

  List<FlashcardSet> chosen(List<FlashcardSet> all) =>
      all.where((s) => _setIds.contains(s.id)).toList();

  /// Squares accepts only single-word flashcards.
  int eligibleCards(List<FlashcardSet> all) {
    final cards = chosen(all).expand((s) => s.cards);
    if (_kind == ActivityKind.squares) {
      return cards.where((c) => !c.word.trim().contains(' ')).length;
    }
    return cards.length;
  }

  bool canStart(List<FlashcardSet> all) =>
      _kind != null &&
      _setIds.isNotEmpty &&
      eligibleCards(all) >= _kind!.minCards;
}