import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/responsive%20ui/responsive_context.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';

extension AppTypography on BuildContext {
// class for defining typography styles of the app
// in here we choose the font, weight, color and size

  TextStyle title({double size = BaseSizes.textLarge}) => TextStyle(
    fontSize: scale(size),
    fontWeight: FontWeight.w800,
    fontFamily: 'Katnit',
    color: AppColors.pale,
  );
}