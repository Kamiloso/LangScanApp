import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/column_layout_settings.dart';
import 'package:presentation/viewmodels/ocr/ocr_viewmodel.dart';
import 'package:presentation/views/components/two_column_layout.dart';
import 'package:presentation/views/pages/ocr/ocr_picker_panel.dart';
import 'package:presentation/views/pages/ocr/ocr_progress_panel.dart';
import 'package:presentation/views/pages/ocr/ocr_results_panel.dart';
import 'package:provider/provider.dart';

class OcrPage extends StatelessWidget implements ColumnLayoutSettings {
  const OcrPage({super.key});

  @override
  ColumnLayoutMode get columnLayoutMode => ColumnLayoutMode.singleChild;

  @override
  bool get isSecondaryColumnActive => false;

  @override
  Widget buildPrimaryColumn(BuildContext context) {
    final status = context.watch<OcrViewModel>().status;

    // no `const` on purpose, see OcrOverlay (static AppColors)
    return switch (status) {
      OcrStatus.selecting => OcrPickerPanel(),
      OcrStatus.processing => OcrProgressPanel(),
      OcrStatus.finished => OcrResultsPanel(),
    };
  }

  @override
  Widget? buildSecondaryColumn(BuildContext context) => null;

  @override
  Widget build(BuildContext context) {
    return AdaptiveTwoColumnLayout(child: this);
  }
}