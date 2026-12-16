/// Spacing scale. Use these instead of raw numbers so the app's rhythm stays
/// consistent and can be tuned in one place:
///
///   verticalSpace(AppSpacing.lg)
///   Padding(padding: const EdgeInsets.all(AppSpacing.xl), ...)
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii, used by the theme and the App* widgets.
abstract final class AppRadius {
  static const double sm = 8;
  static const double button = 14;
  static const double card = 16;
  static const double pill = 24;
}
