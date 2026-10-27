import 'package:flutter/widgets.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';

/// Who is who on every screen of the review: your name and face, your
/// partner's. Passed down so no stage reads providers for them.
@immutable
class StageEnv {
  const StageEnv({
    required this.myName,
    this.partnerName,
    this.myImage,
    this.partnerImage,
    this.onExit,
  });

  /// Your first name (the initial's source).
  final String myName;

  /// The partner's first name, or null.
  final String? partnerName;
  final ImageProvider? myImage;
  final ImageProvider? partnerImage;

  /// Leaves the review (the close button).
  final VoidCallback? onExit;

  /// The partner as a sentence subject: a name or "Partneriniz".
  String partnerOr(String fallback) =>
      (partnerName?.trim().isNotEmpty ?? false) ? partnerName! : fallback;

  Avatar avatar({required bool mine, double size = 28, Color? gap}) => Avatar(
    initial: mine ? myName : partnerName,
    role: mine ? AvatarRole.you : AvatarRole.partner,
    image: mine ? myImage : partnerImage,
    size: size,
    gapColor: gap,
  );
}

/// What to say when a step of the review fails. A closed window is said as
/// what it is (the ritual opens in the last days of the month), not as a
/// daily-question message; everything else is the app's usual calm sentence.
String reviewFailureMessage(BuildContext context, Object error) {
  final failure = mapError(error);
  if (failure is BackendFailure && failure.code == BackendCode.notToday) {
    return context.l10n.monthlyClosedNote;
  }
  return failure.message(context.l10n);
}
