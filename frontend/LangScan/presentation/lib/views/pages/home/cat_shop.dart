import 'dart:math';
import 'package:domain/entities/home/shop_item.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/home/cat_shop_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/pill_button.dart';
import 'package:presentation/views/components/shop_item_draggable.dart';
import 'package:provider/provider.dart';

class CatShop extends StatelessWidget {
  const CatShop({super.key});

  static const int _columns = 2;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatShopViewModel>();
    final global = GlobalMetrics(context);
    final items = vm.currentItems;

    return Padding(
      padding: EdgeInsets.only(
        left: global.sideMargin,
        right: global.sideMargin,
      ),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // food / drinks tabs + points
        Row(
          children: [
            _CategoryTab(
              color: AppColors.yellow,
              icon: AppIcons.utensils,
              isSelected: vm.selectedCategory == ShopCategory.food,
              onTap: () => vm.selectCategory(ShopCategory.food),
            ),
            SizedBox(width: global.spacer),
            _CategoryTab(
              color: AppColors.blue,
              icon: AppIcons.wineGlass,
              isSelected: vm.selectedCategory == ShopCategory.drinks,
              onTap: () => vm.selectCategory(ShopCategory.drinks),
            ),
            const Spacer(),
            _PointsChip(points: vm.points),
          ],
        ),
        SizedBox(height: global.spacer),

        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 3 items per row
              for (var i = 0; i < items.length; i += _columns) ...[
                if (i > 0) SizedBox(height: global.spacer * 1.5),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = 0; j < _columns; j++) ...[
                        if (j > 0) SizedBox(width: global.spacer),
                        Expanded(
                          child: i + j < items.length
                              ? _ShopTile(item: items[i + j])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              // buy button: only when something is in the cart
              if (vm.hasCart) ...[
                SizedBox(height: global.spacer * 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PillButton(
                      icon: Icons.shopping_cart_checkout,
                      label: '${AppText.shopBuy} (${vm.cartTotal})',
                      color: AppColors.yellow,
                      onTap: () => vm.buyCart(),
                    ),
                    SizedBox(width: global.spacer),
                    PillButton(
                      icon: AppIcons.bin,
                      label: AppText.cancel,
                      color: AppColors.red,
                      onTap: vm.clearCart,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    )
    );
  }
}

class _ShopTile extends StatelessWidget {
  final ShopItem item;
  const _ShopTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatShopViewModel>();
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);

    final owned = vm.ownedCount(item);
    final inCart = vm.cartCount(item);
    final canAdd = vm.canAddToCart(item);

    // owned items can be dragged onto the cat to feed it
    Widget image = AspectRatio(
      aspectRatio: 1,
      child: Image.asset(
        item.imageAsset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(Icons.fastfood,
            color: AppColors.pale, size: g.iconSize * 1.5),
      ),
    );
    if (owned > 0) image = ShopItemDraggable(item: item, child: image);

    final effect = item.effect;

    return Container(
      padding: EdgeInsets.all(g.spacer),
      decoration: BoxDecoration(
        color: AppColors.almostBlack,
        borderRadius: BorderRadius.circular(g.radiusSmall * 2),
      ),
      child: Column(
        children: [
          image,
          SizedBox(height: g.spacer / 2),

          // name
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.title(size: BaseSizes.textMedium),
          ),
          SizedBox(height: g.spacer / 2),

          // owned count + stats
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: g.spacer,
            runSpacing: g.spacer / 2,
            children: [
              _OwnedBadge(count: owned),
              if (effect.hungerEffect != 0)
                _Stat(icon: AppIcons.hamburger, value: effect.hungerEffect),
              if (effect.thirstEffect != 0)
                _Stat(icon: AppIcons.wineGlass, value: effect.thirstEffect),
              if (effect.boredomEffect != 0)
                _Stat(icon: AppIcons.heart, value: effect.boredomEffect),
            ],
          ),

          const Spacer(),
          SizedBox(height: g.spacer),

          // price (grows with the number in the cart) + cart
          Row(
            children: [
              Icon(Icons.star_rounded, size: g.iconSize * 0.8, color: AppColors.yellow),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  '${item.price * max(1, inCart)}',
                  maxLines: 1,
                  style: context.title(size: BaseSizes.textMedium),
                ),
              ),
              if (inCart > 0) ...[
                _RoundButton(
                  icon: Icons.remove,
                  color: AppColors.red,
                  onTap: () => vm.removeFromCart(item),
                ),
                SizedBox(width: g.spacer / 2),
              ],
              _RoundButton(
                icon: Icons.shopping_cart,
                color: AppColors.yellow,
                badge: inCart,
                enabled: canAdd,
                onTap: () => vm.addToCart(item),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OwnedBadge extends StatelessWidget {
  final int count;
  const _OwnedBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(g.radiusNormal),
      ),
      child: Text('x$count', style: context.title(size: BaseSizes.textSmall)),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final double value;
  const _Stat({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    final color = value > 0 ? AppColors.lightGreen : AppColors.red;
    final text = value > 0 ? '+${value.round()}' : '${value.round()}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text,
            style: context.title(size: BaseSizes.textSmall).copyWith(color: color)),
        const SizedBox(width: 2),
        Icon(icon, size: g.iconSize * 0.6, color: color),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final int badge;
  final bool enabled;

  const _RoundButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge = 0,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    final size = g.iconSize * 1.5;

    return Opacity(
      opacity: enabled ? 1 : 0.35,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, size: g.iconSize * 0.8, color: AppColors.almostBlack),
            ),
            if (badge > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.pink,
                    borderRadius: BorderRadius.circular(g.radiusNormal),
                  ),
                  child: Text(
                    '$badge',
                    style: context
                        .title(size: BaseSizes.textSmall)
                        .copyWith(color: AppColors.almostBlack),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PointsChip extends StatelessWidget {
  final int points;
  const _PointsChip({required this.points});

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.almostBlack,
        borderRadius: BorderRadius.circular(g.radiusNormal),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: g.iconSize, color: AppColors.yellow),
          const SizedBox(width: 6),
          Text('$points', style: context.title(size: BaseSizes.textMedium)),
        ],
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  final Color color;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryTab({
    required this.color,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    return Opacity(
      opacity: isSelected ? 1 : 0.5,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: g.spacer, vertical: g.spacer),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(g.radiusNormal),
          ),
          child: Icon(icon, size: g.iconSize, color: AppColors.almostBlack),
        ),
      ),
    );
  }
}