import 'package:domain/entities/home/shop_item.dart';

//interface for static repo of shop items
abstract interface class ShopCatalogRepository {
  Future<List<ShopItem>> getShopItems();
}