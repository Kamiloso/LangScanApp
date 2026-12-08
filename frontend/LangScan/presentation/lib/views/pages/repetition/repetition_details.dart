import 'package:domain/entities/repetition_schedule.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/repetition/repetition_viewmodel.dart';
import 'package:provider/provider.dart';

class RepetitionDetails extends StatelessWidget {
  final RepetitionSchedule schedule;
  const RepetitionDetails({super.key, required this.schedule});

  String _variantLabel() => switch (schedule.variant) {
        ScheduleVariant.longTerm => AppText.longTerm,
        ScheduleVariant.shortTerm => AppText.shortTerm,
        ScheduleVariant.custom => AppText.custom,
      };

  String _two(int v) => v.toString().padLeft(2, '0');

  String _formatDate(DateTime d) =>
      '${_two(d.day)}.${_two(d.month)}.${d.year} ${_two(d.hour)}:${_two(d.minute)}';

  String _intervalsLabel() => schedule.intervals
      .map((d) => d.inHours % 24 == 0 && d.inHours > 0 || d.inHours == 0
          ? '${d.inDays}'
          : '${d.inDays}d ${d.inHours % 24}h')
      .join(' → ');

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    final vm = context.read<RepetitionViewModel>();
    final next = schedule.nextDue;

    final body = context
        .title(size: BaseSizes.textMedium)
        .copyWith(fontWeight: FontWeight.w400);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(home.spacer * 2),
      decoration: BoxDecoration(
        color: AppColors.almostBlack,
        borderRadius: BorderRadius.circular(g.radiusSmall * 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(schedule.name, style: context.title(size: BaseSizes.textTitle)),
          SizedBox(height: home.spacer),
          Text(_variantLabel(),
              style: context.title().copyWith(color: AppColors.yellow)),
          SizedBox(height: home.spacer),
          Text('${AppText.day}: ${_intervalsLabel()}', style: body),
          SizedBox(height: home.spacer * 2),
          Text(
            '${AppText.progress}: ${schedule.completedCount}/${schedule.totalCount}',
            style: body,
          ),
          SizedBox(height: home.spacer),
          ClipRRect(
            borderRadius: BorderRadius.circular(g.radiusNormal),
            child: LinearProgressIndicator(
              value: schedule.totalCount == 0
                  ? 0
                  : schedule.completedCount / schedule.totalCount,
              minHeight: home.lifeBarHeight / 2,
              color: AppColors.lightGreen,
              backgroundColor: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: home.spacer * 2),
          Text(
            schedule.isFinished || next == null
                ? AppText.finished
                : '${AppText.nextRepetition}: ${_formatDate(next)}',
            style: body,
          ),
          SizedBox(height: home.spacer * 2),
          Wrap(
            spacing: home.spacer,
            runSpacing: home.spacer,
            children: [
              _ActionChip(
                icon: schedule.isPaused ? AppIcons.play : AppIcons.pause,
                label: schedule.isPaused ? AppText.resume : AppText.pause,
                color: AppColors.blue,
                onTap: () => vm.togglePause(schedule.id),
              ),
              _ActionChip(
                icon: AppIcons.arrowsRotateCwHorizontal,
                label: AppText.restart,
                color: AppColors.yellow,
                onTap: () => vm.restart(schedule.id),
              ),
              _ActionChip(
                icon: AppIcons.bin,
                label: AppText.delete,
                color: AppColors.red,
                onTap: () => vm.delete(schedule.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);
    return GestureDetector(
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
            Icon(icon, size: g.iconSize * 0.8, color: AppColors.almostBlack),
            const SizedBox(width: 6),
            Text(
              label,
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