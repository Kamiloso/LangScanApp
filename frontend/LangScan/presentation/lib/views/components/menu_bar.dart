
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/viewmodels/main_container/navigation_viewmodel.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/metrics/menu_layout_calculator.dart';
import 'package:presentation/viewmodels/factories/menu_button_factory.dart';
import 'package:provider/provider.dart';

///The idea is for the menu to be responsive to the number of icons (buttons we have)
////It will be scaled only depending on BreakPoints class
class ExpandableMenu extends StatelessWidget{
  final double screenWidth;

  const ExpandableMenu({
    super.key,
    required this.screenWidth,
  });
  

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NavigationViewModel>();
    final metrics = Menulayoutcalculator(context);
    
    return AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          left: 0,
          top: metrics.topPadding,
          width: vm.isMenuExpanded ? metrics.expandedWidth : metrics.collapsedWidth,
          height: metrics.menuHeight,

          //just the bright green shape of the menu
          child: Container(
            padding: EdgeInsets.all(metrics.containerPadding),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(BaseSizes.cornerRadiusNormal),
                bottomRight: Radius.circular(BaseSizes.cornerRadiusNormal),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withValues(alpha: 0.8),
                  blurRadius: 12,
                  spreadRadius: 0,
                  offset: const Offset(0, 8),
                ),
              ],
            ),

            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: 0,
                maxWidth: double.infinity,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: MenuButtonFactory(metrics: metrics, viewModel: vm).createButtons(),
                ),
              ),
            ),
          )
      );
    }
}
