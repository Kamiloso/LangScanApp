import 'package:flutter/material.dart';

///each page will implement these settings, so that
///we can use the same layout for every page and still have
///the option to make it have two columns
enum ColumnLayoutMode{
  singleChild,
  alwaysTwoColumnLayout,
  occasionalTwoColumnLayout
}

abstract class ColumnLayoutSettings {

  //can allow two columns but for smaller 
  //screens it should have only one column)
  ColumnLayoutMode get columnLayoutMode;

  //is the secondaryCollumn currenlty on
  bool get isSecondaryColumnActive => false;

  //the widgets from the first collum
  Widget buildPrimaryColumn(BuildContext context);

  //if the screen is too small the contents of the second column 
  //will render in the first column
  Widget? buildSecondaryColumn(BuildContext context) => null;
}