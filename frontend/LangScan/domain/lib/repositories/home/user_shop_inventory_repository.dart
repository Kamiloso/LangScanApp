import 'package:domain/entities/home/shop_inventory_state.dart';

abstract interface class InventoryStateRepository {
  Future<ShopInventoryState> loadInventory();
  Future<void> saveInventory(ShopInventoryState shopInventoryState);

  Map<String, int> getAllItems();
  void addItem(String itemId, {int amount = 1});
  void consumeItem(String itemId, {int amount = 1}); 
}