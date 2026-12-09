import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/responsive%20ui/responsive_context.dart';

class CustomScrollBar extends StatefulWidget {
  final double width;
  final double radius;
  final Widget child;
  final double topPadding;
  final double scrollOffset;

  const CustomScrollBar ({
    super.key,
    required this.width,
    required this.radius,
    required this.child,
    required this.topPadding,
    required this.scrollOffset
  });

  @override
  State<CustomScrollBar> createState() => _CustomScrollBarState();
}

class _CustomScrollBarState extends State<CustomScrollBar> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    return Positioned.fill(
      child: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: RawScrollbar(
              thumbVisibility: true,
              trackVisibility: true,
              thickness: widget.width,
              radius: Radius.circular(widget.radius),
              thumbColor: AppColors.extremelyLight,
              trackColor: AppColors.lightGreen,
              trackBorderColor: Colors.transparent,
              controller: _scrollController,
              padding: EdgeInsets.only(
                left: widget.scrollOffset,
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: widget.width + widget.scrollOffset,
                      top: widget.topPadding + context.responsiveMargin,
                      right: context.responsiveMargin,
                      bottom: context.responsiveMargin
                    ),
                    child: widget.child,
                  ),
                ),
              ),
              )
            )
        )
      )
    );
  }
}