import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/column_layout_settings.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/activities/activities_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/two_column_layout.dart';
import 'package:presentation/views/pages/activities/activities_settings.dart';
import 'package:presentation/views/pages/activities/activities_tile.dart';
import 'package:provider/provider.dart';

class ActivitiesPage extends StatelessWidget implements ColumnLayoutSettings {
  const ActivitiesPage({super.key});

  @override
  ColumnLayoutMode get columnLayoutMode =>
      ColumnLayoutMode.alwaysTwoColumnLayout;

  @override
  bool get isSecondaryColumnActive => true;

  Widget _section(
    BuildContext context,
    String title,
    List<ActivityKind> kinds,
    ActivitiesViewModel vm,
  ) {
    final global = GlobalMetrics(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: context.title()),
        SizedBox(height: global.spacer),
        Wrap(
          spacing: global.spacer * 1.5,
          runSpacing: global.spacer * 1.5,
          children: [
            for (final k in kinds)
              ActivityTile(
                kind: k,
                isSelected: vm.kind == k,
                onTap: () => vm.selectKind(k),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget buildPrimaryColumn(BuildContext context) {
    final vm = context.watch<ActivitiesViewModel>();
    final hasTwoColumns = TwoColumnLayoutScope.of(context);
    final global = GlobalMetrics(context);

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _section(context, AppText.activitiesTitle, ActivityKind.activities, vm),
          SizedBox(height: global.spacer * 2),
          _section(context, AppText.gamesTitle, ActivityKind.games, vm),
          // single column layout: settings appear under the tiles
          if (!hasTwoColumns && vm.kind != null) ...[
            SizedBox(height: global.spacer * 2),
            const ActivitySettings(),
          ],
        ],
      ),
    );
  }

  @override
  Widget? buildSecondaryColumn(BuildContext context) =>
      const ActivitySettings();

  @override
  Widget build(BuildContext context) {
    return AdaptiveTwoColumnLayout(child: this);
  }
}