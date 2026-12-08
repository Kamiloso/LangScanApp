import 'package:domain/entities/flashcard.dart';
import 'package:domain/entities/language.dart';
import 'package:flutter/material.dart';

class FlashcardsViewModel extends ChangeNotifier {
  FlashcardsViewModel({List<FlashcardSet>? initial})
      : _sets = initial ?? _demo();

  final List<FlashcardSet> _sets;
  String _query = '';
  String? _selectedSetId;
  String? _selectedCardId;

  String? get selectedSetId => _selectedSetId;
  String? get selectedCardId => _selectedCardId;

  /// All sets, unfiltered (used by activities).
  List<FlashcardSet> get allSets => List.unmodifiable(_sets);

  /// Filtered by name or language.
  List<FlashcardSet> get sets {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return allSets;
    return _sets
        .where((s) =>
            s.name.toLowerCase().contains(q) ||
            s.language.nativeName.toLowerCase().contains(q))
        .toList();
  }

  FlashcardSet? get selectedSet {
    for (final s in _sets) {
      if (s.id == _selectedSetId) return s;
    }
    return null;
  }

  Flashcard? get selectedCard {
    final set = selectedSet;
    if (set == null) return null;
    for (final c in set.cards) {
      if (c.id == _selectedCardId) return c;
    }
    return null;
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void selectSet(String id) {
    _selectedSetId = _selectedSetId == id ? null : id;
    _selectedCardId = null;
    notifyListeners();
  }

  void selectCard(String? id) {
    _selectedCardId = id;
    notifyListeners();
  }

  void createSet(String name, Language language) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _sets.add(FlashcardSet(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
      language: language,
    ));
    notifyListeners();
  }

  void deleteSet(String id) {
    _sets.removeWhere((s) => s.id == id);
    if (_selectedSetId == id) {
      _selectedSetId = null;
      _selectedCardId = null;
    }
    notifyListeners();
  }

  void _updateSelectedCard(Flashcard Function(Flashcard) fn) {
    final setIndex = _sets.indexWhere((s) => s.id == _selectedSetId);
    if (setIndex == -1) return;
    final set = _sets[setIndex];
    final cards = [
      for (final c in set.cards) c.id == _selectedCardId ? fn(c) : c
    ];
    _sets[setIndex] = set.copyWith(cards: cards);
    notifyListeners();
  }

  void setMastery(Mastery mastery) =>
      _updateSelectedCard((c) => c.copyWith(mastery: mastery));

  void editCard({
    required String translation,
    required String definition,
    required String example,
  }) =>
      _updateSelectedCard((c) => c.copyWith(
            translation: translation,
            definition: definition,
            example: example,
          ));

  void restoreCard() => _updateSelectedCard((c) => c.restored());

  void deleteCard() {
    final setIndex = _sets.indexWhere((s) => s.id == _selectedSetId);
    if (setIndex == -1) return;
    final set = _sets[setIndex];
    _sets[setIndex] = set.copyWith(
      cards: set.cards.where((c) => c.id != _selectedCardId).toList(),
    );
    _selectedCardId = null;
    notifyListeners();
  }

  static List<FlashcardSet> _demo() => [
        FlashcardSet(
          id: 's1',
          name: 'Fiszki z 5 rozdziału podręcznik',
          language: Language.english,
          cards: [
            Flashcard(
              id: 'c1',
              word: 'gallantry',
              translation: 'odwaga',
              definition:
                  'the quality of being brave when something is difficult or dangerous',
              example: 'He was awarded a gallantry medal for saving life at sea.',
              mastery: Mastery.challenging,
            ),
            Flashcard(
              id: 'c2',
              word: 'harbour',
              translation: 'port',
              definition: 'an area of water next to land where ships can stay',
              example: 'The boats returned to the harbour before the storm.',
            ),
            Flashcard(
              id: 'c3',
              word: 'lighthouse',
              translation: 'latarnia morska',
              definition: 'a tower with a bright light that guides ships',
              example: 'We climbed to the top of the lighthouse.',
              mastery: Mastery.fluent,
            ),
          ],
        ),
        const FlashcardSet(
          id: 's2',
          name: 'Jedzenie',
          language: Language.german,
        ),
      ];
}