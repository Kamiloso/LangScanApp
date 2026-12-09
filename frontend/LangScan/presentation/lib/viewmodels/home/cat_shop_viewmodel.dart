import 'package:domain/entities/home/shop_catalog.dart';
import 'package:domain/entities/home/shop_inventory_state.dart';
import 'package:domain/entities/home/shop_item.dart';
import 'package:domain/repositories/home/shop_inventory_repository.dart';
import 'package:flutter/material.dart';

/// Buying, cart and consuming of items + the user's points.
/// The cart lives only in memory, the inventory is saved on every change.
class CatShopViewModel extends ChangeNotifier {
  CatShopViewModel(this._repository) : _inventory = _repository.inventory;

  final ShopInventoryRepository _repository;
  ShopInventoryState _inventory;

  final Map<String, ShopItem> _byId = {for (final i in shopCatalog) i.id: i};
  final Map<String, int> _cart = {}; // item id -> how many in the cart

  ShopCategory _selectedCategory = ShopCategory.food;
  ShopCategory get selectedCategory => _selectedCategory;

  List<ShopItem> get currentItems =>
      shopCatalog.where((i) => i.category == _selectedCategory).toList();

  int get points => _inventory.points;
  int ownedCount(ShopItem item) => _inventory.items[item.id] ?? 0;


  int cartCount(ShopItem item) => _cart[item.id] ?? 0;
  bool get hasCart => _cart.isNotEmpty;

  /// Sum over ALL carts, from every item (and both tabs).
  int get cartTotal => _cart.entries
      .fold(0, (sum, e) => sum + (_byId[e.key]?.price ?? 0) * e.value);

  /// Points that are not yet "reserved" by the cart.
  int get availablePoints => points - cartTotal;

  bool canAddToCart(ShopItem item) => availablePoints >= item.price;

  void addToCart(ShopItem item) {
    if (!canAddToCart(item)) return;
    _cart[item.id] = cartCount(item) + 1;
    notifyListeners();
  }

  void removeFromCart(ShopItem item) {
    final count = cartCount(item);
    if (count == 0) return;
    if (count == 1) {
      _cart.remove(item.id);
    } else {
      _cart[item.id] = count - 1;
    }
    notifyListeners();
  }

  void clearCart() {
    if (_cart.isEmpty) return;
    _cart.clear();
    notifyListeners();
  }

  /// Buys everything in all carts at once. false = not enough points.
  bool buyCart() {
    final total = cartTotal;
    if (_cart.isEmpty || total > points) return false;

    final items = {..._inventory.items};
    _cart.forEach((id, n) => items[id] = (items[id] ?? 0) + n);
    _cart.clear();
    _commit(_inventory.copyWith(points: points - total, items: items));
    return true;
  }

  // ---- inventory ----

  /// Uses up one item (when the cat is fed). false = not owned.
  bool consumeItem(ShopItem item) {
    final owned = ownedCount(item);
    if (owned == 0) return false;

    final items = {..._inventory.items};
    if (owned == 1) {
      items.remove(item.id);
    } else {
      items[item.id] = owned - 1;
    }
    _commit(_inventory.copyWith(items: items));
    return true;
  }

  /// For activities, games and repetitions.
  void addPoints(int amount) =>
      _commit(_inventory.copyWith(points: points + amount));

  void selectCategory(ShopCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void _commit(ShopInventoryState next) {
    _inventory = next;
    notifyListeners();
    _repository.save(next); // fire and forget
  }
}