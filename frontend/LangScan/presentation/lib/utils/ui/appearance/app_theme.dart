import 'dart:ui';

//the base color class
abstract class AppTheme {
  Color get almostBlack;
  Color get darkGreen;
  Color get green;
  Color get lightGreen;
  Color get greenHover;
  Color get extremelyLight;
  Color get pale;
  Color get pink;
  Color get blue;
  Color get darkBlue;
  Color get almostBlackBlue;
  Color get yellow;
  Color get red;
}


class DarkTheme implements AppTheme {
  const DarkTheme();

  @override
  Color get almostBlack => const Color(0xFF162224);
  @override
  Color get darkGreen => const Color(0xFF112a2a);
  @override
  Color get green => const Color(0xFF31634f);
  @override
  Color get lightGreen => const Color(0xFF68c58e);
  @override
  Color get greenHover => const Color(0xFF5aa177);
  @override
  Color get extremelyLight => const Color(0xFFc2e2cb);
  @override
  Color get pale => const Color(0xFFf0ebdf);
  @override
  Color get blue => const Color(0xFF81bbfe);
  @override
  Color get pink => const Color(0xFFff83c2);
  @override
  Color get darkBlue => const Color(0xFF4b70dd);
  @override
  Color get almostBlackBlue => const Color(0xFF242d65);
  @override
  Color get yellow => const Color(0xFFffc96b);
  @override
  Color get red => const Color(0xFFd33e59);
}

class LightTheme implements AppTheme {
  const LightTheme();

  @override
  Color get almostBlack => const Color(0xFFf0ebdf);
  @override
  Color get darkGreen => const Color(0xFFc2e2cb);
  @override
  Color get green => const Color(0xFF68c58e);
  @override
  Color get lightGreen => const Color(0xFF31634f);
  @override
  Color get greenHover => const Color(0xFF5aa177);
  @override
  Color get extremelyLight => const Color(0xFF112a2a);
  @override
  Color get pale => const Color(0xFF162224);
  @override
  Color get blue => const Color(0xFF81bbfe);
  @override
  Color get pink => const Color(0xFFff83c2);
  @override
  Color get darkBlue => const Color(0xFF4b70dd);
  @override
  Color get almostBlackBlue => const Color(0xFF242d65);
  @override
  Color get yellow => const Color(0xFFffc96b);
  @override
  Color get red => const Color(0xFFd33e59);
}