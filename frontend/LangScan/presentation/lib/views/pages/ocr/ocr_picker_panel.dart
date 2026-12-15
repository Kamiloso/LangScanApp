import 'package:flutter/material.dart';
import 'package:presentation/utils/platform/platform_info.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/ocr/ocr_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/pill_button.dart';
import 'package:provider/provider.dart';

class OcrPickerPanel extends StatelessWidget {
  const OcrPickerPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OcrViewModel>();
    final g = GlobalMetrics(context);

    final body = context
        .title(size: BaseSizes.textMedium)
        .copyWith(fontWeight: FontWeight.w400);
    final hint =
        PlatformInfo.isDesktop ? AppText.ocrDropHint : AppText.ocrPickHint;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppText.ocrTitle.toUpperCase(),
            style: context
                .title(size: BaseSizes.textTitle)
                .copyWith(color: AppColors.almostBlack),
          ),
          SizedBox(height: g.spacer * 2),

          // the whole area is clickable (handy on a phone)
          GestureDetector(
            onTap: vm.pickAndProcess,
            child: Container(
              padding: EdgeInsets.all(g.spacer * 3),
              decoration: BoxDecoration(
                color: AppColors.almostBlack,
                borderRadius: BorderRadius.circular(g.radiusSmall * 2),
              ),
              child: Column(
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      size: g.iconSize * 2.5, color: AppColors.pale),
                  SizedBox(height: g.spacer),
                  Text(hint, textAlign: TextAlign.center, style: body),
                ],
              ),
            ),
          ),
          SizedBox(height: g.spacer * 2),

          if (vm.isLoadingModels)
            Padding(
              padding: EdgeInsets.only(bottom: g.spacer),
              child: Text(
                AppText.ocrLoadingModels,
                style: body.copyWith(color: AppColors.almostBlack),
              ),
            ),
          if (vm.modelError != null)
            Padding(
              padding: EdgeInsets.only(bottom: g.spacer),
              child: Text(
                '${AppText.ocrModelError}\n${vm.modelError}',
                style: body.copyWith(color: AppColors.red),
              ),
            ),

          Align(
            alignment: Alignment.centerLeft,
            child: PillButton(
              icon: Icons.add_photo_alternate_outlined,
              label: AppText.ocrChooseImages,
              color: AppColors.yellow,
              onTap: vm.pickAndProcess,
            ),
          ),
        ],
      ),
    );
  }
}