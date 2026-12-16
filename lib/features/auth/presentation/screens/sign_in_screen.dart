import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/social_sign_in_button.dart';
import '../../data/auth_repository_impl.dart';
import '../controllers/auth_controller.dart';
import '../providers/auth_providers.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/theme/app_spacing.dart';

/// Google + Apple sign-in, plus "Continue as guest".
///
/// Shown at first launch, and from Settings → Sign in for guests (then it has a
/// close button instead of the guest option).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  /// Which button shows the spinner while signing in.
  SocialProvider? _pending;

  /// Guests are allowed on Sign in (so they can open it from Settings later),
  /// so the router won't move them away: go to Home ourselves.
  Future<void> _continueAsGuest() async {
    await ref.read(guestModeProvider.notifier).enter();
    if (mounted) context.go(Routes.home);
  }

  Future<void> _signIn(SocialProvider provider) async {
    setState(() => _pending = provider);
    final controller = ref.read(authControllerProvider.notifier);
    switch (provider) {
      case SocialProvider.google:
        await controller.signInWithGoogle();
      case SocialProvider.apple:
        await controller.signInWithApple();
    }
    if (mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isGuest = ref.watch(guestModeProvider);
    final appleAvailable = ref.watch(authRepositoryProvider).isAppleSignInAvailable;

    ref.listen(authControllerProvider, (_, state) {
      if (state case AsyncError(:final error)) AppToast.exception(error);
    });

    return Scaffold(
      appBar: isGuest && context.canPop() ? AppBar(leading: const CloseButton()) : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // Replace with your logo, e.g. SvgPicture.asset('assets/images/logo.svg').
              Icon(
                Icons.auto_awesome_rounded,
                size: 72,
                color: theme.colorScheme.primary,
              ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
              verticalSpace(AppSpacing.xl),
              Text(
                l10n.signInTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              verticalSpace(AppSpacing.sm),
              Text(
                l10n.signInSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const Spacer(flex: 2),
              SocialSignInButton(
                provider: SocialProvider.google,
                label: l10n.signInWithGoogle,
                loading: _pending == SocialProvider.google,
                onPressed: _pending == null ? () => _signIn(SocialProvider.google) : null,
              ),
              if (appleAvailable) ...[
                verticalSpace(AppSpacing.md),
                SocialSignInButton(
                  provider: SocialProvider.apple,
                  label: l10n.signInWithApple,
                  loading: _pending == SocialProvider.apple,
                  onPressed: _pending == null ? () => _signIn(SocialProvider.apple) : null,
                ),
              ],
              if (!isGuest) ...[
                verticalSpace(AppSpacing.md),
                AppButton.text(label: l10n.continueAsGuest, onPressed: _pending == null ? _continueAsGuest : null),
              ],
              verticalSpace(AppSpacing.sm),
              Text(
                AppConfig.appName,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
