import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';
import 'package:upgrader/upgrader.dart';

import 'core/config/app_config.dart';
import 'core/l10n/l10n.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'core/widgets/offline_banner.dart';
import 'features/auth/presentation/providers/identity_sync_provider.dart';

/// The root widget: theme, localization, router, and app-wide overlays
/// (toasts, update dialog, offline banner).
class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();
    // The native splash (held in main.dart) goes away once the first frame is drawn.
    WidgetsBinding.instance.addPostFrameCallback((_) => FlutterNativeSplash.remove());
  }

  @override
  Widget build(BuildContext context) {
    // Keeps PostHog + RevenueCat on the signed-in user for the whole session.
    ref.watch(identitySyncProvider);

    return ToastificationWrapper(
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ref.watch(appThemeModeProvider),
        routerConfig: ref.watch(routerProvider),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          // Material, Cupertino and Widgets localizations, from material_ui.
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => UpgradeAlert(
          // Checks the store for a newer version and shows an update dialog.
          navigatorKey: rootNavigatorKey,
          upgrader: Upgrader(minAppVersion: AppConfig.minAppVersion),
          child: OfflineBanner(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
