import 'package:flutter/material.dart';

class ResponsiveHelper {
  static const double mobileBreakpoint = 800;
  static const double tabletBreakpoint = 1100;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint;

  static double contentHorizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width > 1400) return 48;
    if (width > 1000) return 32;
    if (width > 800) return 24;
    return 16;
  }
}

