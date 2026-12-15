import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/ocr/ocr_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/pill_button.dart';
import 'package:provider/provider.dart';

class OcrProgressPanel extends StatelessWidget {
  const OcrProgressPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OcrViewModel>();
    final g = GlobalMetrics(context);
    final dark = AppColors.almostBlack;

    final title = vm.isLoadingModels
        ? AppText.ocrLoadingModels
        : '${AppText.ocrRecognizing} ${vm.doneCount}/${vm.totalCount}';

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: context.title().copyWith(color: dark)),
          if (vm.currentName != null && !vm.isLoadingModels) ...[
            SizedBox(height: g.spacer / 2),
            Text(
              vm.currentName!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context
                  .title(size: BaseSizes.textSmall)
                  .copyWith(color: dark, fontWeight: FontWeight.w400),
            ),
          ],
          SizedBox(height: g.spacer * 2),
          ClipRRect(
            borderRadius: BorderRadius.circular(g.radiusNormal),
            child: LinearProgressIndicator(
              value: vm.progress, // null = indeterminate
              minHeight: g.lifeBarHeight / 2,
              color: AppColors.yellow,
              backgroundColor: dark,
            ),
          ),
          SizedBox(height: g.spacer * 2),
          Align(
            alignment: Alignment.centerLeft,
            child: PillButton(
              icon: Icons.close,
              label: AppText.cancel,
              color: AppColors.red,
              onTap: vm.close,
            ),
          ),
        ],
      ),
    );
  }
}