import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/viewmodels/home/cat_shop_viewmodel.dart';
import 'package:provider/provider.dart';

enum ShopCategory { food, drinks }

class CatShop extends StatelessWidget {
  const CatShop({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CatShopViewModel>();
    final HomeMetrics metrics = HomeMetrics(context);
    final GlobalMetrics globalMetrics = GlobalMetrics(context);

    // Podmień na swoje pole z CatShopViewModel, np. viewModel.selectedCategory
    final ShopCategory selectedCategory = ShopCategory.food;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Dwie zakładki (jedzenie i napoje)
        Row(
          children: [
            _CategoryTab(
              color: AppColors.yellow,
              icon: Icons.restaurant, // podmień na swoją ikonę jedzenia
              isSelected: selectedCategory == ShopCategory.food,
              onTap: () {
                // np. viewModel.selectCategory(ShopCategory.food);
              },
            ),
            SizedBox(width: metrics.spacer),
            _CategoryTab(
              color: AppColors.blue,
              icon: Icons.local_drink, // podmień na swoją ikonę napojów
              isSelected: selectedCategory == ShopCategory.drinks,
              onTap: () {
                // np. viewModel.selectCategory(ShopCategory.drinks);
              },
            ),
          ],
        ),

        // 2. Zielony panel z zawartością zależną od zakładki
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(globalMetrics.radiusNormal),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(globalMetrics.radiusNormal),
          ),
          child: selectedCategory == ShopCategory.food
              ? _buildItemsRow(context, viewModel) // podmień na listę jedzenia
              : _buildItemsRow(context, viewModel), // podmień na listę napojów
        ),
      ],
    );
  }

  Widget _buildItemsRow(BuildContext context, CatShopViewModel viewModel) {
    // Tu wstawiasz widgety produktów z viewModelu (np. Row / Wrap z obrazkami i ceną/akcją)
    return const SizedBox(height: 100);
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
    final GlobalMetrics globalMetrics = GlobalMetrics(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(globalMetrics.radiusNormal),
        ),
        child: Icon(
          icon,
          size: globalMetrics.iconSize,
          color: AppColors.almostBlack,
        ),
      ),
    );
  }
}