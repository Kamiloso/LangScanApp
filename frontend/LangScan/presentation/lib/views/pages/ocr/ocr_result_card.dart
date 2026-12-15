import 'package:domain/entities/ocr/ocr_image_result.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_typography.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/responsive%20ui/base_sizes.dart';
import 'package:presentation/utils/ui/text/app_text.dart';

/// Extracted text of one image.
class OcrResultCard extends StatelessWidget {
  final OcrImageResult result;
  final bool showName;

  const OcrResultCard({
    super.key,
    required this.result,
    required this.showName,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlobalMetrics(context);

    final body = context
        .title(size: BaseSizes.textMedium)
        .copyWith(fontWeight: FontWeight.w400);

    final isFailed = result.message.isNotEmpty && result.text.isEmpty;

    final (String content, Color color) = isFailed
        ? (AppText.ocrImageFailed, AppColors.red)
        : result.text.isEmpty
            ? (AppText.ocrNoText, AppColors.pale)
            : (result.text, AppColors.pale);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(g.spacer * 1.5),
      decoration: BoxDecoration(
        color: AppColors.almostBlack,
        borderRadius: BorderRadius.circular(g.radiusSmall * 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showName) ...[
            Text(result.name, style: context.title(size: BaseSizes.textSmall)),
            SizedBox(height: g.spacer / 2),
          ],
          SelectableText(content, style: body.copyWith(color: color)),
        ],
      ),
    );
  }
}