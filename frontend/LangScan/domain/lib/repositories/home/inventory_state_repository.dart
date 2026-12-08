import 'package:domain/entities/home/shop_inventory_state.dart';

abstract interface class InventoryStateRepository {
  Future<ShopInventoryState?> load();
  Future<void> save(ShopInventoryState state);
}