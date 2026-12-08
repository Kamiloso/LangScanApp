import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/responsive_context.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';

//calculates the sizes for the menu using already scaled global metrics
//neccessary for the menu to expand and shrink correctly
class Menulayoutcalculator {
  final BuildContext context;

  Menulayoutcalculator(this.context);

  final List<IconData> _buttonIcons = [
   AppIcons.menu,
   AppIcons.home,
   AppIcons.bookmark,
   AppIcons.gameController,
   AppIcons.calendar,
   AppIcons.person
  ];

  late final mainMetrics = GlobalMetrics(context);

  late final double buttonSize = context.scale(1.8*BaseSizes.iconDefault);
  late final double containerPadding = buttonSize/10;
  late final double extraWidth = buttonSize/4;
  late final double iconSize = mainMetrics.iconSize;
  late final double radius = mainMetrics.radiusSmall;

  double get expandedWidth => buttonSize*_buttonIcons.length
                              + extraWidth*2
                              + (containerPadding*2);

  double get collapsedWidth => buttonSize 
                              + (containerPadding*2) 
                              + extraWidth;

  double get topPadding => mainMetrics.contentTopPadding;

  double get menuHeight => buttonSize + containerPadding*2;

  List<IconData> get iconList => List.unmodifiable(_buttonIcons);

}