import 'dart:ui' show Rect;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

import '../../logging/app_logger.dart';

part 'share_service.g.dart';

/// How the system share sheet ended.
enum ShareOutcome { shared, dismissed, unavailable }

/// Opens the system share sheet.
///
/// On iPad the sheet needs an anchor: pass [origin], the tapped widget's rect, e.g.
///   final box = context.findRenderObject() as RenderBox?;
///   origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size
class ShareService {
  const ShareService();

  /// Shares plain text (and optionally a subject, used by email apps). Never throws.
  Future<ShareOutcome> shareText(String text, {String? subject, Rect? origin}) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(text: text, subject: subject, sharePositionOrigin: origin),
      );
      return switch (result.status) {
        ShareResultStatus.success => ShareOutcome.shared,
        ShareResultStatus.dismissed => ShareOutcome.dismissed,
        ShareResultStatus.unavailable => ShareOutcome.unavailable,
      };
    } catch (error, stackTrace) {
      AppLogger.e('Share sheet failed', error, stackTrace);
      return ShareOutcome.unavailable;
    }
  }
}

@Riverpod(keepAlive: true)
ShareService shareService(Ref ref) => const ShareService();
