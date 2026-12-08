import 'package:flutter/material.dart';
import 'package:presentation/utils/ui/appearance/app_colors.dart';
import 'package:presentation/utils/ui/appearance/app_theme.dart';

class ThemeViewModel extends ChangeNotifier {
  bool _isDark = true;
  bool get isDark => _isDark;

  final DarkTheme _dark = DarkTheme();
  final LightTheme _light = LightTheme();

  AppTheme get currentTheme => _isDark ? _dark : _light;

  void _setMode(bool isDark) {
    if(_isDark == isDark) return;
    _isDark = isDark;
    AppColors.syncTheme(currentTheme);
    notifyListeners();
  }

  void toggleTheme() {
    _setMode(!_isDark);
  }
}