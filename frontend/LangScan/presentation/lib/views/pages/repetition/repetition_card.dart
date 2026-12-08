import 'package:domain/entities/repetition_schedule.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/metrics/menu_layout_calculator.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/views/components/icon_only_button.dart';

class RepetitionCard extends StatelessWidget {
  final RepetitionSchedule schedule;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onTogglePause;

  const RepetitionCard({
    super.key,
    required this.schedule,
    required this.isSelected,
    required this.onTap,
    required this.onEdit,
    required this.onTogglePause,
  });

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    final menu = Menulayoutcalculator(context);
    final radius = g.radiusSmall * 2;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(home.spacer * 1.5),
        decoration: BoxDecoration(
          color: AppColors.almostBlack,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: isSelected ? AppColors.yellow : Colors.transparent,
            width: home.lifeBArBorder,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(schedule.name,
                      style: context.title(size: BaseSizes.textLarge)),
                  SizedBox(height: home.spacer / 2),
                  Text(
                    schedule.setNames.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .title(size: BaseSizes.textSmall)
                        .copyWith(fontWeight: FontWeight.w400),
                  ),
                  SizedBox(height: home.spacer),
                  Wrap(
                    spacing: home.spacer,
                    runSpacing: home.spacer,
                    children: [
                      _EditPill(onTap: onEdit),
                      _CountPill(count: schedule.flashcardCount),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: home.spacer),
            IconOnlyButton(
              icon: schedule.isPaused ? AppIcons.play : AppIcons.pause,
              onPressed: onTogglePause,
              buttonSize: menu.buttonSize,
              iconSize: menu.iconSize,
              radius: g.radiusNormal,
              colorBackground: AppColors.blue,
              colorIcon: AppColors.almostBlack,
              colorHover: AppColors.darkBlue,
              colorPressed: AppColors.almostBlackBlue,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditPill extends StatelessWidget {
  final VoidCallback onTap;
  const _EditPill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.yellow,
          borderRadius: BorderRadius.circular(g.radiusNormal),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.pencil, size: g.iconSize * 0.8,
                color: AppColors.almostBlack),
            const SizedBox(width: 6),
            Text(
              AppText.edit,
              style: context
                  .title(size: BaseSizes.textMedium)
                  .copyWith(color: AppColors.almostBlack),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  final int count;
  const _CountPill({required this.count});

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(g.radiusNormal),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.bookmark, size: g.iconSize * 0.8,
              color: AppColors.almostBlack),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: context
                .title(size: BaseSizes.textMedium)
                .copyWith(color: AppColors.almostBlack),
          ),
        ],
      ),
    );
  }
}