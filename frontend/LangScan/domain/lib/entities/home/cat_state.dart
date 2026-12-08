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
        thirst: 100,
        hunger: 100,
        boredom: 100,
        lastUpdated: now,
      );
}