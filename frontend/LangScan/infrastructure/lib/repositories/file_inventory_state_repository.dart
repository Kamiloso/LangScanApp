import 'package:domain/entities/home/shop_inventory_state.dart';
import 'package:domain/repositories/home/inventory_state_repository.dart';
import '../dto/shop_inventory_state_dto.dart';
import '../storage/json_file_saver.dart';

class FileInventoryStateRepository implements InventoryStateRepository {
  final JsonFileSaver _store;
  FileInventoryStateRepository(this._store);

  @override
  Future<ShopInventoryState?> load() async {
    final json = await _store.read();
    if (json == null) return null;
    try {
      return ShopInventoryStateDto.fromJson(json).toDomain();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(ShopInventoryState state) =>
      _store.write(ShopInventoryStateDto.fromDomain(state).toJson());
}