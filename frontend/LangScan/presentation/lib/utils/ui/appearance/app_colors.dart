import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_theme.dart';

//the same system as with UI text translations this one here provides the
//colors for the selected color mode
//to add new color update DarkTheme, LightTheme and AppTheme

class AppColors {
  static AppTheme _current = const DarkTheme();

  static void syncTheme(AppTheme theme){
    _current = theme;
  }

  static Color get almostBlack => _current.almostBlack;
  static Color get darkGreen => _current.darkGreen;
  static Color get green => _current.green;
  static Color get lightGreen => _current.lightGreen;
  static Color get greenHover => _current.greenHover;
  static Color get extremelyLight => _current.extremelyLight;
  static Color get pale => _current.pale;
  static Color get blue => _current.blue;
  static Color get pink => _current.pink;
  static Color get darkBlue => _current.darkBlue;
  static Color get almostBlackBlue => _current.almostBlackBlue;
  static Color get yellow => _current.yellow;
  static Color get red => _current.red;
}

