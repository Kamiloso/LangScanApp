class CatState {
  final double thirst;
  final double hunger;
  final double boredom;
  final DateTime lastUpdated;

  const CatState({
    required this.thirst,
    required this.hunger,
    required this.boredom,
    required this.lastUpdated,
  });

  factory CatState.initial(DateTime now) => CatState(
        thirst: 0,
        hunger: 0,
        boredom: 0,
        lastUpdated: now,
      );
}