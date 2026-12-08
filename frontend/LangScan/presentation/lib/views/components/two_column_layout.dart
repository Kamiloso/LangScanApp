import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/column_layout_settings.dart';
import 'package:presentation/utils/ui/responsive%20ui/responsive_context.dart';

class AdaptiveTwoColumnLayout extends StatelessWidget {
  final Widget child;

  const AdaptiveTwoColumnLayout({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = context.isMedium || context.isExpanded || context.isLarge;

    final mainWidget = child as ColumnLayoutSettings;
    final secondChild = mainWidget.buildSecondaryColumn(context);

    final shouldShowTwoColumns = isWide &&
        secondChild != null &&
        switch (mainWidget.columnLayoutMode) {
          ColumnLayoutMode.singleChild => false,
          ColumnLayoutMode.alwaysTwoColumnLayout => true,
          ColumnLayoutMode.occasionalTwoColumnLayout =>
            mainWidget.isSecondaryColumnActive
        };

    return TwoColumnLayoutScope(
      isSecondColumnRendered: shouldShowTwoColumns,
      child: Builder(
        builder: (scopedContext) {
          final primaryChild = mainWidget.buildPrimaryColumn(scopedContext);

          if (!shouldShowTwoColumns) {
            return primaryChild;
          }

          return Container(
            padding: EdgeInsets.all(scopedContext.responsiveMargin),
            child: Row(
              children: [
                Expanded(child: primaryChild),
                SizedBox(width: scopedContext.responsiveMargin),
                Expanded(child: secondChild),
              ],
            ),
          );
        },
      ),
    );
  }
}

class TwoColumnLayoutScope extends InheritedWidget {
  final bool isSecondColumnRendered;

  const TwoColumnLayoutScope({
    super.key,
    required this.isSecondColumnRendered,
    required super.child,
  });

  static bool of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<TwoColumnLayoutScope>();
    return scope?.isSecondColumnRendered ?? false;
  }

  @override
  bool updateShouldNotify(TwoColumnLayoutScope oldWidget) {
    return isSecondColumnRendered != oldWidget.isSecondColumnRendered;
  }
}