import 'package:url_launcher/url_launcher.dart';

import '../logging/app_logger.dart';

/// Opens [uri] outside the app (browser, mail app, store...).
/// Returns false instead of throwing when nothing can open it.
Future<bool> openUrl(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (error, stackTrace) {
    AppLogger.e('Could not open $uri', error, stackTrace);
    return false;
  }
}

/// Opens a web page in an in-app browser view (good for privacy policy / terms).
Future<bool> openWebPage(String url) async {
  try {
    return await launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
  } catch (error, stackTrace) {
    AppLogger.e('Could not open $url', error, stackTrace);
    return false;
  }
}
