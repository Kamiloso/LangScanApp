import 'package:domain/entities/repetition_schedule.dart';
import 'package:flutter/material.dart';

class RepetitionViewModel extends ChangeNotifier {
  RepetitionViewModel({List<RepetitionSchedule>? initial})
      : _schedules = initial ?? _demo();

  final List<RepetitionSchedule> _schedules;
  String _query = '';
  String? _selectedId;

  String get query => _query;
  String? get selectedId => _selectedId;

  List<RepetitionSchedule> get schedules {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(_schedules);
    return _schedules
        .where((s) =>
            s.name.toLowerCase().contains(q) ||
            s.setNames.any((n) => n.toLowerCase().contains(q)))
        .toList();
  }

  RepetitionSchedule? get selected {
    for (final s in _schedules) {
      if (s.id == _selectedId) return s;
    }
    return null;
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void select(String id) {
    _selectedId = _selectedId == id ? null : id;
    notifyListeners();
  }

  void _replace(String id, RepetitionSchedule Function(RepetitionSchedule) fn) {
    final i = _schedules.indexWhere((s) => s.id == id);
    if (i == -1) return;
    _schedules[i] = fn(_schedules[i]);
    notifyListeners();
  }

  void togglePause(String id) => _replace(id, (s) {
        final now = DateTime.now();
        return s.isPaused ? s.resume(now) : s.pause(now);
      });

  void restart(String id) =>
      _replace(id, (s) => s.restart(DateTime.now()));

  /// Wywołaj po ukończeniu aktywności z powtórki (strona główna).
  /// TODO: przyznać punkty kotu (z dziennym limitem).
  void completeRepetition(String id) =>
      _replace(id, (s) => s.completeRepetition(DateTime.now()));

  void delete(String id) {
    _schedules.removeWhere((s) => s.id == id);
    if (_selectedId == id) _selectedId = null;
    notifyListeners();
  }

  static List<RepetitionSchedule> _demo() {
    final now = DateTime.now();
    return [
      RepetitionSchedule(
        id: '1',
        name: 'Zaplanowana powtórka 1',
        setNames: const ['Fiszki z 5 rozdziału podręcznik'],
        flashcardCount: 15,
        variant: ScheduleVariant.longTerm,
        intervals: RepetitionSchedule.intervalsFor(ScheduleVariant.longTerm),
        dayZero: now.subtract(const Duration(days: 2)),
      ),
      RepetitionSchedule(
        id: '2',
        name: 'Zaplanowana powtórka 2',
        setNames: const ['Fiszki z 5 rozdziału podręcznik'],
        flashcardCount: 15,
        variant: ScheduleVariant.shortTerm,
        intervals: RepetitionSchedule.intervalsFor(ScheduleVariant.shortTerm),
        dayZero: now,
        status: ScheduleStatus.paused,
        pausedAt: now,
      ),
    ];
  }
}