import 'package:flutter/material.dart';

/// Three-breakpoint system:
///   mobile  < 600
///   tablet  600–1023
///   desktop ≥ 1024
enum Breakpoint { mobile, tablet, desktop }

extension ResponsiveX on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  Breakpoint get breakpoint {
    final w = screenWidth;
    if (w >= 1024) return Breakpoint.desktop;
    if (w >= 600) return Breakpoint.tablet;
    return Breakpoint.mobile;
  }

  bool get isMobile => breakpoint == Breakpoint.mobile;
  bool get isTablet => breakpoint == Breakpoint.tablet;
  bool get isDesktop => breakpoint == Breakpoint.desktop;

  /// Pick a value per breakpoint. `tablet` falls back to desktop.
  T resp<T>({required T mobile, T? tablet, required T desktop}) {
    switch (breakpoint) {
      case Breakpoint.mobile:
        return mobile;
      case Breakpoint.tablet:
        return tablet ?? desktop;
      case Breakpoint.desktop:
        return desktop;
    }
  }
}
