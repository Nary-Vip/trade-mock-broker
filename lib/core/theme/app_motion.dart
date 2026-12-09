import 'package:flutter/animation.dart';

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 250);
  static const flash = Duration(milliseconds: 300);
}

abstract final class AppCurves {
  static const standard = Curves.easeOutCubic;
  static const confirmationOvershoot = Curves.easeOutBack;
}
