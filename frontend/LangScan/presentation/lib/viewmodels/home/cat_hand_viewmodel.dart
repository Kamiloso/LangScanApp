import 'package:flutter/material.dart';

/// Informuje kota, że użytkownik trzyma jedzenie/picie i gdzie jest palec/kursor.
class CatHandViewModel extends ChangeNotifier {
  bool _holding = false;
  Offset? _pointer;

  bool get holding => _holding;
  Offset? get pointer => _pointer;

  void pickUp() {
    _holding = true;
    notifyListeners();
  }

  void move(Offset globalPosition) {
    _pointer = globalPosition;
    notifyListeners();
  }

  void release() {
    _holding = false;
    _pointer = null;
    notifyListeners();
  }
}