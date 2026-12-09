//Points and owned items of the user. Only plain data.
class ShopInventoryState {
  final int points;
  final Map<String, int> items;

  const ShopInventoryState({required this.points, required this.items});

  //TODO: 200 starting points for testing, set to 0 once activities award points
  factory ShopInventoryState.initial() =>
      const ShopInventoryState(points: 200, items: {});

  ShopInventoryState copyWith({int? points, Map<String, int>? items}) =>
      ShopInventoryState(
        points: points ?? this.points,
        items: items ?? this.items,
      );
}