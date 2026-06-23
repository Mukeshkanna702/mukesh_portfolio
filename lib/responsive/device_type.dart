import 'package:flutter/material.dart';
import 'breakpoints.dart';

enum DeviceType { mobileSmall, mobileLarge, tablet, laptop, desktop, ultraWide, tv }

class DeviceTypeHelper {
  DeviceTypeHelper._();

  static DeviceType of(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w <= Breakpoints.mobileSmall) return DeviceType.mobileSmall;
    if (w <= Breakpoints.mobileLarge) return DeviceType.mobileLarge;
    if (w <= Breakpoints.tablet)      return DeviceType.tablet;
    if (w <= Breakpoints.laptop)      return DeviceType.laptop;
    if (w <= Breakpoints.desktop)     return DeviceType.desktop;
    if (w <= Breakpoints.ultraWide)   return DeviceType.ultraWide;
    return DeviceType.tv;
  }

  static bool isMobile(BuildContext context) {
    final t = of(context);
    return t == DeviceType.mobileSmall || t == DeviceType.mobileLarge;
  }

  static bool isTabletOrBelow(BuildContext context) {
    final t = of(context);
    return t == DeviceType.mobileSmall || t == DeviceType.mobileLarge || t == DeviceType.tablet;
  }

  static bool isDesktop(BuildContext context) {
    final t = of(context);
    return t == DeviceType.laptop || t == DeviceType.desktop ||
           t == DeviceType.ultraWide || t == DeviceType.tv;
  }

  static bool isLarge(BuildContext context) {
    final t = of(context);
    return t == DeviceType.ultraWide || t == DeviceType.tv;
  }

  static double contentMaxWidth(BuildContext context) {
    final t = of(context);
    switch (t) {
      case DeviceType.mobileSmall: return 480;
      case DeviceType.mobileLarge: return 720;
      case DeviceType.tablet:      return 960;
      case DeviceType.laptop:      return 1200;
      case DeviceType.desktop:     return 1400;
      case DeviceType.ultraWide:   return 1600;
      case DeviceType.tv:          return 2000;
    }
  }
}
