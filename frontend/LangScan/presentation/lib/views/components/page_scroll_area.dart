import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/metrics/menu_layout_calculator.dart';
import 'package:presentation/views/components/scroll_bar.dart';

class PageScrollArea extends StatelessWidget {
  final Widget child;
  const PageScrollArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final metrics = GlobalMetrics(context);
    final menuMetrics = Menulayoutcalculator(context);

    return CustomScrollBar(
      width: metrics.scrollWidth,
      radius: metrics.radiusSmall,
      topPadding: metrics.contentTopPadding + menuMetrics.menuHeight,
      scrollOffset: metrics.scrollOffset,
      child: child,
    );
  }
}