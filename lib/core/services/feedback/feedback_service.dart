import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../config/app_config.dart';
import '../../l10n/l10n.dart';
import '../../logging/app_logger.dart';
import '../../utils/open_url.dart';

part 'feedback_service.g.dart';

/// "Send feedback": opens the user's email app with a pre-filled email that
/// includes the app version, device and OS, so bug reports arrive with context.
class FeedbackService {
  const FeedbackService();

  /// Returns false when no email app could be opened (show [AppConfig.supportEmail] instead).
  Future<bool> sendFeedback(AppLocalizations l10n) async {
    final version = await appVersion();
    final (:device, :system) = await _deviceSummary();
    final query = {
      'subject': l10n.feedbackEmailSubject(AppConfig.appName, version),
      'body': l10n.feedbackEmailBody(version, device, system),
    };
    final uri = Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      // Encoded by hand: Uri.queryParameters writes spaces as "+", which some mail apps show as-is.
      query: query.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&'),
    );
    return openUrl(uri);
  }

  /// e.g. "1.0.0 (1)".
  static Future<String> appVersion() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  }

  static Future<({String device, String system})> _deviceSummary() async {
    try {
      final info = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final android = await info.androidInfo;
        return (
          device: '${android.manufacturer} ${android.model}',
          system: 'Android ${android.version.release} (SDK ${android.version.sdkInt})',
        );
      }
      if (Platform.isIOS) {
        final ios = await info.iosInfo;
        return (device: ios.utsname.machine, system: '${ios.systemName} ${ios.systemVersion}');
      }
    } catch (error) {
      AppLogger.w('Device info unavailable: $error');
    }
    return (device: 'unknown', system: Platform.operatingSystem);
  }
}

@Riverpod(keepAlive: true)
FeedbackService feedbackService(Ref ref) => const FeedbackService();

/// The installed app version, for the Settings footer.
@riverpod
Future<String> appVersion(Ref ref) => FeedbackService.appVersion();
