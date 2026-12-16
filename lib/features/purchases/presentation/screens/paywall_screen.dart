import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/app_exception_l10n.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/services/analytics/analytics_events.dart';
import '../../../../core/services/analytics/analytics_service.dart';
import '../../../../core/services/haptics/haptics.dart';
import '../../../../core/utils/open_url.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../data/revenuecat_purchases_repository.dart';
import '../../domain/entities/plan.dart';
import '../providers/purchases_providers.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/theme/app_spacing.dart';

/// A simple paywall: benefits, the current RevenueCat offering's plans, buy and restore.
///
/// Open it with `context.push('${Routes.paywall}?source=settings')`; `source`
/// shows up in PostHog so you can see which entry point converts.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, this.source = 'unknown'});

  final String source;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  Plan? _selected;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(analyticsServiceProvider).capture(AnalyticsEvents.paywallShown, properties: {'source': widget.source});
  }

  Future<void> _purchase(Plan plan) async {
    final l10n = context.l10n;
    final analytics = ref.read(analyticsServiceProvider);
    setState(() => _busy = true);
    try {
      final premium = await ref.read(purchasesRepositoryProvider).purchase(plan);
      if (premium) {
        analytics.capture(AnalyticsEvents.purchaseCompleted, properties: {'plan': plan.id, 'source': widget.source});
        ref.read(hapticsProvider).success();
        if (!mounted) return;
        AppToast.success(l10n.purchaseSuccess);
        context.pop();
      }
    } catch (error) {
      analytics.capture(AnalyticsEvents.purchaseFailed, properties: {'plan': plan.id, 'error': error.toString()});
      AppToast.exception(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final premium = await ref.read(purchasesRepositoryProvider).restore();
      ref.read(analyticsServiceProvider).capture(AnalyticsEvents.purchasesRestored, properties: {'premium': premium});
      if (!mounted) return;
      if (premium) {
        AppToast.success(l10n.restoreSuccess);
        context.pop();
      } else {
        AppToast.info(l10n.restoreNothing);
      }
    } catch (error) {
      AppToast.exception(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final configured = ref.watch(purchasesRepositoryProvider).isConfigured;

    return Scaffold(
      appBar: AppBar(leading: const CloseButton()),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
          children: [
            Icon(Icons.workspace_premium_rounded, size: 64, color: theme.colorScheme.primary),
            verticalSpace(AppSpacing.lg),
            Text(
              l10n.paywallTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            verticalSpace(AppSpacing.sm),
            Text(l10n.paywallSubtitle, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
            verticalSpace(AppSpacing.xl),
            for (final feature in [l10n.paywallFeature1, l10n.paywallFeature2, l10n.paywallFeature3])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary),
                title: Text(feature),
              ),
            verticalSpace(AppSpacing.lg),
            if (!configured) _Message(l10n.paywallNotConfigured) else _plans(context),
          ],
        ),
      ),
    );
  }

  Widget _plans(BuildContext context) {
    final l10n = context.l10n;
    return ref
        .watch(paywallPlansProvider)
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Column(
            children: [
              _Message(error.localizedMessage(l10n)),
              AppButton.text(label: l10n.retry, onPressed: () => ref.invalidate(paywallPlansProvider)),
            ],
          ),
          data: (plans) {
            if (plans.isEmpty) return _Message(l10n.paywallNoPlans);
            final selected = _selected ?? plans.first;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final plan in plans)
                  _PlanCard(
                    plan: plan,
                    selected: plan.id == selected.id,
                    onTap: _busy ? null : () => setState(() => _selected = plan),
                  ),
                verticalSpace(AppSpacing.lg),
                AppButton.primary(label: l10n.paywallSubscribe, loading: _busy, onPressed: () => _purchase(selected)),
                AppButton.text(label: l10n.paywallRestore, onPressed: _busy ? null : _restore),
                // Apple requires links to the terms and privacy policy on the paywall.
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppButton.text(label: l10n.termsOfUse, onPressed: () => openWebPage(AppConfig.termsUrl)),
                    const Text('·'),
                    AppButton.text(label: l10n.privacyPolicy, onPressed: () => openWebPage(AppConfig.privacyPolicyUrl)),
                  ],
                ),
              ],
            );
          },
        );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.selected, required this.onTap});

  final Plan plan;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (name, price) = switch (plan.period) {
      PlanPeriod.weekly => (l10n.planWeekly, l10n.planPerWeek(plan.price)),
      PlanPeriod.monthly => (l10n.planMonthly, l10n.planPerMonth(plan.price)),
      PlanPeriod.annual => (l10n.planAnnual, l10n.planPerYear(plan.price)),
      PlanPeriod.lifetime => (l10n.planLifetime, l10n.planOneTime(plan.price)),
      PlanPeriod.other => (plan.title, plan.price),
    };

    return AppCard(
      selected: selected,
      onTap: onTap,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(
          selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
          color: selected ? scheme.primary : scheme.outline,
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Text(price, style: context.styles.price),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
  );
}
