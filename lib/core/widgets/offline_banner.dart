import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../services/connectivity/connectivity_provider.dart';
import '../utils/spacing.dart';
import '../theme/app_spacing.dart';

/// Wraps the whole app (see app.dart) and slides in a small bar while offline.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Assume online until we know otherwise, so the bar never flashes at launch.
    final online = ref.watch(isOnlineProvider).value ?? true;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(child: child),
        if (!online)
          Material(
            color: scheme.errorContainer,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 16, color: scheme.onErrorContainer),
                    horizontalSpace(AppSpacing.sm),
                    Text(context.l10n.offlineBanner, style: TextStyle(color: scheme.onErrorContainer)),
                  ],
                ),
              ),
            ),
          ).animate().slideY(begin: 1, duration: 250.ms),
      ],
    );
  }
}
