import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/responsive%20ui/container_sizes.dart';
import 'package:presentation/utils/ui/responsive%20ui/responsive_context.dart';

//scales global metrics used across pages by components
class GlobalMetrics {
  final BuildContext context;

  late final double scrollWidth = context.scale(BaseSizes.scroll);
  late final double scrollOffset = scrollWidth*0.75;
  late final double radiusSmall = context.scale(BaseSizes.cornerRadiusSmall);
  late final double radiusNormal = context.scale(BaseSizes.cornerRadiusNormal);
  late final double iconSize = context.scale(BaseSizes.iconDefault);

  late final double lifeBarHeight = context.scale(ContainerSizes.lifeBarHeight);
  late final double lifeBArBorder = context.scale(ContainerSizes.borderSmall);
  late final double spacer = context.scale(ContainerSizes.spacer);
  late final double sideMargin = context.scale(ContainerSizes.sideMargin);
  
  GlobalMetrics(this.context);

  double get contentTopPadding => context.scale(BaseSizes.topPaddingMainContainer);
}