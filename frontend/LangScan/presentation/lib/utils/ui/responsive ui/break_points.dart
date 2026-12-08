class BreakPoints {

  //breakpoints
  static const double widthUpperCompact = 600;
  static const double widthUpperMedium = 839;
  static const double widthUpperExpanded = 1199; //higher we have large screens

  //miminum margins
  static const double marginCompact = 16;
  static const double marginMedium = 24;
  static const double marginExpanded = 32;

  /// Returns a set scale so that the UI changes only if we switch to a 
  /// screen that hits one of the breakpoints
  /// [screenWidth]: The current width of the screen (e.g., MediaQuery.sizeOf(context).width)
  static double getScaleFactor(double screenWidth, double screenHeight) {

    final double wider = screenWidth >= screenHeight ? screenWidth : screenHeight;
    final double shorter = screenWidth >= screenHeight ? screenHeight : screenWidth;

    final aspectRatio = wider / shorter;

    double baseScale = switch (screenWidth) {
      < widthUpperCompact => 1.0,
      < widthUpperMedium => 1.10,
      < widthUpperExpanded => 1.20,
      _ => 1.30,
    };

    if(aspectRatio > 2.0 || aspectRatio < 0.65){
      baseScale = 1.0;
    }

    return baseScale;
  }

  //Returns the actual amount a component should be scaled by
  /// [screenWidth]: The current width of the screen (e.g., MediaQuery.sizeOf(context).width)
  /// [baseSize]: The size for phones (the smallest = default)
  static double scale(double screenWidth, double baseSize, double screenHeight) {
    final factor = getScaleFactor(screenWidth, screenHeight);
    return baseSize * factor;
  }


  //identifying the type of screen
  static bool isCompact(double width) => width < widthUpperCompact;
  static bool isMedium(double width) => width >= widthUpperCompact && width <= widthUpperMedium;
  static bool isExpanded(double width) => width > widthUpperMedium && width <= widthUpperExpanded;
  static bool isLarge(double width) => width > widthUpperExpanded;
}