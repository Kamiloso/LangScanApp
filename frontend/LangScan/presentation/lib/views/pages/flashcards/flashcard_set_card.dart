import 'package:domain/entities/flashcard.dart';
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
import 'package:presentation/views/components/pill_button.dart';

class FlashcardSetCard extends StatelessWidget {
  final FlashcardSet set;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onStartGame;
  final VoidCallback onCreateSchedule;

  const FlashcardSetCard({
    super.key,
    required this.set,
    required this.isSelected,
    required this.onTap,
    required this.onStartGame,
    required this.onCreateSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final home = HomeMetrics(context);
    final g = GlobalMetrics(context);
    final menu = Menulayoutcalculator(context);
    final small = menu.buttonSize * 0.8;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(home.spacer * 1.5),
        decoration: BoxDecoration(
          color: AppColors.almostBlack,
          borderRadius: BorderRadius.circular(g.radiusSmall * 2),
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
                  Text(set.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.title()),
                  SizedBox(height: home.spacer / 2),
                  Text(
                    set.language.nativeName,
                    style: context
                        .title(size: BaseSizes.textSmall)
                        .copyWith(fontWeight: FontWeight.w400),
                  ),
                  SizedBox(height: home.spacer),
                  Wrap(
                    spacing: home.spacer,
                    runSpacing: home.spacer,
                    children: [
                      // opens the detail pane with the cards of this set
                      PillButton(
                        icon: AppIcons.pencil,
                        label: AppText.edit,
                        color: AppColors.yellow,
                        onTap: onTap,
                      ),
                      PillButton(
                        icon: AppIcons.bookmark,
                        label: '${set.cards.length}/${FlashcardSet.maxCards}',
                        color: AppColors.lightGreen,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: home.spacer),
            Column(
              children: [
                IconOnlyButton(
                  icon: AppIcons.gameController,
                  onPressed: onStartGame,
                  buttonSize: small,
                  iconSize: menu.iconSize * 0.8,
                  radius: g.radiusNormal,
                  colorBackground: AppColors.pink,
                  colorIcon: AppColors.almostBlack,
                ),
                SizedBox(height: home.spacer),
                IconOnlyButton(
                  icon: AppIcons.arrowsRotateCwHorizontal,
                  onPressed: onCreateSchedule,
                  buttonSize: small,
                  iconSize: menu.iconSize * 0.8,
                  radius: g.radiusNormal,
                  colorBackground: AppColors.blue,
                  colorIcon: AppColors.almostBlack,
                  colorHover: AppColors.darkBlue,
                  colorPressed: AppColors.almostBlackBlue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}