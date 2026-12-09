import 'package:domain/entities/home/item_effect.dart';
import 'package:domain/entities/home/shop_item.dart';

const List<ShopItem> shopCatalog = [
    ShopItem(
    id: 'kibble',
    name: 'Kibble',
    imageAsset: 'assets/art/kibble.png',
    category: ShopCategory.food,
    price: 10,
    effect: ItemEffect(hungerEffect: 20, thirstEffect: -20, boredomEffect: -5),
  ),
    ShopItem(
      id: 'singleKibble',
      name: 'Single Kibble',
      imageAsset: 'assets/art/cookie.png',
      category: ShopCategory.food,
      price: 5,
      effect: ItemEffect(hungerEffect: 5, thirstEffect: -10, boredomEffect: 5),
    ),
    ShopItem(
      id: 'cookie',
      name: 'Cookie',
      imageAsset: 'assets/art/fish.png',
      category: ShopCategory.food,
      price: 15,
      effect: ItemEffect(hungerEffect: 10, thirstEffect: -10, boredomEffect: 10),
    ),
    ShopItem(
      id: 'salmon',
      name: 'Salmon',
      imageAsset: 'assets/art/salmon.png',
      category: ShopCategory.food,
      price: 30,
      effect: ItemEffect(hungerEffect: 40, thirstEffect: 10, boredomEffect: 20),
    ),
    ShopItem(
      id: 'water',
      name: 'Water',
      imageAsset: 'assets/art/water.png',
      category: ShopCategory.drinks,
      price: 5,
      effect: ItemEffect(hungerEffect: 0, thirstEffect: 20, boredomEffect: -10),
    ),
    ShopItem(
      id: 'milk',
      name: 'Milk',
      imageAsset: 'assets/art/milk.png',
      category: ShopCategory.drinks,
      price: 10,
      effect: ItemEffect(hungerEffect: 5, thirstEffect: 20, boredomEffect: 10),
    ),
    ShopItem(
      id: 'milk_bottle',
      name: 'Milk Bottle',
      imageAsset: 'assets/art/milk_bottle.png',
      category: ShopCategory.drinks,
      price: 20,
      effect: ItemEffect(hungerEffect: 10, thirstEffect: 30, boredomEffect: 15),
    ),
    ShopItem(
      id: 'soup',
      name: 'Soup',
      imageAsset: 'assets/art/soup.png',
      category: ShopCategory.drinks,
      price: 30,
      effect: ItemEffect(hungerEffect: 25, thirstEffect: 25, boredomEffect: 20),
    ),
    ShopItem(
      id: 'heart',
      name: 'Revive Potion',
      imageAsset: 'assets/art/heart.png',
      category: ShopCategory.drinks,
      price: 100,
      effect: ItemEffect(
        hungerEffect: 100,
        thirstEffect: 100,
        boredomEffect: 100,
      ),
    )
  ];