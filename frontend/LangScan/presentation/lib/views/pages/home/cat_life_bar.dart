import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/home/cat_bar_viewmodel.dart';
import 'package:presentation/views/components/life_bar_container.dart';
import 'package:provider/provider.dart';

class CatLifeBar extends StatelessWidget{
  const CatLifeBar({
    super.key
  });

  @override
  Widget build(BuildContext context){
    final viewmodel = context.watch<CatBarViewModel>();
    GlobalMetrics metrics = GlobalMetrics(context);

    return Padding(
      padding: EdgeInsets.only(
        left: metrics.sideMargin,
        right: metrics.sideMargin,
      ),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [

        Text(
          AppText.mrLucky,
          style: context.title()
        ),

        SizedBox(
          height: metrics.spacer*2,
        ),

        CatBarContainer(
          barIcon: AppIcons.hamburger, 
          containerColor: AppColors.yellow, 
          flexSize: viewmodel.hunger.toInt()
        ),

        SizedBox(
          height: metrics.spacer,
        ),

        CatBarContainer(
          barIcon: AppIcons.wineGlass, 
          containerColor: AppColors.blue, 
          flexSize: viewmodel.thirst.toInt()
        ),

        SizedBox(
          height: metrics.spacer,
        ),

        CatBarContainer(
          barIcon: AppIcons.heart, 
          containerColor: AppColors.pink, 
          flexSize: viewmodel.boredom.toInt()
        )
      ] 
    ),
    );
  }
}