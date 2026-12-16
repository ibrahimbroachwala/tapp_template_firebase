import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../errors/app_exception_l10n.dart';
import '../l10n/l10n.dart';
import '../router/navigator_key.dart';
import '../theme/app_colors.dart';
import '../utils/spacing.dart';
import '../theme/app_spacing.dart';

/// Short messages at the bottom of the screen. Works with or without a BuildContext,
/// so controllers and services can call it too:
///
///   AppToast.success('Saved');
///   AppToast.info(context.l10n.restoreNothing);
///   AppToast.exception(error);          // localized message for any error
///
/// Without a context the toast goes into the root navigator's overlay, which is
/// inside MaterialApp, so it still gets the app theme and `context.l10n`.
/// Pass `context:` only when you need the toast in a different overlay, e.g. a
/// nested Navigator.
///
/// Prefer showing errors from the UI (`ref.listen` on an AsyncValue, see
/// SignInScreen) and use the context-free call for fire-and-forget messages.
abstract final class AppToast {
  static void success(String message, {BuildContext? context}) => _show(
    context: context,
    icon: Icons.check_circle_rounded,
    color: (_) => AppColors.success,
    message: (_) => message,
  );

  static void error(String message, {BuildContext? context}) =>
      _show(context: context, icon: Icons.error_rounded, color: (_) => AppColors.error, message: (_) => message);

  static void info(String message, {BuildContext? context}) => _show(
    context: context,
    icon: Icons.info_rounded,
    color: (context) => Theme.of(context).colorScheme.primary,
    message: (_) => message,
  );

  /// Shows the user-facing message for [error] (an AppException or anything else).
  /// The message is localized when the toast is built, so callers need no l10n.
  static void exception(Object error, {BuildContext? context}) => _show(
    context: context,
    icon: Icons.error_rounded,
    color: (_) => AppColors.error,
    message: (context) => error.localizedMessage(context.l10n),
  );

  /// Color and message are resolved with the toast's own context (inside MaterialApp),
  /// not the caller's, which may be null.
  static void _show({
    required BuildContext? context,
    required IconData icon,
    required Color Function(BuildContext context) color,
    required String Function(BuildContext context) message,
  }) {
    final overlay = context == null ? rootNavigatorKey.currentState?.overlay : null;
    if (context == null && overlay == null) return; // app not built yet

    toastification.showCustom(
      context: context,
      overlayState: overlay,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: const Duration(seconds: 3),
      builder: (context, item) => _Toast(
        message: message(context),
        icon: icon,
        color: color(context),
        onTap: () => toastification.dismissById(item.id),
      ),
    );
  }
}

/// A rounded pill on the theme's surface color with a small status icon.
class _Toast extends StatelessWidget {
  const _Toast({required this.message, required this.icon, required this.color, required this.onTap});

  final String message;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Material(
            color: scheme.inverseSurface,
            elevation: 4,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: color, size: 20),
                    horizontalSpace(AppSpacing.sm),
                    Flexible(
                      child: Text(
                        message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
