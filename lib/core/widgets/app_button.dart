import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../utils/spacing.dart';

enum _Variant { primary, secondary, text }

/// The app's buttons. Shape, height and colors come from the theme
/// (app_theme.dart), so restyling buttons app-wide happens there.
///
///   AppButton.primary(label: 'Continue', onPressed: _next)
///   AppButton.secondary(label: 'Share', icon: Icons.ios_share, onPressed: _share)
///   AppButton.text(label: 'Skip', onPressed: _skip)
///
/// `loading: true` shows a spinner and disables the button.
/// Primary and secondary buttons fill the width (minimumSize in the theme).
class AppButton extends StatelessWidget {
  const AppButton.primary({super.key, required this.label, required this.onPressed, this.icon, this.loading = false})
    : _variant = _Variant.primary;

  const AppButton.secondary({super.key, required this.label, required this.onPressed, this.icon, this.loading = false})
    : _variant = _Variant.secondary;

  const AppButton.text({super.key, required this.label, required this.onPressed, this.icon, this.loading = false})
    : _variant = _Variant.text;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final _Variant _variant;

  @override
  Widget build(BuildContext context) {
    final onPressed = loading ? null : this.onPressed;
    final child = loading
        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), horizontalSpace(AppSpacing.sm)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    return switch (_variant) {
      _Variant.primary => FilledButton(onPressed: onPressed, child: child),
      _Variant.secondary => OutlinedButton(onPressed: onPressed, child: child),
      _Variant.text => TextButton(onPressed: onPressed, child: child),
    };
  }
}
