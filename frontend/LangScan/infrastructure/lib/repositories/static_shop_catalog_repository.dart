import 'package:domain/entities/home/shop_item.dart';
import 'package:domain/entities/home/item_effect.dart';
import 'package:domain/repositories/home/shop_catalog_repository.dart';

//+ when it replenishes the need (positive effect good)
//- when it drains it (negative effect bad)
class StaticShopCatalogRepository implements ShopCatalogRepository {
  static const List<ShopItem> _shopItems = [
    ShopItem(
    id: 'kibble',
    name: 'Kibble',
    imageAsset: 'assets/images/kibble.png',
    category: ShopCategory.food,
    price: 10,
    effect: ItemEffect(hungerEffect: 20, thirstEffect: -20, boredomEffect: -5),
  ),
    ShopItem(
      id: 'singleKibble',
      name: 'Single Kibble',
      imageAsset: 'assets/images/cookie.png',
      category: ShopCategory.food,
      price: 5,
      effect: ItemEffect(hungerEffect: 5, thirstEffect: -10, boredomEffect: 5),
    ),
    ShopItem(
      id: 'cookie',
      name: 'Cookie',
      imageAsset: 'assets/images/fish.png',
      category: ShopCategory.food,
      price: 15,
      effect: ItemEffect(hungerEffect: 10, thirstEffect: -10, boredomEffect: 10),
    ),
    ShopItem(
      id: 'salmon',
      name: 'Salmon',
      imageAsset: 'assets/images/salmon.png',
      category: ShopCategory.food,
      price: 30,
      effect: ItemEffect(hungerEffect: 40, thirstEffect: 10, boredomEffect: 20),
    ),
    ShopItem(
      id: 'water',
      name: 'Water',
      imageAsset: 'assets/images/water.png',
      category: ShopCategory.drinks,
      price: 5,
      effect: ItemEffect(hungerEffect: 0, thirstEffect: 20, boredomEffect: -10),
    ),
    ShopItem(
      id: 'milk',
      name: 'Milk',
      imageAsset: 'assets/images/milk.png',
      category: ShopCategory.drinks,
      price: 10,
      effect: ItemEffect(hungerEffect: 5, thirstEffect: 20, boredomEffect: 10),
    ),
    ShopItem(
      id: 'milk_bottle',
      name: 'Milk Bottle',
      imageAsset: 'assets/images/milk_bottle.png',
      category: ShopCategory.drinks,
      price: 20,
      effect: ItemEffect(hungerEffect: 10, thirstEffect: 30, boredomEffect: 15),
    ),
    ShopItem(
      id: 'soup',
      name: 'Soup',
      imageAsset: 'assets/images/soup.png',
      category: ShopCategory.drinks,
      price: 30,
      effect: ItemEffect(hungerEffect: 25, thirstEffect: 25, boredomEffect: 20),
    ),
    ShopItem(
      id: 'heart',
      name: 'Revive Potion',
      imageAsset: 'assets/images/heart.png',
      category: ShopCategory.drinks,
      price: 100,
      effect: ItemEffect(
        hungerEffect: 100,
        thirstEffect: 100,
        boredomEffect: 100,
      ),
    )
  ];

  @override Future<List<ShopItem>> getShopItems() async => _shopItems;
}