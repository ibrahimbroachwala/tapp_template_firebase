import 'package:material_ui/material_ui.dart';

/// Short names for things you read from the context in almost every widget.
///
///   context.colors.primary        instead of  Theme.of(context).colorScheme.primary
///   context.textTheme.bodyLarge   instead of  Theme.of(context).textTheme.bodyLarge
///   context.isDark                instead of  Theme.of(context).brightness == Brightness.dark
///   context.screenWidth           instead of  MediaQuery.sizeOf(context).width
extension ContextX on BuildContext {
  ThemeData get theme => Theme.of(this);

  /// The Material 3 color roles (primary, surface, onSurface, ...).
  /// For fixed brand/status colors, use `AppColors` instead.
  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  // MediaQuery.xOf(context) only rebuilds the widget when that one value changes.
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Safe-area insets (notch, home indicator).
  EdgeInsets get safePadding => MediaQuery.paddingOf(this);

  /// Closes the keyboard, e.g. when tapping outside a text field.
  void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
}

/// Small tweaks for text styles, used as `context.textTheme.titleLarge?.bold`.
extension TextStyleX on TextStyle {
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);
  TextStyle withColor(Color color) => copyWith(color: color);
}
