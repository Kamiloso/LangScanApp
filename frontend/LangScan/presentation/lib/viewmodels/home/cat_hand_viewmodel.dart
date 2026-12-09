import 'package:flutter/material.dart';

class CatHandViewModel extends ChangeNotifier {
  bool _holding = false;
  String? _heldItem;
  Offset? _pointer;

  bool get holding => _holding;
  String get heldItem => _heldItem ?? "";
  Offset? get pointer => _pointer;

  void pickUp(String id) {
    _holding = true;
    _heldItem = id;
    notifyListeners();
  }

  void move(Offset globalPosition) {
    _pointer = globalPosition;
    notifyListeners();
  }

  void release() {
    _holding = false;
    _heldItem ="";
    _pointer = null;
    notifyListeners();
  }
}