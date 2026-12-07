import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/realtime/couple_pulse.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/relative_activity_time.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../question/domain/activity_item.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../session/presentation/session_controller.dart';
import '../../../together/data/together_repository.dart';
import '../../../together/domain/together.dart';
import '../../domain/discussion.dart';
import '../discussion_labels.dart';

/// What Konuş pins above the history: tonight's topics and what waits for
/// you. Re-read whenever a thread, a round or Today moves.
final konusPinsProvider = FutureProvider.autoDispose<KonusPins>((ref) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  for (final topic in [
    PulseTopic.threads,
    PulseTopic.sessions,
    PulseTopic.today,
  ]) {
    ref.watch(pulseProvider(topic));
  }
  try {
    return await ref.read(togetherRepositoryProvider).konusPins();
  } on Object {
    // An older server or no connection: Konuş still shows its history.
    return const KonusPins();
  }
});

/// The line under a conversation's title: the last thing said, or who has
/// answered.
String konusPreview(
  AppLocalizations l10n,
  DiscussionSummary s,
  String partnerName,
) {
  final youDone = s.total > 0 && s.myAnswered >= s.total;
  final partnerDone = s.total > 0 && s.partnerAnswered >= s.total;
  final waitingOnYou = s.partnerAnswered > s.myAnswered;
  final partnerNote = s.item?.partnerNote;
  String flat(String body) => body.replaceAll(RegExp(r'\s+'), ' ').trim();
  return switch (s.lastMessage) {
    final m? =>
      m.mine
          ? l10n.konusRowYou(flat(m.body))
          : l10n.konusRowPartner(partnerName, flat(m.body)),
    null when waitingOnYou => l10n.konusRowPartnerAnswered(partnerName),
    null when youDone && !partnerDone => l10n.konusRowYouAnswered,
    null when (partnerNote ?? '').isNotEmpty => l10n.konusRowPartnerNote(
      partnerName,
    ),
    null => l10n.konusRowNoMessages,
  };
}

/// The time at a conversation's top right, as a chat list writes it: the
/// clock for today ("21:08"), "Dün", the weekday for this week in full
/// ("Pazar"), the date after that.
String konusTime(DateTime at, DateTime now, AppLocalizations l10n) {
  final tag = l10n.localeName;
  final local = at.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final days = today.difference(day).inDays;
  if (days <= 0) return DateFormat.Hm(tag).format(local);
  if (days == 1) return l10n.timeYesterday;
  if (days < 7) return DateFormat.EEEE(tag).format(local);
  return DateFormat.MMMd(tag).format(local);
}

/// [konusTime], kept right as the day turns.
class KonusTime extends ConsumerWidget {
  const KonusTime({super.key, required this.at, this.firm = false});

  final DateTime at;

  /// On the yellow ground, a step darker than the list's own time (a list
  /// whose times are read as much as its titles: Bildirimler).
  final bool firm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now =
        ref.watch(activityMinuteProvider).value ?? ref.read(clockProvider)();
    final at = context.at;
    return Text(
      konusTime(this.at, now, context.l10n),
      maxLines: 1,
      // On the yellow ground the quiet ink would fall near 3:1; it takes
      // the second ink there (above 4.5:1).
      style: AtType.cap.copyWith(
        color: at.sun
            ? (firm ? at.ivory.withValues(alpha: .88) : at.ivory2)
            : at.ivory3,
      ),
    );
  }
}

/// The topic medallion a conversation wears: its pack's, or the one of its
/// kind when it has no pack.
String konusMedalKey(DiscussionSummary s) {
  final pack = s.packId;
  if (pack != null && pack.isNotEmpty) return pack;
  return konusKindMedalKey(s);
}

