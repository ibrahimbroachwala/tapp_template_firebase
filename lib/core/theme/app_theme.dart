import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_fonts.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Material 3 light and dark themes.
///
/// Fonts:
/// - [_textTheme]: one font for headings (display / headline / titleLarge) and one
///   for everything else. Use the same font twice for a single-font app.
/// - [AppTextStyles]: named styles for special text (prices, counters, Arabic, …).
/// Screens only use these roles, never a font name. For production, bundle the
/// font files so they work offline (see README → Fonts).
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.seed, brightness: brightness);
    final base = ThemeData(colorScheme: colorScheme, useMaterial3: true);

    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      extensions: [AppTextStyles.of(colorScheme)],
      appBarTheme: const AppBarTheme(centerTitle: true),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    final heading = GoogleFonts.getTextTheme(AppFonts.heading, base);
    final body = GoogleFonts.getTextTheme(AppFonts.body, base);
    // Body font everywhere, heading font for the large roles. titleLarge is also
    // used for app bar titles.
    return body.copyWith(
      displayLarge: heading.displayLarge,
      displayMedium: heading.displayMedium,
      displaySmall: heading.displaySmall,
      headlineLarge: heading.headlineLarge,
      headlineMedium: heading.headlineMedium,
      headlineSmall: heading.headlineSmall,
      titleLarge: heading.titleLarge,
    );
  }
}
