import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/play_format.dart';
import '../../play/presentation/play_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../today/presentation/today_controller.dart';
import '../data/together_repository.dart';
import '../domain/together.dart';

/// What a topic is about, in one line: the item's words, or the family.
String talkTopicLine(BuildContext context, TalkTopic t) {
  final prompt = t.prompt == null ? '' : localized(context, t.prompt!).trim();
  if (prompt.isNotEmpty) return prompt;
  final title = t.title == null ? '' : localized(context, t.title!).trim();
  return title.isEmpty ? context.l10n.talkTonightTitle : title;
}

/// Today's "Bu akşam konuşalım" card: the threads you carried to tonight.
/// Each opens its conversation; "Konuştuk" closes it for both of you.
class TonightCard extends ConsumerStatefulWidget {
  const TonightCard({super.key, required this.topics});

  final List<TalkTopic> topics;

  @override
  ConsumerState<TonightCard> createState() => _TonightCardState();
}

class _TonightCardState extends ConsumerState<TonightCard> {
  final _closing = <String>{};

  Future<void> _done(TalkTopic t) async {
    setState(() => _closing.add(t.id));
    unawaited(HapticFeedback.lightImpact());
    try {
      await ref
          .read(togetherRepositoryProvider)
          .finishTalkTopic(t.id, done: true);
      unawaited(
        ref.read(analyticsProvider).track(AnalyticsEvent.talkTopicDone),
      );
      unawaited(ref.read(todayControllerProvider.notifier).refresh());
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _closing.remove(t.id));
      Toast.show(
        context,
        mapError(e).message(context.l10n),
        kind: ToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final partner =
        ref.watch(sessionProvider).value?.partner?.firstName ??
        l10n.partnerFallbackName;
    final open = [
      for (final t in widget.topics)
        if (t.open && !_closing.contains(t.id)) t,
    ];
    if (open.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.sm,
      ),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.champagneFill.withValues(
              alpha: colors.isLight ? 0.35 : 0.16,
            ),
            context.veil(0.04),
          ],
        ),
        border: Border.all(color: colors.champagne.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: AtchaArt(AtchaArtwork.tonight, width: 44, maxHeight: 40),
              ),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Text(
                  l10n.talkTonightTitle,
                  style: type.headline.copyWith(color: colors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.xs),
          for (final (i, t) in open.indexed) ...[
            if (i > 0) Divider(height: 1, color: colors.borderSubtle),
            AtchaPressable(
              onPressed: () {
                unawaited(
                  ref
                      .read(analyticsProvider)
                      .track(
                        AnalyticsEvent.konusPinOpened,
                        props: {AnalyticsProp.source: 'today_tonight'},
                      ),
                );
                unawaited(context.push(Routes.discussion(t.activityId)));
              },
              semanticLabel: [
                talkTopicLine(context, t),
                t.createdByMe
                    ? l10n.talkTonightByMe
                    : l10n.talkTonightByPartner(partner),
              ].join('. '),
              excludeChildSemantics: true,
              builder: (context, state) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            talkTopicLine(context, t),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: type.bodyStrong.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.createdByMe
                                ? l10n.talkTonightByMe
                                : l10n.talkTonightByPartner(partner),
                            style: type.footnote.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.sm),
                    AtchaButton.secondary(
                      label: l10n.talkDone,
                      compact: true,
                      expand: false,
                      onPressed: () => unawaited(_done(t)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// On a revealed thread: carry it to tonight, or — once carried — show it
/// is tonight's topic with "Konuştuk".
class TalkTopicAction extends ConsumerStatefulWidget {
  const TalkTopicAction({
    super.key,
    required this.activityId,
    this.itemId,
    this.topic,
  });

  final String activityId;
  final String? itemId;

  /// The thread's open topic, if any.
  final TalkTopicRef? topic;

  @override
  ConsumerState<TalkTopicAction> createState() => _TalkTopicActionState();
}

class _TalkTopicActionState extends ConsumerState<TalkTopicAction> {
  bool _busy = false;
  TalkTopicRef? _topic;
  bool _talked = false;

  @override
  void initState() {
    super.initState();
    _topic = widget.topic;
  }

  @override
  void didUpdateWidget(TalkTopicAction old) {
    super.didUpdateWidget(old);
    if (old.topic?.id != widget.topic?.id) _topic = widget.topic;
  }

  Future<void> _mark() async {
    setState(() => _busy = true);
    try {
      final t = await ref
          .read(togetherRepositoryProvider)
          .markTalkTopic(widget.activityId, itemId: widget.itemId);
      if (!mounted) return;
      unawaited(HapticFeedback.lightImpact());
      setState(() => _topic = TalkTopicRef(id: t.id, createdByMe: true));
      unawaited(
        ref.read(analyticsProvider).track(AnalyticsEvent.talkTopicMarked),
      );
      Toast.show(context, context.l10n.talkTonightSaved);
      _refresh();
    } on Object catch (e) {
      if (!mounted) return;
      Toast.show(
        context,
        mapError(e).message(context.l10n),
        kind: ToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _done() async {
    final t = _topic;
    if (t == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(togetherRepositoryProvider)
          .finishTalkTopic(t.id, done: true);
      if (!mounted) return;
      setState(() => _talked = true);
      unawaited(
        ref.read(analyticsProvider).track(AnalyticsEvent.talkTopicDone),
      );
      _refresh();
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _refresh() {
    unawaited(ref.read(todayControllerProvider.notifier).refresh());
    ref.invalidate(gameRoundProvider(widget.activityId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final t = _topic;
    if (_talked) {
      return _Line(
        icon: AtchaIcons.checkFill,
        text: l10n.talkDoneState,
        color: colors.sage,
      );
    }
    if (t == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: AtchaButton.secondary(
          key: const ValueKey('talk-tonight'),
          label: l10n.talkTonight,
          icon: AtchaIcons.moon,
          compact: true,
          expand: false,
          loading: _busy,
          onPressed: _busy ? null : () => unawaited(_mark()),
        ),
      );
    }
    final partner =
        ref.watch(sessionProvider).value?.partner?.firstName ??
        l10n.partnerFallbackName;
    return Row(
      children: [
        Expanded(
          child: _Line(
            icon: AtchaIcons.moon,
            text:
                '${l10n.talkTonightTitle} · ${t.createdByMe ? l10n.talkTonightByMe : l10n.talkTonightByPartner(partner)}',
            color: colors.champagne,
          ),
        ),
        const SizedBox(width: AtchaSpace.sm),
        AtchaButton.secondary(
          label: l10n.talkDone,
          compact: true,
          expand: false,
          loading: _busy,
          onPressed: _busy ? null : () => unawaited(_done()),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(
          child: Text(
            text,
            style: context.type.footnote.copyWith(color: context.inkSecondary),
          ),
        ),
      ],
    );
  }
}
