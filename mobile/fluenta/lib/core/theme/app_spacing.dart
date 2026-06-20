/// Design token: Spacing scale (4pt grid).
///
/// Use for padding, margins, and gaps between elements. Sticking to this
/// scale keeps vertical/horizontal rhythm consistent across screens.
///
/// Guidance:
///  - [xxs]/[xs] — tight gaps inside a component (icon ↔ label).
///  - [sm]/[md]  — gaps between related elements.
///  - [lg]       — default card inner padding & screen horizontal padding.
///  - [xl]/[xxl] — section spacing.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  /// Default horizontal padding for screen content.
  static const double screenH = lg; // 20
}
