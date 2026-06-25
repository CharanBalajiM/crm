import 'package:flutter/material.dart';

class SizeConstants {
  //text_size
  static const double textXXLarge = 44.0;
  static const double textXLarge = 28.0;
  static const double textLarge = 24.0;
  static const double textXMedium = 22.0;
  static const double textLargeMedium = 20.0;
  static const double textMedium = 18.0;
  static const double textSmall = 16.0;
  static const double textRegular = 15.0;
  static const double textVSmall = 14.0;
  static const double textSemiSmall = 13.0;
  static const double textVVSmall = 12.0;
  static const double textSemiTiny = 11.0;
  static const double textTiny = 10.0;
  static const double textMicro = 9.0;

  //padding
  static const double defaultPadding = 12.0;
  static const double cardPadding = 20.0;

  //border_radius
  static const double defaultBorderRadius = 16.0;
  static const double iconBorderRadius = 8.0;
}

class ScreenConstants {
  //sceen_size
  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;
  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double heightPercent(BuildContext context, double percent) =>
      screenHeight(context) * percent / 100;
  static double widthPercent(BuildContext context, double percent) =>
      screenWidth(context) * percent / 100;
}

class WeightConstant {
  static const FontWeight bold = FontWeight.bold;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight light = FontWeight.w400;
}
