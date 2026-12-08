import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/metrics/menu_layout_calculator.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/activities/activities_viewmodel.dart';

extension ActivityKindUi on ActivityKind {
  String get label => switch (this) {
        ActivityKind.typeWord => AppText.typeWord,
        ActivityKind.browseCards => AppText.browseCards,
        ActivityKind.squares => AppText.squares,
        ActivityKind.crossword => AppText.crossword,
        ActivityKind.memory => AppText.memory,
      };

  // placeholders - swap for the illustrations from the mockup
  IconData get icon => switch (this) {
        ActivityKind.typeWord => AppIcons.pencilSquare,
        ActivityKind.browseCards => AppIcons.book,
        ActivityKind.squares => AppIcons.grid2x2,
        ActivityKind.crossword => AppIcons.newspaper,
        ActivityKind.memory => AppIcons.cube,
      };
}

class ActivityTile extends StatelessWidget {
  final ActivityKind kind;
  final bool isSelected;
  final VoidCallback onTap;

  const ActivityTile({
    super.key,
    required this.kind,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    final menu = Menulayoutcalculator(context);
    final size = menu.buttonSize * 2.4;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(home.spacer),
        decoration: BoxDecoration(
          color: AppColors.blue,
          borderRadius: BorderRadius.circular(g.radiusSmall * 2),
          border: Border.all(
            color: isSelected ? AppColors.yellow : Colors.transparent,
            width: home.lifeBArBorder * 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(kind.icon, size: g.iconSize * 1.6, color: AppColors.almostBlack),
            SizedBox(height: home.spacer),
            Text(
              kind.label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: context
                  .title(size: BaseSizes.textSmall)
                  .copyWith(color: AppColors.almostBlack),
            ),
          ],
        ),
      ),
    );
  }
}