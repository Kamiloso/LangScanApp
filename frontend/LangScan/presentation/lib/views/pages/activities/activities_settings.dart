import 'package:domain/entities/flashcard.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/activities/activities_viewmodel.dart';
import 'package:presentation/viewmodels/flashcards/flashcards_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/pill_button.dart';
import 'package:presentation/views/pages/activities/activities_tile.dart';
import 'package:provider/provider.dart';

class ActivitySettings extends StatelessWidget {
  const ActivitySettings({super.key});

  static const List<int?> _limits = [null, 1, 3, 5, 10];

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ActivitiesViewModel>();
    final all = context.watch<FlashcardsViewModel>().allSets;
    final global = GlobalMetrics(context);
    final kind = vm.kind;

    if (kind == null) {
      return Panel(
        color: AppColors.almostBlack,
        child: Text(AppText.selectActivity,
            textAlign: TextAlign.center, style: context.title()),
      );
    }

    final lock = vm.languageLock(all);
    final canStart = vm.canStart(all);
    final showShortage = vm.chosen(all).isNotEmpty && !canStart;

    return Panel(
      color: AppColors.almostBlack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kind.label, style: context.title(size: BaseSizes.textTitle)),
          SizedBox(height: global.spacer * 2),
          Text(AppText.flashcardSets.toUpperCase(), style: context.title()),
          SizedBox(height: global.spacer),
          for (final s in all)
            _SetRow(
              set: s,
              selected: vm.isSetSelected(s.id),
              enabled: lock == null ||
                  lock == s.language ||
                  vm.isSetSelected(s.id),
              onTap: () => vm.toggleSet(s, all),
            ),
          SizedBox(height: global.spacer),
          Text(AppText.timeLimit.toUpperCase(), style: context.title()),
          SizedBox(height: global.spacer),
          Wrap(
            spacing: global.spacer,
            runSpacing: global.spacer,
            children: [
              for (final m in _limits)
                PillButton(
                  label: m == null ? AppText.noLimit : '$m min',
                  color: AppColors.yellow,
                  selected: vm.timeLimitMinutes == m,
                  onTap: () => vm.setTimeLimit(m),
                ),
            ],
          ),
          SizedBox(height: global.spacer * 2),
          if (showShortage)
            Padding(
              padding: EdgeInsets.only(bottom: global.spacer),
              child: Text(
                '${AppText.notEnoughCards}: ${kind.minCards}',
                style: context.title().copyWith(color: AppColors.red),
              ),
            ),
          PillButton(
            icon: AppIcons.play,
            label: AppText.start,
            color: AppColors.lightGreen,
            onTap: canStart
                ? () {
                    // TODO: launch the activity with vm.chosen(all),
                    // vm.timeLimitMinutes and the 50:30:20 word selection
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  final FlashcardSet set;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _SetRow({
    required this.set,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);

    return Opacity(
      opacity: enabled ? 1 : 0.35,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: g.spacer),
          padding: EdgeInsets.all(g.spacer * 1.5),
          decoration: BoxDecoration(
            color: selected ? AppColors.lightGreen : AppColors.darkGreen,
            borderRadius: BorderRadius.circular(g.radiusSmall * 2),
          ),
          child: Text(
            '${set.name} · ${set.language.nativeName} · ${set.cards.length}',
            style: context.title(size: BaseSizes.textMedium).copyWith(
                color: selected ? AppColors.almostBlack : AppColors.pale),
          ),
        ),
      ),
    );
  }
}