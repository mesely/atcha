import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../discuss/presentation/widgets/konus_row.dart';
import '../../discuss/presentation/widgets/reply_choice.dart';
import '../../session/presentation/session_controller.dart';
import '../data/together_repository.dart';
import '../domain/talk_clock.dart';
import '../domain/together.dart';
import 'talk_labels.dart';

/// The longest topic (the server enforces the same).
const talkTopicMaxLength = 140;

/// Re-reads what shows tonight's topics after one was added, finished or
/// taken back: Konuş's cards, and the open thread's own chip.
void refreshTalkTopics(WidgetRef ref, {String? activityId}) {
  ref.invalidate(konusPinsProvider);
  if (activityId != null && ref.exists(discussionProvider(activityId))) {
    unawaited(ref.read(discussionProvider(activityId).notifier).refresh());
  }
  for (final filter in DiscussionFilter.values) {
    if (ref.exists(discussionHistoryProvider(filter))) {
      unawaited(ref.read(discussionHistoryProvider(filter).notifier).refresh());
    }
  }
}

/// Opens the "Konuşalım mı?" sheet. [activityId] (and [itemId]) attach the
/// result it was opened from, shown as [contextTitle]. Resolves to the saved
/// topic, or null when dismissed.
Future<TalkTopic?> showTalkTopicSheet(
  BuildContext context, {
  String? activityId,
  String? itemId,
  String? contextTitle,
}) => showAtchaBottomSheet<TalkTopic>(
  context,
  title: context.l10n.talkSheetTitle,
  builder: (_) => TalkTopicSheet(
    activityId: activityId,
    itemId: itemId,
    contextTitle: contextTitle,
  ),
);

enum _Slot { none, tonight, tomorrow, custom }

/// A small composer for "Konuşalım mı?": a topic in your own words, a time,
/// the result it came from; any one of them is enough. Nothing is asked of
/// you that you did not offer: no deadline, nothing red.
class TalkTopicSheet extends ConsumerStatefulWidget {
  const TalkTopicSheet({
    super.key,
    this.activityId,
    this.itemId,
    this.contextTitle,
  });

  final String? activityId;
  final String? itemId;

  /// The result's name, when the topic starts from one.
  final String? contextTitle;

  @override
  ConsumerState<TalkTopicSheet> createState() => _TalkTopicSheetState();
}

class _TalkTopicSheetState extends ConsumerState<TalkTopicSheet> {
  final _topic = TextEditingController();
  _Slot _slot = _Slot.none;
  DateTime? _at;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  DateTime get _now => ref.read(clockProvider)();

  bool get _hasContext => widget.activityId != null;

  bool get _canSave =>
      !_busy && (_topic.text.trim().isNotEmpty || _at != null || _hasContext);

  /// 21.00 this evening, while it is still ahead.
  DateTime? get _tonight {
    final now = _now;
    final at = DateTime(now.year, now.month, now.day, 21);
    return at.isAfter(now.add(const Duration(minutes: 5))) ? at : null;
  }

  DateTime get _tomorrow {
    final now = _now;
    return DateTime(now.year, now.month, now.day + 1, 21);
  }

  void _choose(_Slot slot, DateTime? at) {
    setState(() {
      // A second tap on the chosen time takes it back.
      if (_slot == slot && slot != _Slot.custom) {
        _slot = _Slot.none;
        _at = null;
      } else {
        _slot = slot;
        _at = at;
      }
      _error = null;
    });
  }

