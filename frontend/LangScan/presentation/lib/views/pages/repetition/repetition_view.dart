import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/column_layout_settings.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/repetition/repetition_viewmodel.dart';
import 'package:presentation/views/components/search_field.dart';
import 'package:presentation/views/components/two_column_layout.dart';
import 'package:presentation/views/pages/repetition/repetition_card.dart';
import 'package:presentation/views/pages/repetition/repetition_details.dart';
import 'package:provider/provider.dart';

class RepetitionPage extends StatelessWidget implements ColumnLayoutSettings {
  const RepetitionPage({super.key});

  @override
  ColumnLayoutMode get columnLayoutMode =>
      ColumnLayoutMode.alwaysTwoColumnLayout;

  @override
  bool get isSecondaryColumnActive => true;

  @override
  Widget buildPrimaryColumn(BuildContext context) {
    final vm = context.watch<RepetitionViewModel>();
    final hasTwoColumns = TwoColumnLayoutScope.of(context);
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    final schedules = vm.schedules;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(home.spacer * 2),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(g.radiusSmall * 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SearchField(
            hint: AppText.searchHint,
            onChanged: context.read<RepetitionViewModel>().setQuery,
          ),
          SizedBox(height: home.spacer * 2),
          if (schedules.isEmpty)
            Padding(
              padding: EdgeInsets.all(home.spacer * 2),
              child: Text(
                AppText.noRepetitions,
                textAlign: TextAlign.center,
                style: context.title().copyWith(color: AppColors.almostBlack),
              ),
            ),
          for (final s in schedules) ...[
            RepetitionCard(
              schedule: s,
              isSelected: s.id == vm.selectedId,
              onTap: () => vm.select(s.id),
              onEdit: () {
                // TODO: ekran edycji harmonogramu
              },
              onTogglePause: () => vm.togglePause(s.id),
            ),
            // w układzie jednokolumnowym szczegóły pojawiają się pod kartą
            if (!hasTwoColumns && s.id == vm.selectedId) ...[
              SizedBox(height: home.spacer),
              RepetitionDetails(schedule: s),
            ],
            SizedBox(height: home.spacer * 1.5),
          ],
        ],
      ),
    );
  }

  @override
  Widget? buildSecondaryColumn(BuildContext context) {
    final selected = context.watch<RepetitionViewModel>().selected;

    if (selected == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          AppText.selectRepetition,
          textAlign: TextAlign.center,
          style: context.title(),
        ),
      );
    }
    return RepetitionDetails(schedule: selected);
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveTwoColumnLayout(child: this);
  }
}