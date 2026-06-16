import 'package:flutter/material.dart';

/// Breakpoint definitions for responsive design
class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
  static const double wideDesktop = 1440;
}

/// Screen type based on width
enum ScreenType { mobile, tablet, desktop, wideDesktop }

/// Responsive helper for building adaptive UIs
class ResponsiveHelper {
  final BuildContext context;

  ResponsiveHelper.of(this.context);

  Size get screenSize => MediaQuery.sizeOf(context);
  double get width => screenSize.width;
  double get height => screenSize.height;

  /// Current screen type
  ScreenType get screenType {
    if (width < Breakpoints.mobile) return ScreenType.mobile;
    if (width < Breakpoints.tablet) return ScreenType.tablet;
    if (width < Breakpoints.desktop) return ScreenType.desktop;
    return ScreenType.wideDesktop;
  }

  bool get isMobile => width < Breakpoints.mobile;
  bool get isTablet => width >= Breakpoints.mobile && width < Breakpoints.desktop;
  bool get isDesktop => width >= Breakpoints.desktop;
  bool get isWideDesktop => width >= Breakpoints.wideDesktop;

  /// Cross-axis count for grids
  int gridCrossAxisCount({
    int mobile = 2,
    int tablet = 3,
    int desktop = 4,
    int wideDesktop = 6,
  }) {
    switch (screenType) {
      case ScreenType.mobile:
        return mobile;
      case ScreenType.tablet:
        return tablet;
      case ScreenType.desktop:
        return desktop;
      case ScreenType.wideDesktop:
        return wideDesktop;
    }
  }

  /// Responsive padding
  EdgeInsets responsivePadding({
    EdgeInsets? mobile,
    EdgeInsets? tablet,
    EdgeInsets? desktop,
  }) {
    switch (screenType) {
      case ScreenType.mobile:
        return mobile ?? const EdgeInsets.all(12);
      case ScreenType.tablet:
        return tablet ?? const EdgeInsets.all(20);
      case ScreenType.desktop:
      case ScreenType.wideDesktop:
        return desktop ?? const EdgeInsets.all(28);
    }
  }

  /// Responsive font size
  double responsiveFontSize({
    required double base,
    double? mobile,
    double? tablet,
    double? desktop,
  }) {
    switch (screenType) {
      case ScreenType.mobile:
        return mobile ?? base * 0.85;
      case ScreenType.tablet:
        return tablet ?? base * 0.95;
      case ScreenType.desktop:
      case ScreenType.wideDesktop:
        return desktop ?? base;
    }
  }
}

/// Extension for easier access
extension ResponsiveContext on BuildContext {
  ResponsiveHelper get responsive => ResponsiveHelper.of(this);
  Size get screenSize => MediaQuery.sizeOf(this);
  bool get isMobile => screenSize.width < Breakpoints.mobile;
  bool get isTablet => screenSize.width >= Breakpoints.mobile && screenSize.width < Breakpoints.desktop;
  bool get isDesktop => screenSize.width >= Breakpoints.desktop;
}

/// Widget that rebuilds based on screen size
class ResponsiveBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? wideDesktop;

  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.wideDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width >= Breakpoints.wideDesktop && wideDesktop != null) {
      return wideDesktop!;
    }
    if (width >= Breakpoints.desktop && desktop != null) {
      return desktop!;
    }
    if (width >= Breakpoints.tablet && tablet != null) {
      return tablet!;
    }
    return mobile;
  }
}

/// Responsive layout that switches between row/column
class ResponsiveRowColumn extends StatelessWidget {
  final List<Widget> children;
  final double breakpoint;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  const ResponsiveRowColumn({
    super.key,
    required this.children,
    this.breakpoint = Breakpoints.tablet,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
  });

  @override
  Widget build(BuildContext context) {
    final isRow = MediaQuery.sizeOf(context).width >= breakpoint;

    if (isRow) {
      return Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children,
      );
    }

    return Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: children,
    );
  }
}
