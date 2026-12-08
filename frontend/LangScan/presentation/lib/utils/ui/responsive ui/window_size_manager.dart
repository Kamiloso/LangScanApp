import 'package:flutter/foundation.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive ui/base_sizes.dart';

///we have to make certain that a window can't be made smaller than a certain size
class WindowSizeManager {
  static bool get _isDesktop {
    if (kIsWeb) return false;
    return switch (defaultTargetPlatform) {
      TargetPlatform.windows ||
      TargetPlatform.macOS ||
      TargetPlatform.linux => true,
      _ => false,
    };
  }

  //we set the minimum size only for dekstop version of the app
  static void setMinimumSize() {
    if (!_isDesktop) return;

    final window = WindowManager.instance.getCurrent();
    if (window == null) return;

    window.minimumSize =
        const Size(BaseSizes.minWidth, BaseSizes.minHeight).toNative();
  }
}