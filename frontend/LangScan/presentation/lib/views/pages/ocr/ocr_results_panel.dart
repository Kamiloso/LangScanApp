import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/utils/ui/text/app_text.dart';
import 'package:presentation/viewmodels/ocr/ocr_viewmodel.dart';
import 'package:presentation/views/components/panel.dart';
import 'package:presentation/views/components/pill_button.dart';
import 'package:presentation/views/pages/ocr/ocr_result_card.dart';
import 'package:provider/provider.dart';

class OcrResultsPanel extends StatelessWidget {
  const OcrResultsPanel({super.key});

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppText.ocrCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OcrViewModel>();
    final g = GlobalMetrics(context);
    final results = vm.results;
    final text = vm.combinedText;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final r in results) ...[
            OcrResultCard(result: r, showName: results.length > 1),
            SizedBox(height: g.spacer),
          ],
          SizedBox(height: g.spacer),
          Wrap(
            spacing: g.spacer,
            runSpacing: g.spacer,
            children: [
              PillButton(
                icon: Icons.copy,
                label: AppText.ocrCopy,
                color: AppColors.yellow,
                onTap: text.isEmpty ? null : () => _copy(context, text),
              ),
              // for now: back to the page that was open before
              PillButton(
                icon: Icons.check,
                label: AppText.ocrDone,
                color: AppColors.blue,
                onTap: vm.close,
              ),
            ],
          ),
        ],
      ),
    );
  }
}