/// The medallion of a conversation's kind (a daily question, your own, a
/// journey, a round): always shipped, so it stands in for a pack whose own
/// medallion is missing.
String konusKindMedalKey(DiscussionSummary s) => switch (s.kind) {
  ActivityKind.daily => 'gunluk',
  ActivityKind.custom => 'iletisim',
  ActivityKind.guide => 'gelecek',
  _ => switch (s.category) {
    DiscussionCategory.game => 'oyun',
    DiscussionCategory.quiz => 'eglenceli',
    DiscussionCategory.question => 'gunluk',
  },
};

/// One conversation in Konuş, as the board draws it: the topic's round
/// medallion, the title and the last thing said, the time at the end of the
/// title's line and, at the end of the line under it, a dot (something new)
/// or your partner's face.
class KonusRow extends ConsumerWidget {
  const KonusRow({
    super.key,
    required this.summary,
    required this.onOpen,
    this.divider = true,
  });

  final DiscussionSummary summary;
  final VoidCallback onOpen;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    final s = summary;
    final partnerName =
        ref.watch(sessionProvider).value?.partner?.firstName ??
        l10n.partnerFallbackName;
    final title = discussionTitle(context, s).title;
    final stamp = s.lastActivityAt;
    final waitingOnYou = s.partnerAnswered > s.myAnswered;
    final preview = konusPreview(l10n, s, partnerName);
    final unread = s.unreadCount;
    final hasUnread = unread > 0 || s.unread;
    final alert = hasUnread || waitingOnYou;
    return AtchaPressable(
      onPressed: onOpen,
      semanticLabel: [
        discussionCategoryLabel(context, s),
        title,
        preview,
        if (unread > 0)
          l10n.todayUnreadMessages(unread)
        else if (s.unread)
          l10n.discussUnreadSemantics,
      ].join(', '),
      excludeChildSemantics: true,
      scaleOnPress: false,
      minSize: const Size(0, 48),
      borderRadius: BorderRadius.circular(14),
      builder: (context, state) => CustomPaint(
        painter: divider ? _DashedRule(at.ivory.withValues(alpha: .12)) : null,
        child: Padding(
          // 13 above and below, and the 1.6 rule under it.
          padding: const EdgeInsets.only(top: 13, bottom: 14.6),
          child: Row(
            children: [
              ExcludeSemantics(
                child: KonusMedal(
                  konusMedalKey(s),
                  fallback: konusKindMedalKey(s),
                ),
              ),
              const SizedBox(width: 13),
              // Two lines, each with its own end: the time on the title's
              // baseline, the dot or the face level with the line under it.
              // Every row is built the same; only what it says differs.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AtType.rowTitle.copyWith(color: at.ivory),
                          ),
                        ),
                        if (stamp != null) ...[
                          const SizedBox(width: 13),
                          KonusTime(
                            key: const ValueKey('konus-time'),
                            at: stamp,
                          ),
                        ],
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              preview,
                              // One line, as the board has it; two when the
                              // text is large.
                              maxLines:
                                  MediaQuery.textScalerOf(context).scale(14) >
                                      18
                                  ? 2
                                  : 1,
                              overflow: TextOverflow.ellipsis,
                              style: AtType.small.copyWith(
                                color: alert ? at.ivory : at.ivory2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 13),
                          // One slot for the dot and the face alike, so a
                          // row keeps its height as one gives way to the
                          // other.
                          SizedBox(
                            width: KonusPartnerFace.standard,
                            height: KonusPartnerFace.standard,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: _Under(alert: alert),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The round medallion of a topic with its soft shadow (the board's
/// `.medal`). A topic whose medallion was never shipped wears [fallback]'s
/// instead of an empty shadow; the outermost hair of the art (where the
/// cut-out left a green edge) stays outside the circle.
class KonusMedal extends StatelessWidget {
  const KonusMedal(
    this.topic, {
    super.key,
    required this.fallback,
    this.size = 50,
  });

  final String topic;
  final String fallback;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (asset, _) = topicMedal(topic);
    final (spare, _) = topicMedal(fallback);
    Widget art(String path, {ImageErrorWidgetBuilder? onError}) => Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: onError,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x66100208),
            offset: Offset(0, 4),
            blurRadius: 5,
            spreadRadius: -1,
          ),
        ],
      ),
      child: ClipOval(
        clipper: const _InsetCircle(),
        child: art(asset, onError: (_, _, _) => art(spare)),
      ),
    );
  }
}

