import 'package:flutter/material.dart';

extension ScreenSize on BuildContext {
  bool isSmallScreen() {
    double heighOfScreen = MediaQuery.of(this).size.height;
    return heighOfScreen < 800;
  }
}

enum FontSizeKind {
  /// inline text caption
  caption,

  /// inline text description
  commonText,

  /// big buttons for full width of the screen, one or few in a row
  /// this kind is for CAPTION of the button
  buttonCaption,

  /// single screen with title and message;
  /// this kind is for TITLE
  screenTitleMessage,

  /// single screen with title and message;
  /// this kind is for MESSAGE
  screenContentMessage,

  /// this kind is for average text
  screenHint,
}

extension FontSize on BuildContext {
  double textFontSize(FontSizeKind kind) {
    switch (kind) {
      case FontSizeKind.caption:
        return isSmallScreen() ? 30 : 50;
      case FontSizeKind.commonText:
        return isSmallScreen() ? 17 : 22;

      case FontSizeKind.buttonCaption:
        double heighOfScreen = MediaQuery.of(this).size.height;
        const double occupiedScreenPart = 1 / 2;
        const double quantityOfPlaces = 24;
        return heighOfScreen * occupiedScreenPart / quantityOfPlaces;

      case FontSizeKind.screenTitleMessage:
        return isSmallScreen() ? 40 : 60;
      case FontSizeKind.screenContentMessage:
        return isSmallScreen() ? 30 : 40;
      case FontSizeKind.screenHint:
        return isSmallScreen() ? 18 : 20;
    }
  }
}
