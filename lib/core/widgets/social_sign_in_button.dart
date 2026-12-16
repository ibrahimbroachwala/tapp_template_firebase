import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/spacing.dart';
import '../theme/app_spacing.dart';
import '../extensions/extensions.dart';

/// Which provider a [SocialSignInButton] signs in with.
enum SocialProvider { google, apple }

/// Full-width "Continue with Google / Apple" button, following each provider's
/// branding rules (Apple: black/white; Google: neutral with the "G" logo).
class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton({
    super.key,
    required this.provider,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final SocialProvider provider;
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final (background, foreground) = switch (provider) {
      // Apple asks for a black button on light backgrounds and a white one on dark.
      SocialProvider.apple => isDark ? (Colors.white, Colors.black) : (Colors.black, Colors.white),
      SocialProvider.google => isDark ? (const Color(0xFF131314), Colors.white) : (Colors.white, Colors.black87),
    };

    return OutlinedButton(
      onPressed: loading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(alpha: 0.6),
        side: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
      ),
      child: loading
          ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: foreground))
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                switch (provider) {
                  SocialProvider.google => SvgPicture.string(_googleLogo, height: 20),
                  SocialProvider.apple => Icon(Icons.apple, size: 24, color: foreground),
                },
                horizontalSpace(AppSpacing.md),
                Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
    );
  }
}

/// Google's multicolor "G" mark.
const _googleLogo = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">
<path fill="#FFC107" d="M43.6 20.5H42V20H24v8h11.3C33.7 32.7 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 12.9 4 4 12.9 4 24s8.9 20 20 20 20-8.9 20-20c0-1.3-.1-2.4-.4-3.5z"/>
<path fill="#FF3D00" d="M6.3 14.7l6.6 4.8C14.7 15.1 19 12 24 12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 16.3 4 9.7 8.3 6.3 14.7z"/>
<path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2C29.2 35.1 26.7 36 24 36c-5.2 0-9.6-3.3-11.3-8l-6.5 5C9.5 39.6 16.2 44 24 44z"/>
<path fill="#1976D2" d="M43.6 20.5H42V20H24v8h11.3c-.8 2.2-2.2 4.2-4.1 5.6l6.2 5.2C37 39.2 44 34 44 24c0-1.3-.1-2.4-.4-3.5z"/>
</svg>
''';
