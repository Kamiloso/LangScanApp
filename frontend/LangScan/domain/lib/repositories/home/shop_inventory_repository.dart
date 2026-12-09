import 'package:domain/entities/home/shop_inventory_state.dart';

abstract interface class ShopInventoryRepository {
  ShopInventoryState get inventory;
  Future<void> save(ShopInventoryState state);
}