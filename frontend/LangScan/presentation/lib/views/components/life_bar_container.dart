import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';

class CatBarContainer extends StatelessWidget {
  final IconData barIcon;
  final Color containerColor;
  final int flexSize;

  const CatBarContainer({
    super.key,
    required this.barIcon,
    required this.containerColor,
    required this.flexSize,
  });

  @override
  Widget build(BuildContext context) {
    final HomeMetrics metrics = HomeMetrics(context);
    final GlobalMetrics globalMetrics = GlobalMetrics(context);
    final int rest = 100 - flexSize;

    return Row(
      children: [
        Icon(
          barIcon,
          size: globalMetrics.iconSize,
          color: AppColors.pale,
        ),
        SizedBox(width: globalMetrics.spacer),
        Expanded(
          child: Container(
            height: globalMetrics.lifeBarHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(globalMetrics.radiusNormal),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.almostBlack,
                      borderRadius: BorderRadius.circular(globalMetrics.radiusNormal),
                      border: Border.all(
                        color: AppColors.almostBlack,
                        width: globalMetrics.lifeBArBorder,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Row(
                    children: [
                      if (flexSize > 0)
                        Expanded(
                          flex: flexSize,
                          child: Container(
                            height: double.infinity,
                            color: flexSize < 20 ? AppColors.red : containerColor,
                          ),
                        ),
                      if (rest > 0)
                        Expanded(
                          flex: rest,
                          child: const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}