import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/column_layout_settings.dart';
import 'package:presentation/views/components/two_column_layout.dart';
import 'package:presentation/views/pages/home/cat_life_bar.dart';
import 'package:domain/entities/home/shop_item.dart';
import 'package:presentation/viewmodels/home/cat_bar_viewmodel.dart';
import 'package:presentation/views/pages/home/cat_view.dart';
import 'package:provider/provider.dart';
import 'package:presentation/viewmodels/home/cat_hand_viewmodel.dart';
import 'package:presentation/viewmodels/home/cat_shop_viewmodel.dart';
import 'package:presentation/views/pages/home/cat_shop.dart';

class HomePage extends StatelessWidget implements ColumnLayoutSettings{
  const HomePage({
    super.key,
  });

  @override
  ColumnLayoutMode get columnLayoutMode => ColumnLayoutMode.alwaysTwoColumnLayout;

  @override
  bool get isSecondaryColumnActive => true;

  Widget _buildCat(BuildContext context) {
      final cat = context.watch<CatBarViewModel>();
      const reviveItemId = 'heart';

      return CatView(
        isDead: cat.isDead,
        allowedDeadItemId: reviveItemId,
        onFeed: (ShopItem item) {
          if (cat.isDead && item.id != reviveItemId) return;

          context.read<CatHandViewModel>().release();
          if (!context.read<CatShopViewModel>().consumeItem(item)) return;

          cat.adjustNeed(CatNeeds.hunger, item.effect.hungerEffect);
          cat.adjustNeed(CatNeeds.thirst, item.effect.thirstEffect);
          cat.adjustNeed(CatNeeds.boredom, item.effect.boredomEffect);
        },
        onPet: () {
          if (cat.isDead) return;
          cat.adjustNeed(CatNeeds.boredom, 20);
        },
        onDead: () {},
      );
    }

  Widget _buildShop(BuildContext context) => const CatShop();
  Widget _buildLifeBar(BuildContext context) => const CatLifeBar();

  @override
  Widget buildPrimaryColumn(BuildContext context) {
    final hasTwoColumns = TwoColumnLayoutScope.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!hasTwoColumns)...[
          _buildLifeBar(context),
          _buildCat(context),
        ],
        _buildShop(context),
      ],
    );
  }

  @override
  Widget? buildSecondaryColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLifeBar(context),
        _buildCat(context),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveTwoColumnLayout(child: this);
  }
}