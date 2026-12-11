import 'package:material_ui/material_ui.dart';

class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double section = 32;
  static const double pageMargin = 16;

  static const double minTouchTarget = 44;
  static const double primaryButtonHeight = 48;
}

class AppRadii {
  const AppRadii._();

  static const double sm = 8;
  static const double regular = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 9999;

  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius modal = BorderRadius.circular(xl);
  static final BorderRadius input = BorderRadius.circular(md);
  static final BorderRadius pill = BorderRadius.circular(full);
}

class AppMotion {
  const AppMotion._();

  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 240);
  static const Duration surfaceExit = Duration(milliseconds: 160);
  static const Curve enterCurve = Cubic(0.2, 0, 0, 1);
}
