import 'package:flutter/widgets.dart';

abstract final class WmSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double screen = 20;
}

abstract final class WmRadius {
  static const double input = 8;
  static const double card = 12;
  static const double pill = 999;
}

abstract final class WmSize {
  static const double touchTarget = 48;
  static const double button = 52;
  static const double icon = 24;
}

abstract final class WmMotion {
  static const Duration base = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  static Duration of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;
}