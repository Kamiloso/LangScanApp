import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';

class Panel extends StatelessWidget {
  final Widget child;
  final Color? color;

  const Panel({super.key, required this.child, this.color});

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(home.spacer * 2),
      decoration: BoxDecoration(
        color: color ?? AppColors.lightGreen,
        borderRadius: BorderRadius.circular(g.radiusSmall * 3),
      ),
      child: child,
    );
  }
}