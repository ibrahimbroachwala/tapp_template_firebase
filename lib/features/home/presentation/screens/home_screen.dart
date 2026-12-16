import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../purchases/presentation/providers/purchases_providers.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/theme/app_spacing.dart';

/// Placeholder Home screen: shows who is signed in and links to Premium and Settings.
/// Replace the body with your app.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final isPremium = ref.watch(isPremiumProvider).value ?? false;
    final name = user?.nameOrEmail;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Center(
              child: AppImage(
                user?.photoUrl,
                width: 80,
                height: 80,
                circle: true,
                fallback: const Icon(Icons.person_rounded, size: 40),
              ),
            ),
            verticalSpace(AppSpacing.lg),
            Text(
              name == null ? l10n.homeGuest : l10n.homeGreeting(name),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            verticalSpace(AppSpacing.sm),
            Text(l10n.homeStartHere, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
            verticalSpace(AppSpacing.xxl),
            if (isPremium)
              AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: Icon(Icons.workspace_premium_rounded, color: theme.colorScheme.primary),
                  title: Text(l10n.youArePremium),
                ),
              )
            else
              AppButton.primary(
                label: l10n.goPremium,
                icon: Icons.workspace_premium_rounded,
                onPressed: () => context.push('${Routes.paywall}?source=home'),
              ),
          ].animate(interval: 60.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1),
        ),
      ),
    );
  }
}
