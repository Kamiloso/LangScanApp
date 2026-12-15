import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/viewmodels/main_container/theme_viewmodel.dart';
import 'package:provider/provider.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key});

  @override
  Widget build(BuildContext context) {
    // AppColors is static, so rebuild on theme change.
    // Thanks to this, `const AppBackground()` is safe to use.
    context.watch<ThemeViewModel>();

    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              AppColors.green,
              AppColors.darkGreen,
              AppColors.almostBlack,
            ],
            stops: const [0.0, 0.7, 0.9],
            radius: 1.5,
          ),
        ),
      ),
    );
  }
}