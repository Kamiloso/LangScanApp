import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/responsive%20ui/break_points.dart';

extension ResponsiveContext on BuildContext {
// Because adaptive ui to screen size would entail passing the width or height 
// to different components, we had to create and extention that would fill
// these parameters automatically when a parent is given BuildContext

//screen size appears only once in code
  Size get _size => MediaQuery.sizeOf(this);

  double get responsiveMargin => BreakPoints.isCompact(_size.width)
    ? BreakPoints.marginCompact
    : BreakPoints.isMedium(_size.width)
      ? BreakPoints.marginMedium
      : BreakPoints.marginExpanded;


  //scale without asking for screenwidth every time
   double scale(double baseSize) {
    return BreakPoints.scale(_size.width, baseSize, _size.height);
  }

  double get getScreenWidth => _size.width;
  double get getScreenHeight => _size.height;

  //get screen type without asking for screen width
  bool get isCompact => BreakPoints.isCompact(_size.width);
  bool get isMedium => BreakPoints.isMedium(_size.width);
  bool get isExpanded => BreakPoints.isExpanded(_size.width);
  bool get isLarge => BreakPoints.isLarge(_size.width);
}