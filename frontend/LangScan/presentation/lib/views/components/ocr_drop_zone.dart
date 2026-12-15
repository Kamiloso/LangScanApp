import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/file/image_files.dart';
import 'package:presentation/utils/platform/platform_info.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/metrics/main_container_metrics.dart';
import 'package:presentation/viewmodels/ocr/ocr_viewmodel.dart';
import 'package:provider/provider.dart';

/// Desktop only: images dropped anywhere on the window go to the OCR.
/// On mobile it just returns the child.
class OcrDropZone extends StatefulWidget {
  final Widget child;

  const OcrDropZone({super.key, required this.child});

  @override
  State<OcrDropZone> createState() => _OcrDropZoneState();
}

class _OcrDropZoneState extends State<OcrDropZone> {
  bool _dragging = false;

  void _onDrop(DropDoneDetails details) {
    setState(() => _dragging = false);
    final paths = ImageFiles.onlyImages(details.files.map((f) => f.path));
    context.read<OcrViewModel>().processFiles(paths);
  }

  @override
  Widget build(BuildContext context) {
    if (!PlatformInfo.isDesktop) return widget.child;

    final g = GlobalMetrics(context);

    return DropTarget(
      onDragEntered: (_) => setState(() => _dragging = true),
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: _onDrop,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_dragging)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.yellow,
                      width: g.spacer / 2,
                    ),
                    borderRadius: BorderRadius.circular(g.radiusSmall),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}