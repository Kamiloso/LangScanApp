import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/metrics/menu_layout_calculator.dart';
import 'package:presentation/viewmodels/main_container/navigation_viewmodel.dart';
import 'package:presentation/views/components/icon_only_button.dart';


///creates the icon button from the menu and connects it to
///a viewmodel
class MenuButtonFactory {
  final Menulayoutcalculator metrics;
  final NavigationViewModel viewModel;

  const MenuButtonFactory({
    required this.metrics,
    required this.viewModel,
  });

  List<Widget> createButtons() {
    final icons = metrics.iconList;
    final List<Widget> widgets = List<Widget>.filled(
      icons.length,
      const SizedBox.shrink(),
    );

    final selected = viewModel.selectedIndex;

    for(int i=0; i < icons.length; i++ ){
      if( i == 0){
        widgets[i] = IconOnlyButton(
        icon: icons[i], 
        onPressed: viewModel.toggleMenu,
        buttonSize: metrics.buttonSize,
        iconSize: metrics.iconSize,
        radius: metrics.radius,
        colorHover: Colors.transparent,
        colorPressed: Colors.transparent,
        colorBackground: Colors.transparent,
        paddingRight: metrics.extraWidth,
        );
      }
      else{
        final page = viewModel.currentPage(i-1);
        final isSelected = i-1 == selected;
        final needsPadding = i+1 == icons.length;

        widgets[i] = IconOnlyButton(
                  icon: icons[i], 
                  onPressed: () => viewModel.selectPage(page),
                  buttonSize: metrics.buttonSize,
                  iconSize: metrics.iconSize,
                  radius: metrics.radius,
                  colorBackground: isSelected ? AppColors.almostBlack : Colors.transparent,
                  paddingRight: needsPadding? metrics.extraWidth : 0.0,
            );
      }
    }
    return widgets;
  }
}