  Future<void> _pick() async {
    final now = _now;
    final base = _at ?? DateTime(now.year, now.month, now.day, 21);
    final picked = await showAtchaBottomSheet<DateTime>(
      context,
      title: context.l10n.talkWhenPick,
      builder: (_) => _TimeWheel(initial: base),
    );
    if (picked == null || !mounted) return;
    _choose(_Slot.custom, nextClock(_now, picked.hour, picked.minute));
  }

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final text = _topic.text.trim();
    try {
      final saved = await ref
          .read(togetherRepositoryProvider)
          .createTalkTopic(
            topic: text.isEmpty ? null : text,
            at: _at,
            activityId: widget.activityId,
            itemId: widget.itemId,
          );
      unawaited(
        ref.read(analyticsProvider).track(AnalyticsEvent.talkTopicCreated),
      );
      if (!mounted) return;
      refreshTalkTopics(ref, activityId: widget.activityId);
      Navigator.of(context).pop(saved);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = mapError(e).message(context.l10n);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final partner = ref.watch(
      sessionProvider.select((s) => s.value?.partner?.firstName),
    );
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    final tonight = _tonight;
    final now = _now;
    // Equal options whose words may take two lines: never cut with "…".
    final options = <Widget>[
      if (tonight != null)
        ReplyChoice(
          key: const ValueKey('talk-when-tonight'),
          label: l10n.talkWhenTonight,
          selected: _slot == _Slot.tonight,
          onPressed: () => _choose(_Slot.tonight, tonight),
        ),
      ReplyChoice(
        key: const ValueKey('talk-when-tomorrow'),
        label: l10n.talkWhenTomorrow,
        selected: _slot == _Slot.tomorrow,
        onPressed: () => _choose(_Slot.tomorrow, _tomorrow),
      ),
      ReplyChoice(
        key: const ValueKey('talk-when-pick'),
        label: _slot == _Slot.custom && _at != null
            ? talkClock(_at!)
            : l10n.talkWhenPick,
        selected: _slot == _Slot.custom,
        onPressed: () => unawaited(_pick()),
      ),
    ];
    // Scrolls when the text is large or the keyboard is up: the save button
    // is always reachable.
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.talkSheetLead(partnerName),
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.lg),
          if (widget.contextTitle != null) ...[
            _ContextRow(title: widget.contextTitle!),
            const SizedBox(height: AtchaSpace.lg),
          ],
          AtchaTextField(
            key: const ValueKey('talk-topic-field'),
            controller: _topic,
            label: l10n.talkFieldTopic,
            hint: l10n.talkTopicHint,
            maxLength: talkTopicMaxLength,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => unawaited(_save()),
          ),
          const SizedBox(height: AtchaSpace.lg),
          // The same label as the field above it.
          Semantics(
            header: true,
            child: Text(
              l10n.talkFieldTime,
              style: type.subhead.copyWith(
                color: context.inkSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          ReplyChoice.grid(options, minTileWidth: 100),
          // What will be saved, said once in full.
          AnimatedSize(
            duration: context.motion.durationSmall,
            curve: context.motion.curveFunctional,
            alignment: Alignment.topLeft,
            child: _at == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: AtchaSpace.md),
                    child: Text(
                      talkInvitation(context, _at!, now),
                      key: const ValueKey('talk-preview'),
                      style: type.subhead.copyWith(color: colors.textPrimary),
                    ),
                  ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AtchaSpace.md),
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: type.footnote.copyWith(color: colors.error),
              ),
            ),
          ],
          const SizedBox(height: AtchaSpace.xl),
          AtchaButton.primary(
            key: const ValueKey('talk-save'),
            label: l10n.talkSave,
            loading: _busy,
            onPressed: _canSave ? () => unawaited(_save()) : null,
          ),
          const SizedBox(height: AtchaSpace.sm),
        ],
      ),
    );
  }
}

/// The result a topic starts from: its icon and name, one line.
class _ContextRow extends StatelessWidget {
  const _ContextRow({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = colors.hue(AtchaHue.talk);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.md,
        vertical: AtchaSpace.sm,
      ),
      decoration: BoxDecoration(
        color: tone.tint.withValues(alpha: 0.5),
        borderRadius: AtchaRadius.mdAll,
      ),
      child: Row(
        children: [
          Icon(
            AtchaIcons.quote,
            size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            color: tone.ink,
          ),
          const SizedBox(width: AtchaSpace.sm),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.type.footnote.copyWith(color: tone.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// The hour and minute wheel in an Atcha sheet; resolves to a time on the
/// given day's date (the caller reads only the clock).
class _TimeWheel extends StatefulWidget {
  const _TimeWheel({required this.initial});

  final DateTime initial;

  @override
  State<_TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<_TimeWheel> {
  late DateTime _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 216,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: context.veil(0.07),
                  borderRadius: AtchaRadius.smAll,
                  border: Border.all(color: colors.glassBorder),
                ),
              ),
              CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: colors.isLight
                      ? Brightness.light
                      : Brightness.dark,
                  primaryColor: colors.rose,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: type.title3.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  key: const ValueKey('talk-time-wheel'),
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: true,
                  minuteInterval: 5,
                  initialDateTime: widget.initial,
                  itemExtent: 40,
                  backgroundColor: Colors.transparent,
                  selectionOverlayBuilder: (
                    context, {
                    required columnCount,
                    required selectedIndex,
                  }) => null,
                  onDateTimeChanged: (d) => _selected = d,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaButton.primary(
          label: context.l10n.commonDone,
          onPressed: () => Navigator.of(context).pop(_selected),
        ),
      ],
    );
  }
}
