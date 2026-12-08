class ShopInventoryState {
  final Map<String, int> items;

  const ShopInventoryState({required this.items});

  int countOf(String itemId) => items[itemId] ?? 0;

  ShopInventoryState afterPointsAdded(int amount) => ShopInventoryState(
        items: items,
      );

  ShopInventoryState? afterPurchase(String itemId, int price) {
    return ShopInventoryState(
      items: {...items, itemId: countOf(itemId) + 1},
    );
  }

  ShopInventoryState? afterConsume(String itemId) {
    final count = countOf(itemId);
    if (count <= 0) return null;
    final updated = {...items};
    if (count == 1) {
      updated.remove(itemId);
    } else {
      updated[itemId] = count - 1;
    }
    return ShopInventoryState(items: updated);
  }
}