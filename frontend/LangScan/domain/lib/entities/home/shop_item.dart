import 'package:domain/entities/home/item_effect.dart';

enum ShopCategory { food, drinks }
enum ShopSubTab { inventory, buy }

class ShopItem {
  final String id;
  final String name;
  final String imageAsset;
  final ShopCategory category;
  final int price;
  final ItemEffect effect;

  const ShopItem({
    required this.id,
    required this.name,
    required this.imageAsset,
    required this.category,
    required this.price,
    required this.effect
  });
}