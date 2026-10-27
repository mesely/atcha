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
    final at = context.at;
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
            style: AtType.small.copyWith(color: at.ivory2),
          ),
          const SizedBox(height: 18),
          if (widget.contextTitle != null) ...[
            _ContextRow(title: widget.contextTitle!),
            const SizedBox(height: 18),
          ],
          _FieldLabel(l10n.talkFieldTopic),
          const SizedBox(height: 8),
          AtFelt(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: TextField(
              key: const ValueKey('talk-topic-field'),
              controller: _topic,
              maxLength: talkTopicMaxLength,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              style: AtType.body.copyWith(
                fontSize: 15,
                height: 20 / 15,
                color: at.ivory,
              ),
              cursorColor: at.hue(AtHue.rose).ink,
              decoration:
                  InputDecoration.collapsed(
                    hintText: l10n.talkTopicHint,
                    hintStyle: AtType.body.copyWith(
                      fontSize: 15,
                      height: 20 / 15,
                      color: at.ivory2,
                    ),
                  ).copyWith(
                    counterText: '',
                    filled: false,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => unawaited(_save()),
            ),
          ),
          const SizedBox(height: 18),
          // The same label as the field above it.
          _FieldLabel(l10n.talkFieldTime),
          const SizedBox(height: 8),
          ReplyChoice.grid(options, minTileWidth: 100),
          // What will be saved, said once in full.
          AnimatedSize(
            duration: context.motion.durationSmall,
            curve: context.motion.curveFunctional,
            alignment: Alignment.topLeft,
            child: _at == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      talkInvitation(context, _at!, now),
                      key: const ValueKey('talk-preview'),
                      style: AtType.lead.copyWith(color: at.ivory),
                    ),
                  ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: AtType.small.copyWith(color: at.hue(AtHue.nar).deep),
              ),
            ),
          ],
          const SizedBox(height: 24),
          AtButton(
            key: const ValueKey('talk-save'),
            label: l10n.talkSave,
            kind: AtButtonKind.canvas,
            onPressed: _canSave ? () => unawaited(_save()) : null,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: AtType.small.copyWith(
        color: context.at.ivory2,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

/// The result a topic starts from: its mark and name, one line.
class _ContextRow extends StatelessWidget {
  const _ContextRow({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtFelt(
      flat: true,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          AtIcon(AtIcons.quote, size: 18, color: at.hue(AtHue.rose).ink),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AtType.small.copyWith(color: at.ivory),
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
    final at = context.at;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 216,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const AtFelt(
                flat: true,
                radius: 12,
                child: SizedBox(height: 40, width: double.infinity),
              ),
              CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: at.sun ? Brightness.light : Brightness.dark,
                  primaryColor: at.hue(AtHue.rose).ink,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: AtType.lead.copyWith(
                      color: at.ivory,
                      fontSize: 22,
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
        const SizedBox(height: 24),
        AtButton(
          label: context.l10n.commonDone,
          kind: AtButtonKind.canvas,
          onPressed: () => Navigator.of(context).pop(_selected),
        ),
      ],
    );
  }
}
