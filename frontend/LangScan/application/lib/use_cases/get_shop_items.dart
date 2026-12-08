import 'package:domain/entities/home/shop_item.dart';
import 'package:domain/repositories/home/shop_catalog_repository.dart';

class GetShopItems {
  GetShopItems(this._repository);

  final ShopCatalogRepository _repository;

  Future<List<ShopItem>> call() async {
    return await _repository.getShopItems();
  }
}