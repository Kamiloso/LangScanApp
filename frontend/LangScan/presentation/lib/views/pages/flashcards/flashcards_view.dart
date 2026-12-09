import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/metrics/home_metrics.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/column_layout_settings.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/activities/activities_viewmodel.dart';
import 'package:presentation/viewmodels/flashcards/flashcards_viewmodel.dart';
import 'package:presentation/viewmodels/main_container/navigation_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/pill_button.dart';
import 'package:presentation/views/components/search_field.dart';
import 'package:presentation/views/components/two_column_layout.dart';
import 'package:presentation/views/pages/flashcards/flashcard_dialogs.dart';
import 'package:presentation/views/pages/flashcards/flashcard_set_card.dart';
import 'package:presentation/views/pages/flashcards/flashcards_details.dart';
import 'package:provider/provider.dart';

class FlashcardsPage extends StatelessWidget implements ColumnLayoutSettings {
  const FlashcardsPage({super.key});

  @override
  ColumnLayoutMode get columnLayoutMode =>
      ColumnLayoutMode.alwaysTwoColumnLayout;

  @override
  bool get isSecondaryColumnActive => true;

  @override
  Widget buildPrimaryColumn(BuildContext context) {
    final vm = context.watch<FlashcardsViewModel>();
    final hasTwoColumns = TwoColumnLayoutScope.of(context);
    final global = GlobalMetrics(context);
    final sets = vm.sets;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: SearchField(
                  hint: AppText.searchHint,
                  onChanged: context.read<FlashcardsViewModel>().setQuery,
                ),
              ),
              SizedBox(width: global.spacer),
              PillButton(
                icon: Icons.add,
                label: AppText.newSet,
                color: AppColors.yellow,
                onTap: () => showCreateSetDialog(context),
              ),
            ],
          ),
          SizedBox(height: global.spacer * 2),
          if (sets.isEmpty)
            Padding(
              padding: EdgeInsets.all(global.spacer * 2),
              child: Text(
                AppText.noSets,
                textAlign: TextAlign.center,
                style: context.title().copyWith(color: AppColors.almostBlack),
              ),
            ),
          for (final s in sets) ...[
            FlashcardSetCard(
              set: s,
              isSelected: s.id == vm.selectedSetId,
              onTap: () => vm.selectSet(s.id),
              onStartGame: () {
                context.read<ActivitiesViewModel>(); // TODO: preselect set
                context.read<NavigationViewModel>().selectPage(Pages.activities);
              },
              onCreateSchedule: () {
                // TODO: open the schedule creation screen with this set
                context
                    .read<NavigationViewModel>()
                    .selectPage(Pages.repetition);
              },
            ),
            // single column layout: details appear under the selected set
            if (!hasTwoColumns && s.id == vm.selectedSetId) ...[
              SizedBox(height: global.spacer),
              const FlashcardsDetailPane(),
            ],
            SizedBox(height: global.spacer * 1.5),
          ],
        ],
      ),
    );
  }

  @override
  Widget? buildSecondaryColumn(BuildContext context) =>
      const FlashcardsDetailPane();

  @override
  Widget build(BuildContext context) {
    return AdaptiveTwoColumnLayout(child: this);
  }
}