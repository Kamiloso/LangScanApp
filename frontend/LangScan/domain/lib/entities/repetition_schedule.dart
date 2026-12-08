enum ScheduleVariant { longTerm, shortTerm, custom }

enum ScheduleStatus { active, paused }

class RepetitionSchedule {
  final String id;
  final String name;
  final List<String> setNames;
  final int flashcardCount;
  final ScheduleVariant variant;

  /// Odstępy od "dnia 0" (dla spersonalizowanego dowolne, także w godzinach).
  final List<Duration> intervals;
  final DateTime dayZero;
  final int reminderHour;
  final int reminderMinute;
  final int completedCount;

  /// Suma opóźnień - przesuwa kolejne terminy, żeby zachować odstępy.
  final Duration accumulatedDelay;
  final ScheduleStatus status;
  final DateTime? pausedAt;

  const RepetitionSchedule({
    required this.id,
    required this.name,
    required this.setNames,
    required this.flashcardCount,
    required this.variant,
    required this.intervals,
    required this.dayZero,
    this.reminderHour = 18,
    this.reminderMinute = 0,
    this.completedCount = 0,
    this.accumulatedDelay = Duration.zero,
    this.status = ScheduleStatus.active,
    this.pausedAt,
  });

  static const List<int> longTermDays = [0, 1, 2, 7, 14, 30, 60, 180];
  static const List<int> shortTermDays = [0, 1, 2, 4, 7];

  static List<Duration> intervalsFor(ScheduleVariant variant) =>
      switch (variant) {
        ScheduleVariant.longTerm =>
          longTermDays.map((d) => Duration(days: d)).toList(),
        ScheduleVariant.shortTerm =>
          shortTermDays.map((d) => Duration(days: d)).toList(),
        ScheduleVariant.custom => const [],
      };

  int get totalCount => intervals.length;
  bool get isFinished => completedCount >= intervals.length;
  bool get isPaused => status == ScheduleStatus.paused;

  DateTime? get nextDue {
    if (isFinished) return null;
    final base = DateTime(dayZero.year, dayZero.month, dayZero.day,
        reminderHour, reminderMinute);
    return base.add(intervals[completedCount]).add(accumulatedDelay);
  }

  bool isDue(DateTime now) {
    final due = nextDue;
    return due != null && !isPaused && !now.isBefore(due);
  }

  /// Zalicza powtórkę. Jeśli była spóźniona, kolejne terminy się przesuwają.
  RepetitionSchedule completeRepetition(DateTime now) {
    final due = nextDue;
    if (due == null || !isDue(now)) return this;
    return _copy(
      completedCount: completedCount + 1,
      accumulatedDelay: accumulatedDelay + now.difference(due),
    );
  }

  RepetitionSchedule pause(DateTime now) =>
      isPaused ? this : _copy(status: ScheduleStatus.paused, pausedAt: now);

  /// Po wznowieniu terminy przesuwają się o czas wstrzymania.
  RepetitionSchedule resume(DateTime now) {
    if (!isPaused) return this;
    final paused = pausedAt == null ? Duration.zero : now.difference(pausedAt!);
    return _copy(
      status: ScheduleStatus.active,
      accumulatedDelay: accumulatedDelay + paused,
      clearPausedAt: true,
    );
  }

  RepetitionSchedule restart(DateTime now) => _copy(
        completedCount: 0,
        accumulatedDelay: Duration.zero,
        dayZero: now,
        status: ScheduleStatus.active,
        clearPausedAt: true,
      );

  RepetitionSchedule _copy({
    int? completedCount,
    Duration? accumulatedDelay,
    ScheduleStatus? status,
    DateTime? dayZero,
    DateTime? pausedAt,
    bool clearPausedAt = false,
  }) =>
      RepetitionSchedule(
        id: id,
        name: name,
        setNames: setNames,
        flashcardCount: flashcardCount,
        variant: variant,
        intervals: intervals,
        dayZero: dayZero ?? this.dayZero,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
        completedCount: completedCount ?? this.completedCount,
        accumulatedDelay: accumulatedDelay ?? this.accumulatedDelay,
        status: status ?? this.status,
        pausedAt: clearPausedAt ? null : (pausedAt ?? this.pausedAt),
      );
}