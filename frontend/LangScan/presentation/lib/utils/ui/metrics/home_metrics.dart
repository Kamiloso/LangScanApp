import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/container_sizes.dart';
import 'package:presentation/utils/ui/responsive%20ui/responsive_context.dart';

//because our pages have all different looks and need we need different scale settings for each page
//scales components for the homePage
class HomeMetrics {
  final BuildContext context;

  HomeMetrics(
    this.context,
  );

  late final double lifeBarHeight = context.scale(ContainerSizes.lifeBarHeight);
  late final double lifeBArBorder = context.scale(ContainerSizes.borderSmall);
  late final double spacer = context.scale(ContainerSizes.spacer);
  late final double sideMargin = context.scale(ContainerSizes.sideMargin);
}