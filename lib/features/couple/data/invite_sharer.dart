import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// The platform's share sheet and clipboard, behind a seam so widget tests
/// can observe what would be shared.
abstract interface class InviteSharer {
  /// Opens the share sheet. True when the user picked a target (or the
  /// platform can't tell).
  Future<bool> share({
    required String text,
    required String subject,
    Rect? origin,
  });

  Future<void> copy(String text);
}

class PlatformInviteSharer implements InviteSharer {
  const PlatformInviteSharer();

  @override
  Future<bool> share({
    required String text,
    required String subject,
    Rect? origin,
  }) async {
    final result = await SharePlus.instance.share(
      ShareParams(text: text, subject: subject, sharePositionOrigin: origin),
    );
    return result.status != ShareResultStatus.dismissed;
  }

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}

final inviteSharerProvider = Provider<InviteSharer>(
  (ref) => const PlatformInviteSharer(),
);
