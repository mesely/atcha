import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The icon vocabulary. Lucide at the 300 weight (1.55 stroke) sits with the
/// thin strokes of Instrument Sans; one place decides the weight and the
/// glyph for each meaning.
abstract final class AtchaIcons {
  static const double size = 22;
  static const double sizeSmall = 16;

  /// Icons beside text grow with it, but slower: up to this factor.
  static const double maxScale = 1.5;

  /// [base] scaled with the user's text size (clamped to [maxScale]), for
  /// icons that sit next to a label.
  static double scaled(BuildContext context, double base) =>
      MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: maxScale)
          .scale(base);

  // Navigation.
  static const IconData today = LucideIcons.sun300;

  /// Oyna: a puzzle piece. Games here are about fitting two people
  /// together, not chance (dice) or competition (gamepad); sparkles now
  /// reads as "AI".
  static const IconData play = LucideIcons.puzzle300;
  static const IconData us = LucideIcons.blend300;

  // Reactions.
  static const IconData heart = LucideIcons.heart300;
  static const IconData meToo = LucideIcons.hand300;
  static const IconData didntKnow = LucideIcons.lightbulb300;
  static const IconData letsTalk = LucideIcons.messagesSquare300;

  // Status.
  static const IconData sending = LucideIcons.loaderCircle300;
  static const IconData sent = LucideIcons.check300;
  static const IconData waiting = LucideIcons.clock300;
  static const IconData failed = LucideIcons.circleAlert300;
  static const IconData offline = LucideIcons.cloudOff300;
  static const IconData success = LucideIcons.circleCheck300;
  static const IconData warning = LucideIcons.triangleAlert300;

  // Actions and affordances.
  static const IconData close = LucideIcons.x300;
  static const IconData back = LucideIcons.arrowLeft300;
  static const IconData forward = LucideIcons.arrowRight300;
  static const IconData chevron = LucideIcons.chevronRight300;
  static const IconData add = LucideIcons.plus300;
  static const IconData more = LucideIcons.ellipsis300;
  static const IconData retry = LucideIcons.rotateCw300;
  static const IconData settings = LucideIcons.settings300;
  static const IconData calendar = LucideIcons.calendar300;
  static const IconData lock = LucideIcons.lock300;
  static const IconData hidden = LucideIcons.eyeOff300;
  static const IconData image = LucideIcons.image300;
  static const IconData imageMissing = LucideIcons.imageOff300;
  static const IconData check = LucideIcons.check300;
  static const IconData copy = LucideIcons.copy300;

  /// The platform-neutral "send out" glyph (box with an arrow).
  static const IconData share = LucideIcons.share300;
  static const IconData link = LucideIcons.link300;
  static const IconData location = LucideIcons.mapPin300;
  static const IconData edit = LucideIcons.pencil300;
  static const IconData delete = LucideIcons.trash2300;
  static const IconData visible = LucideIcons.eye300;
  static const IconData mail = LucideIcons.mail300;
  static const IconData expand = LucideIcons.chevronDown300;

  // Keeping, memories, dates.
  static const IconData save = LucideIcons.bookmark300;
  static const IconData saved = LucideIcons.bookmarkCheck300;
  static const IconData addPhoto = LucideIcons.imagePlus300;
  static const IconData camera = LucideIcons.camera300;
  static const IconData anniversary = LucideIcons.calendarHeart300;
  static const IconData addDate = LucideIcons.calendarPlus300;
  static const IconData birthday = LucideIcons.cake300;

  // Account and settings.
  static const IconData notifications = LucideIcons.bell300;
  static const IconData notificationsOff = LucideIcons.bellOff300;
  static const IconData premium = LucideIcons.gem300;
  static const IconData export = LucideIcons.download300;
  static const IconData signOut = LucideIcons.logOut300;
  static const IconData unlink = LucideIcons.unlink300;
  static const IconData deleteAccount = LucideIcons.userX300;
  static const IconData profile = LucideIcons.user300;
  static const IconData privacy = LucideIcons.shieldCheck300;
  static const IconData flirty = LucideIcons.flame300;
  static const IconData restore = LucideIcons.rotateCcw300;
}
