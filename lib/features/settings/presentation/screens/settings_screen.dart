import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/services/analytics/analytics_events.dart';
import '../../../../core/services/analytics/analytics_service.dart';
import '../../../../core/services/feedback/feedback_service.dart';
import '../../../../core/services/haptics/haptics.dart';
import '../../../../core/services/push/push_service.dart';
import '../../../../core/services/review/review_service.dart';
import '../../../../core/services/share/share_service.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/utils/open_url.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../purchases/data/revenuecat_purchases_repository.dart';
import '../../../purchases/presentation/providers/purchases_providers.dart';
import '../widgets/settings_section.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/theme/app_spacing.dart';

/// Account, premium, appearance, notifications, support, legal and app version.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final isPremium = ref.watch(isPremiumProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // --- Account ---
          SettingsSection(
            title: l10n.settingsAccount,
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline_rounded),
                title: Text(
                  user == null ? l10n.guestAccount : l10n.signedInAs(user.nameOrEmail ?? user.email ?? user.id),
                ),
              ),
              if (user == null)
                ListTile(
                  leading: const Icon(Icons.login_rounded),
                  title: Text(l10n.signIn),
                  onTap: () => context.push(Routes.signIn),
                )
              else
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: Text(l10n.signOut),
                  onTap: () => _confirmSignOut(context, ref),
                ),
            ],
          ),

          // --- Premium ---
          SettingsSection(
            title: l10n.settingsPremium,
            children: [
              if (isPremium)
                ListTile(leading: const Icon(Icons.workspace_premium_rounded), title: Text(l10n.youArePremium))
              else
                ListTile(
                  leading: const Icon(Icons.workspace_premium_outlined),
                  title: Text(l10n.goPremium),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('${Routes.paywall}?source=settings'),
                ),
              ListTile(
                leading: const Icon(Icons.restore_rounded),
                title: Text(l10n.restorePurchases),
                onTap: () => _restorePurchases(context, ref),
              ),
            ],
          ),

          // --- Appearance ---
          SettingsSection(
            title: l10n.settingsAppearance,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                    ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                    ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                  ],
                  selected: {ref.watch(appThemeModeProvider)},
                  onSelectionChanged: (selection) {
                    ref.read(appThemeModeProvider.notifier).select(selection.first);
                    ref
                        .read(analyticsServiceProvider)
                        .capture(AnalyticsEvents.themeChanged, properties: {'theme': selection.first.name});
                  },
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.vibration_rounded),
                title: Text(l10n.settingsHaptics),
                value: ref.watch(hapticsEnabledProvider),
                onChanged: (value) => ref.read(hapticsEnabledProvider.notifier).toggle(value),
              ),
              const _NotificationsTile(),
            ],
          ),

          // --- Support ---
          SettingsSection(
            title: l10n.settingsSupport,
            children: [
              ListTile(
                leading: const Icon(Icons.star_outline_rounded),
                title: Text(l10n.rateApp),
                onTap: () => ref.read(reviewServiceProvider).openStoreListing(),
              ),
              Builder(
                // Builder: the tile's own context gives the iPad share sheet its anchor.
                builder: (tileContext) => ListTile(
                  leading: const Icon(Icons.ios_share_rounded),
                  title: Text(l10n.shareApp),
                  onTap: () => _shareApp(tileContext, ref),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.mail_outline_rounded),
                title: Text(l10n.sendFeedback),
                onTap: () => _sendFeedback(context, ref),
              ),
            ],
          ),

          // --- Legal ---
          SettingsSection(
            title: l10n.settingsLegal,
            children: [
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l10n.privacyPolicy),
                onTap: () => openWebPage(AppConfig.privacyPolicyUrl),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l10n.termsOfUse),
                onTap: () => openWebPage(AppConfig.termsUrl),
              ),
            ],
          ),

          // --- Version ---
          Center(
            child: Text(
              l10n.appVersion(ref.watch(appVersionProvider).value ?? '…'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          verticalSpace(AppSpacing.xl),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        content: Text(l10n.signOutConfirmMessage),
        actions: [
          AppButton.text(label: l10n.cancel, onPressed: () => Navigator.pop(context, false)),
          AppButton.text(label: l10n.signOut, onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );
    // After sign-out the router redirects to the sign-in screen by itself.
    if (confirmed ?? false) await ref.read(authControllerProvider.notifier).signOut();
  }

  Future<void> _restorePurchases(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    try {
      final premium = await ref.read(purchasesRepositoryProvider).restore();
      ref.read(analyticsServiceProvider).capture(AnalyticsEvents.purchasesRestored, properties: {'premium': premium});
      if (!context.mounted) return;
      premium ? AppToast.success(l10n.restoreSuccess) : AppToast.info(l10n.restoreNothing);
    } catch (error) {
      AppToast.exception(error);
    }
  }

  Future<void> _shareApp(BuildContext context, WidgetRef ref) async {
    final box = context.findRenderObject() as RenderBox?;
    final message = context.l10n.shareAppMessage(AppConfig.appName, AppConfig.appStoreUrl, AppConfig.playStoreUrl);
    final outcome = await ref
        .read(shareServiceProvider)
        .shareText(
          message,
          subject: AppConfig.appName,
          origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        );
    ref.read(analyticsServiceProvider).capture(AnalyticsEvents.appShared, properties: {'outcome': outcome.name});
  }

  Future<void> _sendFeedback(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final opened = await ref.read(feedbackServiceProvider).sendFeedback(l10n);
    ref.read(analyticsServiceProvider).capture(AnalyticsEvents.feedbackOpened, properties: {'opened': opened});
    if (!opened) AppToast.info(l10n.feedbackNoEmailApp(AppConfig.supportEmail));
  }
}

/// Shows whether notifications are on; tapping asks for permission.
class _NotificationsTile extends ConsumerWidget {
  const _NotificationsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final push = ref.watch(pushServiceProvider);
    final granted = ref.watch(notificationsGrantedProvider).value ?? false;

    return ListTile(
      leading: const Icon(Icons.notifications_outlined),
      title: Text(l10n.settingsNotifications),
      subtitle: Text(
        !push.isAvailable
            ? l10n.notificationsUnavailable
            : granted
            ? l10n.notificationsOn
            : l10n.notificationsOff,
      ),
      onTap: !push.isAvailable || granted
          ? null
          : () async {
              final allowed = await push.requestPermission();
              ref
                  .read(analyticsServiceProvider)
                  .capture(AnalyticsEvents.notificationsPermission, properties: {'granted': allowed});
              ref.invalidate(notificationsGrantedProvider);
              if (!allowed) AppToast.info(l10n.notificationsDenied);
            },
    );
  }
}
