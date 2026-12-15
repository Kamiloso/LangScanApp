import 'package:flutter/material.dart';
import 'package:presentation/viewmodels/main_container/theme_viewmodel.dart';
import 'package:presentation/views/components/app_background.dart';
import 'package:presentation/views/components/page_scroll_area.dart';
import 'package:presentation/views/components/two_column_layout.dart';
import 'package:presentation/views/pages/ocr/ocr_view.dart';
import 'package:provider/provider.dart';

/// Lies over the current page. It is placed under the menu in the Stack
/// of MainContainer, so the menu stays visible and usable.
class OcrOverlay extends StatelessWidget {
  const OcrOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    // AppColors is static: rebuild on theme change. The widgets below are
    // intentionally created without `const`, so they get rebuilt as well.
    context.watch<ThemeViewModel>();

    return Positioned.fill(
      child: Stack(
        children: [
          const AppBackground(),
          PageScrollArea(
            child: AdaptiveTwoColumnLayout(child: OcrPage()),
          ),
        ],
      ),
    );
  }
}