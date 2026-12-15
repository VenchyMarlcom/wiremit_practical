import 'package:flutter/widgets.dart';

abstract final class WmText {
  static const display = TextStyle(
    fontFamily: 'Poppins',
    package: 'wm_ui',
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
  );

  static const title = TextStyle(
    fontFamily: 'Poppins',
    package: 'wm_ui',
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
  );

  static const heading = TextStyle(
    fontFamily: 'Poppins',
    package: 'wm_ui',
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
  );

  static const body = TextStyle(
    fontFamily: 'Poppins',
    package: 'wm_ui',
    fontSize: 15,
    height:  22 / 15,
    fontWeight: FontWeight.w400,
  );

  static const caption = TextStyle(
    fontFamily: 'Poppins',
    package: 'wm_ui',
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );

  static const button = TextStyle(
    fontFamily: 'Poppins',
    package: 'wm_ui',
    fontSize: 15,
    height: 20/ 15,
    fontWeight: FontWeight.w600,
  );

  
}