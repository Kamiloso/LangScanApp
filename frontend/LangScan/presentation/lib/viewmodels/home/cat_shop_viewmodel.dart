import 'package:flutter/material.dart';
import 'package:domain/entities/home/shop_item.dart';
import 'package:application/use_cases/get_shop_items.dart';


//currenntly the shop has only food or drinks
//the potion to revive the cat is considered a drink
class CatShopViewModel extends ChangeNotifier {
  CatShopViewModel(this._getShopItems);

  final GetShopItems _getShopItems;

  //shows either drinks or food
  ShopCategory _selectedCategory = ShopCategory.food;
  ShopCategory get selectedCategory => _selectedCategory;

  //gets all current shop items
  List<ShopItem> _allItems = const [];
  List<ShopItem> get currentItems =>
      _allItems.where((item) => item.category == _selectedCategory).toList();

  Future<void> loadCatalog() async {
    _allItems = await _getShopItems();
    notifyListeners();
  }

  void selectCategory(ShopCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void buyItem(ShopItem item) {
    notifyListeners();
  }
}


