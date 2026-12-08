import 'package:domain/entities/home/shop_inventory_state.dart';
import 'package:domain/repositories/home/inventory_state_repository.dart';

class LoadShopInventory {
  final InventoryStateRepository _repository;
  LoadShopInventory(this._repository);

  Future<ShopInventoryState> call() async =>
      await _repository.load() ?? ShopInventoryState(items: {});
}