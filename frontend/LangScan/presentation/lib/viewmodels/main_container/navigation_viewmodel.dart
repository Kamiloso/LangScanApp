import 'package:flutter/material.dart';

enum Pages {
  home,
  flashcards,
  activities,
  repetition,
  account,
}

class NavigationViewModel extends ChangeNotifier{
// Viewmodel for toggling the menu, switching pages in Theme
// subcontainer. Stores states so the widgets can be stateless

  bool _isMenuExpanded = false;
  bool get isMenuExpanded => _isMenuExpanded;

  int _selectedButton = 0;
  int get selectedIndex => _selectedButton;

  static const List<Pages> _pagesByIndex = [
    Pages.home,
    Pages.flashcards,
    Pages.activities,
    Pages.repetition,
    Pages.account
  ];
  

  Pages currentPage(int index) => _pagesByIndex[index];

  void toggleMenu(){
    _isMenuExpanded = !_isMenuExpanded;
    notifyListeners();
  }

  void selectPage(Pages page){
    _selectedButton = switch (page) {
      Pages.home => 0,
      Pages.flashcards => 1,
      Pages.activities => 2,
      Pages.repetition => 3,
      Pages.account => 4,
    };
    notifyListeners();
  }
}