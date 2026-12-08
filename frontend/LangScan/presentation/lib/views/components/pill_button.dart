import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';

/// Rounded label button. [selected] = false or [onTap] = null dims it.
class PillButton extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool selected;

  const PillButton({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.onTap,
    this.selected = true,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    final dark = AppColors.almostBlack;

    return Opacity(
      opacity: onTap == null || !selected ? 0.45 : 1,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(g.radiusNormal),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: g.iconSize * 0.8, color: dark),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: context
                    .title(size: BaseSizes.textMedium)
                    .copyWith(color: dark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}