import 'package:flutter/material.dart';
import 'package:presentation/views/pages/ocr/ocr_overlay.dart';
import 'package:presentation/views/components/ocr_drop_zone.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/icons.dart';
import 'package:presentation/utils/ui/metrics/menu_layout_calculator.dart';
import 'package:presentation/viewmodels/ocr/ocr_viewmodel.dart';
import 'package:presentation/views/components/icon_only_button.dart';
import 'package:presentation/views/components/scroll_bar.dart';
import 'package:presentation/views/components/menu_bar.dart';
import 'package:presentation/utils/ui/responsive%20ui/responsive_context.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/views/components/two_column_layout.dart';
import 'package:provider/provider.dart';
import 'package:presentation/viewmodels/main_container/navigation_viewmodel.dart';
import 'package:presentation/viewmodels/main_container/theme_viewmodel.dart';
import 'package:presentation/views/pages/home/home_view.dart';
import 'package:presentation/views/pages/flashcards/flashcards_view.dart';
import 'package:presentation/views/pages/repetition/repetition_view.dart';
import 'package:presentation/views/pages/account/account_view.dart';
import 'package:presentation/views/pages/activities/activities_view.dart';

//this widget does not change only its child widgets
//we swap pages in menu
class MainContainer extends StatelessWidget {
  const MainContainer({super.key});

  Widget _buildPageFor(Pages page) {
    return switch (page) {
      Pages.home => const HomePage(),
      Pages.flashcards => const FlashcardsPage(),
      Pages.activities => const ActivitiesPage(),
      Pages.repetition => const RepetitionPage(),
      Pages.account => const AccountPage(),
    };
  }

  @override
  Widget build(BuildContext context){

    //metrics are just additional buildcontext that
    //are relevant only for certain pages
    //they mostly scale components
    final metrics = GlobalMetrics(context);
    final menuMetrics = Menulayoutcalculator(context);

    //theme and navigation
    final vm = context.watch<NavigationViewModel>();
    final isOcrOpen = context.select<OcrViewModel, bool>((vm) => vm.isOpen);
    context.watch<ThemeViewModel>();

    //currentPage
    final currentPageWidget = _buildPageFor(vm.currentPage(vm.selectedIndex));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(

            //only the background, its the same everywhere
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColors.green,
                    AppColors.darkGreen,
                    AppColors.almostBlack,
                  ],
                  stops: [0.0, 0.7, 0.9],
                  radius: 1.5,
                ),
              ),
            ),
          ),

          //left scroll it affects the contents of the current page only
          //does not affect the menu's position. It's child is the currentPage
          CustomScrollBar(
            width: metrics.scrollWidth, 
            radius: metrics.radiusSmall,
            topPadding: metrics.contentTopPadding + menuMetrics.menuHeight, 
            scrollOffset: metrics.scrollOffset,

            //the current page
            child: AdaptiveTwoColumnLayout(
              child: currentPageWidget,
            ),
          ),

          if (isOcrOpen) const OcrOverlay(),

          //the menu bar
          ExpandableMenu(
            screenWidth: context.getScreenWidth
          ),

          //button for themechanging (currently always visible)
          //might have to be changes when playing games/activities
          Positioned(
            top: metrics.contentTopPadding, 
            right: context.responsiveMargin,
            height: menuMetrics.menuHeight,
            child: Center(
              child: IconOnlyButton(
                icon: context.watch<ThemeViewModel>().isDark
                    ? AppIcons.sunHigh
                    : AppIcons.crescent,
                onPressed: () => context.read<ThemeViewModel>().toggleTheme(),
                buttonSize: menuMetrics.buttonSize,
                iconSize: menuMetrics.iconSize,
                radius: metrics.radiusNormal,
                colorBackground: AppColors.pale,
                colorIcon: AppColors.green
              ),
            ),
          ),

          //button for quick new flashcards (currently always visible)
          //might have to be changes when playing games/activities
          Positioned(
            right: context.responsiveMargin,
            bottom: context.responsiveMargin,
            height: menuMetrics.menuHeight,
            child: Center(
              child: IconOnlyButton(
                icon: AppIcons.camera,
                onPressed: () => context.read<OcrViewModel>().openOcrPage(),
                buttonSize: menuMetrics.buttonSize,
                iconSize: menuMetrics.iconSize,
                radius: metrics.radiusNormal,
                colorBackground: AppColors.blue,
                colorIcon: AppColors.pale,
                colorHover: AppColors.darkBlue,
                colorPressed: AppColors.almostBlackBlue,
              ),
            ),
          ),

          Positioned.fill(
            child: OcrDropZone(child: const SizedBox.expand()),
          ),
        ],
      )
    );
  }
}