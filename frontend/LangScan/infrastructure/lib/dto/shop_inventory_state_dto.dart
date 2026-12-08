import 'package:domain/entities/home/shop_inventory_state.dart';

class ShopInventoryStateDto {
  final Map<String, int> items;

  ShopInventoryStateDto({required this.items});

  factory ShopInventoryStateDto.fromDomain(ShopInventoryState s) =>
      ShopInventoryStateDto(items: s.items);

  factory ShopInventoryStateDto.fromJson(Map<String, dynamic> json) =>
      ShopInventoryStateDto(
        items: (json['items'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toInt())),
      );

  Map<String, dynamic> toJson() => {'items': items};

  ShopInventoryState toDomain() =>
      ShopInventoryState(items: Map.of(items));
}