/// The medallion's circle, a hair inside its edge.
class _InsetCircle extends CustomClipper<Rect> {
  const _InsetCircle();

  @override
  Rect getClip(Size size) => Rect.fromCircle(
    center: size.center(Offset.zero),
    radius: size.shortestSide / 2 * .975,
  );

  @override
  bool shouldReclip(_InsetCircle oldClipper) => false;
}

/// A dot while something is new, your partner's face once it is read; the
/// dot shrinks away and gives its room to the face.
class _Under extends StatelessWidget {
  const _Under({required this.alert});

  final bool alert;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final tone = context.at.hue(AtHue.rose);
    return AnimatedSize(
      duration: motion.durationSmall,
      curve: motion.curveFunctional,
      alignment: Alignment.centerRight,
      child: AnimatedSwitcher(
        duration: motion.durationSmall,
        switchInCurve: motion.curveFunctional,
        switchOutCurve: motion.curveFunctional,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.centerRight,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: animation,
          alignment: Alignment.centerRight,
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: alert
            ? Container(
                key: const ValueKey('konus-unread-dot'),
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tone.deep,
                ),
              )
            : const KonusPartnerFace(key: ValueKey('konus-pair')),
      ),
    );
  }
}

/// Your partner's face at 24 in a cream ring: one face that reads at a
/// row's end (two overlapping 18 pt faces did not). Their own picture when
/// they set one, else the first letter of their name (never a guessed face).
class KonusPartnerFace extends ConsumerWidget {
  const KonusPartnerFace({super.key, this.size = standard});

  /// The face's size at a row's end.
  static const double standard = 24;

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = context.at;
    final photo = ref.watch(partnerAvatarImageProvider);
    final name = ref.watch(sessionProvider).value?.partner?.firstName;
    final letter = Avatar.initialsOf(name);
    final image =
        photo ??
        (letter.isEmpty
            ? const AssetImage('assets/atcha/cast/avatar_hilo.webp')
            : null);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: at.felt,
          border: Border.all(color: at.paper, width: 1.5),
          image: image == null
              ? null
              : DecorationImage(
                  image: image,
                  fit: BoxFit.cover,
                  onError: (_, _) {},
                ),
        ),
        child: image == null
            ? Text(
                letter,
                textScaler: TextScaler.noScaling,
                style: AtType.cap.copyWith(
                  color: at.ivory,
                  fontWeight: FontWeight.w700,
                  fontSize: size * .42,
                  height: 1,
                ),
              )
            : null,
      ),
    );
  }
}

/// The two photos at 18, overlapping by 10, each with a ring in the canvas
/// colour (outside its circle, as the board draws it).
class KonusMiniPair extends StatelessWidget {
  const KonusMiniPair({
    super.key,
    required this.me,
    required this.partner,
    this.size = 18,
  });

  final ImageProvider me;
  final ImageProvider partner;
  final double size;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    Widget disc(ImageProvider image) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: at.felt,
        image: DecorationImage(image: image, fit: BoxFit.cover),
        boxShadow: [BoxShadow(color: at.wine1, spreadRadius: 2)],
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 2 - 10,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(left: 0, child: disc(me)),
            Positioned(left: size - 10, child: disc(partner)),
          ],
        ),
      ),
    );
  }
}

/// The dashed 1.6 px rule under a row.
class _DashedRule extends CustomPainter {
  const _DashedRule(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    final y = size.height - .8;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 5).clamp(0, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRule old) => old.color != color;
}
