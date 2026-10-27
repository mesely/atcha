import 'package:flutter/widgets.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import 'bab_frame.dart';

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

  /// Your picture, or Hilo's until you have one.
  ImageProvider get myPhoto =>
      myImage ?? const AssetImage('assets/atcha/cast/avatar_hilo.webp');

  /// Your partner's picture, or Selo's until they have one.
  ImageProvider get partnerPhoto =>
      partnerImage ?? const AssetImage('assets/atcha/cast/avatar_selo.webp');

  /// One round photo of you or your partner.
  Widget disc({required bool mine, double size = 30, bool onPaper = false}) =>
      BabDisc(
        image: mine ? myPhoto : partnerPhoto,
        size: size,
        onPaper: onPaper,
        initial: mine ? myName : partnerName,
      );

  /// The two of you, overlapping.
  Widget pair({double size = 26, bool onPaper = false}) => AtAvPair(
    size: size,
    onPaper: onPaper,
    first: myPhoto,
    second: partnerPhoto,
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
