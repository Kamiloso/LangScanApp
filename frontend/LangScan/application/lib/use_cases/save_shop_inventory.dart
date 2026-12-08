import 'package:domain/entities/home/shop_inventory_state.dart';
import 'package:domain/repositories/home/inventory_state_repository.dart';

class SaveShopInventory {
  final InventoryStateRepository _repository;
  SaveShopInventory(this._repository);

  Future<void> call(ShopInventoryState state) => _repository.save(state);
}