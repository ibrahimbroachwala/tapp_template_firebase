import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_fonts.dart';

/// Named text styles for things Material's TextTheme has no role for
/// (prices, big counters, Arabic text, …). They live in the theme, so they
/// follow light/dark mode and a font change happens in one place.
///
///   Text(price, style: context.styles.price)
///
/// To add a style: add a field, set it in [of], and add it to [copyWith] and [lerp].
/// For normal text, use the TextTheme roles instead (`context.textTheme.bodyMedium`).
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({required this.price});

  /// Prices on the paywall.
  final TextStyle price;

  /// Builds the styles for one color scheme (called once for light, once for dark).
  factory AppTextStyles.of(ColorScheme colors) => AppTextStyles(
    price: GoogleFonts.getFont(AppFonts.heading, fontSize: 18, fontWeight: FontWeight.w600, color: colors.primary),
  );

  @override
  AppTextStyles copyWith({TextStyle? price}) => AppTextStyles(price: price ?? this.price);

  /// Animates between light and dark styles when the theme changes.
  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other == null) return this;
    return AppTextStyles(price: TextStyle.lerp(price, other.price, t)!);
  }
}

extension AppTextStylesContext on BuildContext {
  /// The app's named text styles: `context.styles.price`.
  AppTextStyles get styles => Theme.of(this).extension<AppTextStyles>()!;
}
