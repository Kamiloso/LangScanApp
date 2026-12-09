import 'package:domain/entities/home/shop_inventory_state.dart';
import 'package:domain/repositories/home/shop_inventory_repository.dart';
import '../storage/json_file_saver.dart';

class FileShopInventoryRepository implements ShopInventoryRepository {
  FileShopInventoryRepository._(this._saver, this._inventory);

  final JsonFileSaver _saver;
  ShopInventoryState _inventory;
  Future<void> _writeQueue = Future.value();

  static Future<FileShopInventoryRepository> open(JsonFileSaver saver) async {
    ShopInventoryState? loaded;
    try {
      final j = await saver.read();
      if (j != null) {
        loaded = ShopInventoryState(
          points: (j['points'] as num).toInt(),
          items: (j['items'] as Map<String, dynamic>)
              .map((k, v) => MapEntry(k, (v as num).toInt())),
        );
      }
    } catch (_) {
      // corrupted file: start from the initial state
    }
    return FileShopInventoryRepository._(
      saver,
      loaded ?? ShopInventoryState.initial(),
    );
  }

  @override
  ShopInventoryState get inventory => _inventory;

  @override
  Future<void> save(ShopInventoryState state) {
    _inventory = state;
    final data = {'points': state.points, 'items': state.items};
    _writeQueue = _writeQueue.catchError((_) {}).then((_) => _saver.write(data));
    return _writeQueue;
  }
}